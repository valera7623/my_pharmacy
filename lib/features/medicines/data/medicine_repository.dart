import '../../../core/storage/local_store.dart';
import '../medicine.dart';
import '../medicine_intake.dart';

/// Список лекарств и отметки о приёме.
class MedicineRepository {
  MedicineRepository(this._store);

  final LocalStore _store;

  List<Medicine> loadMedicines() {
    final items = _store.readMedicines();
    items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return items;
  }

  List<MedicineIntake> loadIntakes() => _store.readIntakes();

  Future<void> saveMedicines(List<Medicine> items) {
    return _store.writeMedicines(items);
  }

  Future<void> saveIntakes(List<MedicineIntake> items) {
    return _store.writeIntakes(items);
  }
}
