/// Отметка «принял» по конкретному слоту расписания.
class MedicineIntake {
  const MedicineIntake({
    required this.id,
    required this.medicineId,
    required this.scheduledAt,
    required this.takenAt,
    this.amount = 1,
  });

  final String id;
  final String medicineId;
  final DateTime scheduledAt;
  final DateTime takenAt;

  /// Сколько единиц списали при этой отметке. Нужно, чтобы вернуть остаток.
  final int amount;

  /// Ключ слота: лекарство + дата + время приёма.
  String get slotKey => slotKeyOf(medicineId, scheduledAt);

  static String slotKeyOf(String medicineId, DateTime scheduledAt) {
    final y = scheduledAt.year.toString().padLeft(4, '0');
    final m = scheduledAt.month.toString().padLeft(2, '0');
    final d = scheduledAt.day.toString().padLeft(2, '0');
    final h = scheduledAt.hour.toString().padLeft(2, '0');
    final min = scheduledAt.minute.toString().padLeft(2, '0');
    return '$medicineId|$y-$m-$d|$h:$min';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'scheduledAt': scheduledAt.toIso8601String(),
      'takenAt': takenAt.toIso8601String(),
      'amount': amount,
    };
  }

  factory MedicineIntake.fromMap(Map<dynamic, dynamic> map) {
    return MedicineIntake(
      id: map['id'] as String,
      medicineId: map['medicineId'] as String,
      scheduledAt: DateTime.parse(map['scheduledAt'] as String),
      takenAt: DateTime.parse(map['takenAt'] as String),
      amount: map['amount'] as int? ?? 1,
    );
  }
}

/// Запланированный приём на сегодня, который ещё можно отметить.
class PlannedDose {
  const PlannedDose({
    required this.medicineId,
    required this.medicineName,
    required this.dosage,
    required this.scheduledAt,
    required this.taken,
  });

  final String medicineId;
  final String medicineName;
  final String dosage;
  final DateTime scheduledAt;
  final bool taken;
}
