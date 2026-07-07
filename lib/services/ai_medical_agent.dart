import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_saathi/services/chatbot_engine.dart';
import 'package:health_saathi/services/api_client.dart';
import 'package:health_saathi/models/procedure_step.dart';
import 'package:health_saathi/models/medicine.dart';

class AIMedicalAgent {
  final ChatbotEngine _engine;
  final ApiClient _apiClient;
  final Box _cacheBox;
  final Map<String, MedicalProcedure> _proceduresMap;
  final Map<String, Medicine> _medicinesMap;

  static const Duration _cacheTtl = Duration(days: 7);

  AIMedicalAgent(
      this._engine,
      this._apiClient,
      this._cacheBox,
      this._proceduresMap,
      this._medicinesMap,
      );

  Future<MedicalResult> answer(String query, String languageCode,
      {bool forceOffline = false}) async {
    print('🟢 agent.answer() called with: "$query" (${languageCode})');

    // 1. Check cache
    final cacheKey = _cacheKey(query, languageCode);
    final cached = _cacheBox.get(cacheKey);
    if (cached != null) {
      final timestamp = cached['timestamp'] as int;
      final age = DateTime.now().millisecondsSinceEpoch - timestamp;
      if (age < _cacheTtl.inMilliseconds) {
        final id = cached['id'] as String;
        final type = cached['type'] as String;
        if (type == 'generated') {
          return MedicalResult.generated(cached['text'] as String);
        } else {
          return _resultFromId(id, type);
        }
      }
    }

    // 2. Try backend (if not forced offline)
    if (!forceOffline) {
      try {
        print('🟢 Trying backend...');
        final answer = await _apiClient.chat(query, languageCode);
        if (answer != null && answer.isNotEmpty) {
          print('✅ Backend returned generated answer: ${answer.substring(0, 50)}...');
          _cacheBox.put(cacheKey, {
            'id': 'generated',
            'type': 'generated',
            'text': answer,
            'timestamp': DateTime.now().millisecondsSinceEpoch,
          });
          return MedicalResult.generated(answer);
        } else {
          print('⚠️ Backend returned empty, falling back to local.');
        }
      } catch (e) {
        print('❌ Backend error: $e');
      }
    }

    // 3. Local match (fallback)
    print('🟡 Falling back to local matcher.');
    final localId = _engine.bestMatch(query, languageCode);
    if (localId != null) {
      final type = _typeOfId(localId);
      if (type != null) {
        _cacheBox.put(cacheKey, {
          'id': localId,
          'type': type,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
        return _resultFromId(localId, type);
      }
    }

    // 4. Ultimate fallback
    return MedicalResult.fallback(_getFallbackMessage(languageCode));
  }

  String _cacheKey(String query, String lang) => '$lang:$query';

  MedicalResult _resultFromId(String id, String type) {
    if (type == 'procedure') {
      final proc = _proceduresMap[id];
      if (proc != null) return MedicalResult.procedure(proc);
    } else if (type == 'medicine') {
      final med = _medicinesMap[id];
      if (med != null) return MedicalResult.medicine(med);
    }
    return MedicalResult.fallback('Content not found.');
  }

  String? _typeOfId(String id) {
    if (_proceduresMap.containsKey(id)) return 'procedure';
    if (_medicinesMap.containsKey(id)) return 'medicine';
    return null;
  }

  String _getFallbackMessage(String lang) {
    final messages = {
      'en': "I'm not sure what you're referring to. Please be more specific (e.g., 'wound', 'bleeding', 'choking', 'chest pain') or call emergency services (108) if it's urgent.",
      'hi': "मुझे समझ नहीं आया। कृपया और स्पष्ट रूप से बताएं (जैसे 'खून बहना', 'दम घुटना', 'छाती में दर्द') या आपातकालीन सेवाओं (108) को कॉल करें।",
      'mr': "मला समजले नाही. कृपया अधिक स्पष्टपणे सांगा (जसे 'रक्तस्त्राव', 'गुदमरणे', 'छातीत वेदना') किंवा आपत्कालीन सेवांना (108) कॉल करा.",
      'gu': "મને સમજાયું નહીં. કૃપા કરીને વધુ સ્પષ્ટ રીતે કહો (જેમ કે 'લોહી વહેવું', 'ગૂંગળામણ', 'છાતીમાં દુખાવો') અથવા કટોકટી સેવાઓ (108) પર કૉલ કરો.",
      'ta': "எனக்கு புரியவில்லை. தயவுசெய்து தெளிவாகக் கூறுங்கள் (உதாரணமாக 'இரத்தம் வழிதல்', 'மூச்சுத்திணறல்', 'மார்பு வலி') அல்லது அவசர சேவைகளை (108) அழைக்கவும்.",
      'te': "నాకు అర్థం కాలేదు. దయచేసి మరింత స్పష్టంగా చెప్పండి (ఉదా. 'రక్తస్రావం', 'ఊపిరి ఆడకపోవడం', 'ఛాతీ నొప్పి') లేదా అత్యవసర సేవలను (108) కాల్ చేయండి.",
    };
    return messages[lang] ?? messages['en']!;
  }
}

class MedicalResult {
  final String type; // 'procedure', 'medicine', 'fallback', 'generated'
  final MedicalProcedure? procedure;
  final Medicine? medicine;
  final String? fallbackMessage;
  final String? generatedText;

  MedicalResult.procedure(this.procedure)
      : type = 'procedure',
        medicine = null,
        fallbackMessage = null,
        generatedText = null;

  MedicalResult.medicine(this.medicine)
      : type = 'medicine',
        procedure = null,
        fallbackMessage = null,
        generatedText = null;

  MedicalResult.fallback(this.fallbackMessage)
      : type = 'fallback',
        procedure = null,
        medicine = null,
        generatedText = null;

  MedicalResult.generated(this.generatedText)
      : type = 'generated',
        procedure = null,
        medicine = null,
        fallbackMessage = null;
}