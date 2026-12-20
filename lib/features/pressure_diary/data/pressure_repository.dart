import '../../../core/storage/local_store.dart';
import '../pressure_reading.dart';

/// Чтение и запись дневника давления.
class PressureRepository {
  PressureRepository(this._store);

  final LocalStore _store;

  List<PressureReading> loadAll() {
    final items = _store.readPressure();
    items.sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    return items;
  }

  Future<void> saveAll(List<PressureReading> items) {
    return _store.writePressure(items);
  }
}
