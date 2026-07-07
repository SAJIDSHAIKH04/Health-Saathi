// lib/models/medicine_reminder.dart
class MedicineReminder {
  final String id;
  final String userId;          // 👈 link to the user
  final String medicineId;
  final String medicineName;
  final String dosage;
  final int hour;
  final int minute;
  final List<int> daysOfWeek;
  bool active;
  final String? note;

  MedicineReminder({
    required this.id,
    required this.userId,
    required this.medicineId,
    required this.medicineName,
    required this.dosage,
    required this.hour,
    required this.minute,
    required this.daysOfWeek,
    this.active = true,
    this.note,
  });

  MedicineReminder copyWith({
    String? id,
    String? userId,
    String? medicineId,
    String? medicineName,
    String? dosage,
    int? hour,
    int? minute,
    List<int>? daysOfWeek,
    bool? active,
    String? note,
  }) {
    return MedicineReminder(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      dosage: dosage ?? this.dosage,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      active: active ?? this.active,
      note: note ?? this.note,
    );
  }
}