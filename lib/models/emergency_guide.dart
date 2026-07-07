import 'procedure_step.dart';

/// A lightweight envelope returned by the AI Medical Agent / backend,
/// wrapping a [MedicalProcedure] with metadata about how it was resolved.
class EmergencyGuide {
  final String guideId;
  final MedicalProcedure procedure;
  final bool isCritical;
  final bool fromCache;
  final bool fromBackend;
  final String matchedQuery;

  const EmergencyGuide({
    required this.guideId,
    required this.procedure,
    this.isCritical = false,
    this.fromCache = false,
    this.fromBackend = false,
    this.matchedQuery = '',
  });

  factory EmergencyGuide.fromJson(Map<String, dynamic> json) {
    return EmergencyGuide(
      guideId: json['guideId'] as String,
      procedure: MedicalProcedure.fromJson(json['procedure'] as Map<String, dynamic>),
      isCritical: json['isCritical'] as bool? ?? false,
      fromCache: json['fromCache'] as bool? ?? false,
      fromBackend: json['fromBackend'] as bool? ?? false,
      matchedQuery: json['matchedQuery'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'guideId': guideId,
        'procedure': procedure.toJson(),
        'isCritical': isCritical,
        'fromCache': fromCache,
        'fromBackend': fromBackend,
        'matchedQuery': matchedQuery,
      };
}
