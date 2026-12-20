import 'package:flutter_test/flutter_test.dart';
import 'package:my_pharmacy/features/medicines/intake_ledger.dart';
import 'package:my_pharmacy/features/medicines/medicine.dart';

Medicine _medicine({int remaining = 10, int doseAmount = 2}) {
  return Medicine(
    id: 'med-1',
    name: 'Конкор',
    dosage: '5 мг',
    form: MedicineForm.tablet,
    remaining: remaining,
    times: const [MedicineTime(hour: 9, minute: 0)],
    createdAt: DateTime(2026, 1, 1),
    doseAmount: doseAmount,
  );
}

void main() {
  final slot = DateTime(2026, 12, 20, 9);

  test('отметка списывает выбранное количество', () {
    final ledger = IntakeLedger(medicines: [_medicine()], intakes: const []);
    final next = ledger.markTaken(medicineId: 'med-1', scheduledAt: slot);

    expect(next.medicines.single.remaining, 8);
    expect(next.intakes.single.amount, 2);
  });

  test('повторная отметка того же слота ничего не меняет', () {
    final first = IntakeLedger(
      medicines: [_medicine()],
      intakes: const [],
    ).markTaken(medicineId: 'med-1', scheduledAt: slot);
    final second = first.markTaken(medicineId: 'med-1', scheduledAt: slot);

    expect(second.intakes, hasLength(1));
    expect(second.medicines.single.remaining, 8);
  });

  test('отмена отметки возвращает списанный остаток', () {
    final marked = IntakeLedger(
      medicines: [_medicine()],
      intakes: const [],
    ).markTaken(medicineId: 'med-1', scheduledAt: slot);
    final unmarked = marked.unmarkTaken(medicineId: 'med-1', scheduledAt: slot);

    expect(unmarked.intakes, isEmpty);
    expect(unmarked.medicines.single.remaining, 10);
  });

  test('если остатка меньше дозы, списывается только то, что есть', () {
    final next = IntakeLedger(
      medicines: [_medicine(remaining: 1, doseAmount: 5)],
      intakes: const [],
    ).markTaken(medicineId: 'med-1', scheduledAt: slot);

    expect(next.medicines.single.remaining, 0);
    expect(next.intakes.single.amount, 1);
  });
}
