// lib/services/chatbot_engine.dart
import 'package:fuzzy/fuzzy.dart';
import 'package:indic_transliteration_dart/indic_transliteration_dart.dart';
import 'package:health_saathi/models/procedure_step.dart';
import 'package:health_saathi/models/medicine.dart';

class ChatbotEngine {
  final Map<String, MedicalProcedure> procedures;
  final Map<String, Medicine> medicines;

  final Map<String, Map<String, Set<String>>> _keywordIndex = {};
  final Map<String, Fuzzy<String>> _fuseIndex = {};

  ChatbotEngine(this.procedures, this.medicines) {
    initializeSchemes();
    _buildIndexes();
  }

  void _buildIndexes() {
    const languages = ['en', 'hi', 'mr', 'gu', 'ta', 'te'];

    for (final lang in languages) {
      final keywordMap = <String, Set<String>>{};
      final allTokens = <String>[];

      // Procedures
      for (final procedure in procedures.values) {
        final title = procedure.getTitle(lang);
        for (final kw in _extractKeywords(title)) {
          _addKeyword(kw, procedure.id, lang, keywordMap, allTokens);
        }
        for (final syn in _getSynonyms(procedure.id)) {
          _addKeyword(syn, procedure.id, lang, keywordMap, allTokens);
        }
      }

      // Medicines
      for (final medicine in medicines.values) {
        final name = medicine.getName(lang);
        for (final kw in _extractKeywords(name)) {
          _addKeyword(kw, medicine.id, lang, keywordMap, allTokens);
        }
        for (final syn in _getMedicineSynonyms(medicine.id)) {
          _addKeyword(syn, medicine.id, lang, keywordMap, allTokens);
        }
      }

      _keywordIndex[lang] = keywordMap;
      _fuseIndex[lang] = Fuzzy<String>(
        allTokens.toList(),
        options: FuzzyOptions(threshold: 0.4, distance: 100),
      ); // <-- semicolon here
    }
  }

  void _addKeyword(
      String raw,
      String id,
      String lang,
      Map<String, Set<String>> map,
      List<String> tokens,
      ) {
    final lower = raw.toLowerCase().trim();
    if (lower.isEmpty) return;
    map.putIfAbsent(lower, () => {}).add(id);
    tokens.add(lower);

    if (lang == 'hi') {
      try {
        final roman = transliterate(raw, fromScheme: devanagari, toScheme: itrans)
            .toLowerCase()
            .trim();
        if (roman.isNotEmpty && roman != lower) {
          map.putIfAbsent(roman, () => {}).add(id);
          tokens.add(roman);
        }
      } catch (_) {
        // Ignore – no dead code here
      }
    }
  }

  List<String> _extractKeywords(String text) {
    if (text.isEmpty) return [];
    return text.split(RegExp(r'''[\s,;:!?.()"\']+''')).where((w) => w.length > 2).toList();    }

  final Map<String, List<String>> _synonymMap = {
    'cpr': ['cardiopulmonary resuscitation', 'chest compression', 'rescue breathing'],
    'heart_attack': ['myocardial infarction', 'cardiac arrest'],
    'stroke': ['brain attack', 'cerebrovascular accident'],
  };

  List<String> _getSynonyms(String id) {
    return _synonymMap[id]?.map((s) => s.toLowerCase()).toList() ?? [];
  }

  final Map<String, List<String>> _medicineSynonymMap = {
    'paracetamol': ['acetaminophen', 'tylenol'],
    'ibuprofen': ['advil', 'motrin'],
    'aspirin': ['acetylsalicylic acid'],
  };

  List<String> _getMedicineSynonyms(String id) {
    return _medicineSynonymMap[id]?.map((s) => s.toLowerCase()).toList() ?? [];
  }

  List<String> match(String query, String languageCode) {
    final keywords = _extractKeywords(query);
    final results = <String>{};
    final index = _keywordIndex[languageCode] ?? _keywordIndex['en'];
    final fuse = _fuseIndex[languageCode] ?? _fuseIndex['en'];
    if (index == null) return [];

    for (final kw in keywords) {
      final lower = kw.toLowerCase();
      if (index.containsKey(lower)) results.addAll(index[lower]!);
    }

    if (fuse != null) {
      for (final kw in keywords) {
        final lower = kw.toLowerCase();
        for (final result in fuse.search(lower)) {
          final token = result.item;
          if (index.containsKey(token)) results.addAll(index[token]!);
        }
      }
    }
    return results.toList();
  }

  String? bestMatch(String query, String languageCode) {
    final matches = match(query, languageCode);
    return matches.isEmpty ? null : matches.first;
  }
}