/// Models describing a step-by-step medical/first-aid procedure.
library procedure_step_model;

/// Severity classification for a procedure, drives UI banner color.
enum ProcedureSeverity { low, medium, high, critical }

extension ProcedureSeverityX on ProcedureSeverity {
  static ProcedureSeverity fromString(String value) {
    return ProcedureSeverity.values.firstWhere(
          (e) => e.name == value,
      orElse: () => ProcedureSeverity.medium,
    );
  }
}

/// A single step within a procedure.
class ProcedureStep {
  final String id;
  final int stepNumber;

  /// Map of titles per language (e.g., {'en':'Check responsiveness', 'hi':'प्रतिक्रिया जांचें'})
  final Map<String, String> titles;

  /// Map of descriptions per language.
  final Map<String, String> descriptions;

  final String animationAsset;
  final Duration duration;
  final List<String> warnings;
  final List<String> tips;

  const ProcedureStep({
    required this.id,
    required this.stepNumber,
    required this.titles,
    required this.descriptions,
    required this.animationAsset,
    required this.duration,
    this.warnings = const [],
    this.tips = const [],
  });

  /// Get title for a given locale, falling back to English or the ID.
  String getTitle(String locale) => titles[locale] ?? titles['en'] ?? id;

  /// Get description for a given locale, falling back to English or empty string.
  String getDescription(String locale) =>
      descriptions[locale] ?? descriptions['en'] ?? '';

  factory ProcedureStep.fromJson(Map<String, dynamic> json) {
    return ProcedureStep(
      id: json['id'] as String,
      stepNumber: json['stepNumber'] as int,
      titles: Map<String, String>.from(json['titles'] as Map? ?? {'en': json['title'] as String}),
      descriptions: Map<String, String>.from(json['descriptions'] as Map? ?? {'en': json['description'] as String}),
      animationAsset: json['animationAsset'] as String,
      duration: Duration(seconds: json['durationSeconds'] as int? ?? 30),
      warnings: List<String>.from(json['warnings'] as List? ?? []),
      tips: List<String>.from(json['tips'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'stepNumber': stepNumber,
    'titles': titles,
    'descriptions': descriptions,
    'animationAsset': animationAsset,
    'durationSeconds': duration.inSeconds,
    'warnings': warnings,
    'tips': tips,
  };
}

/// A full medical/first-aid procedure made up of ordered steps.
class MedicalProcedure {
  final String id;

  /// Map of titles per language.
  final Map<String, String> titles;

  /// Map of descriptions per language.
  final Map<String, String> descriptions;

  final String category; // Emergency, First Aid, Chronic, Infant, Preventive
  final ProcedureSeverity severity;
  final List<ProcedureStep> steps;
  final List<String> prerequisites;
  final List<String> requiredItems;
  final bool professionalHelpRequired;
  final String disclaimer;
  final List<String> keywords;

  const MedicalProcedure({
    required this.id,
    required this.titles,
    required this.descriptions,
    required this.category,
    required this.severity,
    required this.steps,
    this.prerequisites = const [],
    this.requiredItems = const [],
    this.professionalHelpRequired = true,
    this.disclaimer =
    'This is educational information only and is not a substitute for '
        'professional medical care. Call emergency services (108) for real emergencies.',
    this.keywords = const [],
  });

  /// Get title for a given locale, falling back to English or the ID.
  String getTitle(String locale) => titles[locale] ?? titles['en'] ?? id;

  /// Get description for a given locale, falling back to English or empty string.
  String getDescription(String locale) =>
      descriptions[locale] ?? descriptions['en'] ?? '';

  factory MedicalProcedure.fromJson(Map<String, dynamic> json) {
    return MedicalProcedure(
      id: json['id'] as String,
      titles: Map<String, String>.from(json['titles'] as Map? ?? {'en': json['title'] as String}),
      descriptions: Map<String, String>.from(json['descriptions'] as Map? ?? {'en': json['description'] as String}),
      category: json['category'] as String,
      severity: ProcedureSeverityX.fromString(json['severity'] as String),
      steps: (json['steps'] as List)
          .map((e) => ProcedureStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      prerequisites: List<String>.from(json['prerequisites'] as List? ?? []),
      requiredItems: List<String>.from(json['requiredItems'] as List? ?? []),
      professionalHelpRequired: json['professionalHelpRequired'] as bool? ?? true,
      disclaimer: json['disclaimer'] as String? ??
          'This is educational information only and is not a substitute for '
              'professional medical care.',
      keywords: List<String>.from(json['keywords'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titles': titles,
    'descriptions': descriptions,
    'category': category,
    'severity': severity.name,
    'steps': steps.map((e) => e.toJson()).toList(),
    'prerequisites': prerequisites,
    'requiredItems': requiredItems,
    'professionalHelpRequired': professionalHelpRequired,
    'disclaimer': disclaimer,
    'keywords': keywords,
  };
}