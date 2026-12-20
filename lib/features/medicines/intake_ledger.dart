import '../../core/utils/ids.dart';
import 'medicine.dart';
import 'medicine_intake.dart';

/// Чистая логика отметок приёма: списание и возврат остатка.
class IntakeLedger {
  const IntakeLedger({required this.medicines, required this.intakes});

  final List<Medicine> medicines;
  final List<MedicineIntake> intakes;

  Set<String> get takenSlots => {for (final intake in intakes) intake.slotKey};

  IntakeLedger markTaken({
    required String medicineId,
    required DateTime scheduledAt,
    DateTime? takenAt,
  }) {
    final key = MedicineIntake.slotKeyOf(medicineId, scheduledAt);
    if (takenSlots.contains(key)) {
      return this;
    }
    Medicine? medicine;
    for (final item in medicines) {
      if (item.id == medicineId) {
        medicine = item;
        break;
      }
    }
    if (medicine == null) {
      return this;
    }
    final requested = medicine.doseAmount < 0 ? 0 : medicine.doseAmount;
    final deducted = requested > medicine.remaining
        ? medicine.remaining
        : requested;
    final intake = MedicineIntake(
      id: createId(),
      medicineId: medicineId,
      scheduledAt: scheduledAt,
      takenAt: takenAt ?? DateTime.now(),
      amount: deducted,
    );
    return IntakeLedger(
      medicines: [
        for (final item in medicines)
          if (item.id == medicineId)
            item.copyWith(remaining: item.remaining - deducted)
          else
            item,
      ],
      intakes: [...intakes, intake],
    );
  }

  IntakeLedger unmarkTaken({
    required String medicineId,
    required DateTime scheduledAt,
  }) {
    final key = MedicineIntake.slotKeyOf(medicineId, scheduledAt);
    MedicineIntake? found;
    for (final intake in intakes) {
      if (intake.slotKey == key) {
        found = intake;
        break;
      }
    }
    if (found == null) {
      return this;
    }
    final restore = found.amount;
    return IntakeLedger(
      medicines: [
        for (final item in medicines)
          if (item.id == medicineId)
            item.copyWith(remaining: item.remaining + restore)
          else
            item,
      ],
      intakes: [
        for (final intake in intakes)
          if (intake.slotKey != key) intake,
      ],
    );
  }
}
