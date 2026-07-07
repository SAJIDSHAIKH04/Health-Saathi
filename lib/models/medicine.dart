/// Data models describing a medicine entry in the Health Saathi database.
///
/// NOTE: This content is for educational purposes only and does not
/// constitute medical advice. All content must be reviewed by licensed
/// medical professionals before real-world deployment.
library medicine_model;

/// Severity of an interaction between two medicines.
enum InteractionSeverity {
  minor,
  moderate,
  major,
  contraindicated,
}

/// FDA-style pregnancy safety categories (informational, non-diagnostic).
enum PregnancySafety {
  a, // No risk demonstrated
  b, // No evidence of risk in humans
  c, // Risk cannot be ruled out
  d, // Positive evidence of risk
  x, // Contraindicated in pregnancy
  unknown,
}

extension PregnancySafetyLabel on PregnancySafety {
  String get label {
    switch (this) {
      case PregnancySafety.a:
        return 'Category A';
      case PregnancySafety.b:
        return 'Category B';
      case PregnancySafety.c:
        return 'Category C';
      case PregnancySafety.d:
        return 'Category D';
      case PregnancySafety.x:
        return 'Category X';
      case PregnancySafety.unknown:
        return 'Not established';
    }
  }
}

/// Structured dosage information for a medicine.
class DosageInfo {
  final String typicalDose;
  final String maxDailyDose;
  final String form;
  final String frequency;
  final String? specialInstructions;

  const DosageInfo({
    required this.typicalDose,
    required this.maxDailyDose,
    required this.form,
    required this.frequency,
    this.specialInstructions,
  });

  factory DosageInfo.fromJson(Map<String, dynamic> json) {
    return DosageInfo(
      typicalDose: json['typicalDose'] as String,
      maxDailyDose: json['maxDailyDose'] as String,
      form: json['form'] as String,
      frequency: json['frequency'] as String,
      specialInstructions: json['specialInstructions'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'typicalDose': typicalDose,
    'maxDailyDose': maxDailyDose,
    'form': form,
    'frequency': frequency,
    'specialInstructions': specialInstructions,
  };
}

/// A single drug-drug interaction entry.
class MedicineInteraction {
  final String interactingDrug;
  final InteractionSeverity severity;
  final String description;

  const MedicineInteraction({
    required this.interactingDrug,
    required this.severity,
    required this.description,
  });

  factory MedicineInteraction.fromJson(Map<String, dynamic> json) {
    return MedicineInteraction(
      interactingDrug: json['interactingDrug'] as String,
      severity: InteractionSeverity.values.firstWhere(
            (e) => e.name == json['severity'],
        orElse: () => InteractionSeverity.moderate,
      ),
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'interactingDrug': interactingDrug,
    'severity': severity.name,
    'description': description,
  };
}

/// Full medicine record – **multilingual**.
class Medicine {
  final String id;

  /// Map of names per language (e.g., {'en':'Paracetamol', 'hi':'पैरासिटामोल'})
  final Map<String, String> names;

  /// Map of descriptions per language.
  final Map<String, String> descriptions;

  final String? genericName;
  final String category;
  final List<String> uses;
  final DosageInfo? dosageInfo;
  final List<String> sideEffects;
  final List<String> warnings;
  final List<String> contraindications;
  final List<MedicineInteraction> interactions;
  final PregnancySafety? pregnancySafety;
  final String animationAsset;
  final String tip;
  final String expiryWarning;
  final String? genderTag; // 'male', 'female', 'both', or null

  const Medicine({
    required this.id,
    required this.names,
    required this.descriptions,
    this.genericName,
    required this.category,
    required this.uses,
    required this.dosageInfo,
    required this.sideEffects,
    required this.warnings,
    required this.contraindications,
    required this.interactions,
    required this.pregnancySafety,
    required this.animationAsset,
    required this.tip,
    required this.expiryWarning,
    this.genderTag,
  });

  /// Convenience getter for the current locale.
  String getName(String locale) => names[locale] ?? names['en'] ?? id;

  /// Convenience getter for the description in the current locale.
  String getDescription(String locale) =>
      descriptions[locale] ?? descriptions['en'] ?? '';

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'] as String,
      names: Map<String, String>.from(json['names'] as Map),
      descriptions: Map<String, String>.from(json['descriptions'] as Map),
      genericName: json['genericName'] as String?,
      category: json['category'] as String,
      uses: List<String>.from(json['uses'] as List),
      dosageInfo: json['dosageInfo'] != null
          ? DosageInfo.fromJson(json['dosageInfo'] as Map<String, dynamic>)
          : null,
      sideEffects: List<String>.from(json['sideEffects'] as List),
      warnings: List<String>.from(json['warnings'] as List),
      contraindications: List<String>.from(json['contraindications'] as List),
      interactions: (json['interactions'] as List)
          .map((e) => MedicineInteraction.fromJson(e as Map<String, dynamic>))
          .toList(),
      pregnancySafety: PregnancySafety.values.firstWhere(
            (e) => e.name == json['pregnancySafety'],
        orElse: () => PregnancySafety.unknown,
      ),
      animationAsset: json['animationAsset'] as String,
      tip: json['tip'] as String,
      expiryWarning: json['expiryWarning'] as String,
      genderTag: json['genderTag'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'names': names,
    'descriptions': descriptions,
    'genericName': genericName,
    'category': category,
    'uses': uses,
    'dosageInfo': dosageInfo?.toJson(),
    'sideEffects': sideEffects,
    'warnings': warnings,
    'contraindications': contraindications,
    'interactions': interactions.map((e) => e.toJson()).toList(),
    'pregnancySafety': pregnancySafety?.name ?? 'unknown',
    'animationAsset': animationAsset,
    'tip': tip,
    'expiryWarning': expiryWarning,
    'genderTag': genderTag,
  };
}