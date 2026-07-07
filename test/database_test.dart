import 'package:flutter_test/flutter_test.dart';
import 'package:health_saathi/data/medicine_database.dart';
import 'package:health_saathi/data/medical_procedures_database.dart';

void main() {
  group('Static content database', () {
    test('medicine database has at least 12 entries', () {
      expect(medicineDatabase.length, greaterThanOrEqualTo(12));
    });

    test('every medicine has a unique id', () {
      final ids = medicineDatabase.map((m) => m.id).toSet();
      expect(ids.length, medicineDatabase.length);
    });

    test('procedure database contains CPR and choking', () {
      expect(findProcedureById('cpr'), isNotNull);
      expect(findProcedureById('choking'), isNotNull);
    });

    test('every procedure has at least one step', () {
      for (final procedure in medicalProceduresDatabase) {
        expect(procedure.steps, isNotEmpty, reason: '${procedure.id} has no steps');
      }
    });

    test('searchProcedures finds bleeding guide from free text', () {
      final results = searchProcedures('severe bleeding');
      expect(results.any((p) => p.id == 'severe_bleeding'), isTrue);
    });
  });
}
