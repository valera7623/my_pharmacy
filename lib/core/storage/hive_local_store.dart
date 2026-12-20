import 'package:hive_flutter/hive_flutter.dart';

import '../../features/medicines/medicine.dart';
import '../../features/medicines/medicine_intake.dart';
import '../../features/pressure_diary/pressure_reading.dart';
import '../../features/settings/app_settings.dart';
import 'local_store.dart';

/// Hive без кодогенерации: записи лежат как Map, модели сами умеют toMap/fromMap.
class HiveLocalStore implements LocalStore {
  HiveLocalStore({
    required this._pressureBox,
    required this._medicinesBox,
    required this._intakesBox,
    required this._settingsBox,
  });

  static const _pressureName = 'pressure_readings';
  static const _medicinesName = 'medicines';
  static const _intakesName = 'medicine_intakes';
  static const _settingsName = 'app_settings';
  static const _settingsKey = 'current';

  final Box<dynamic> _pressureBox;
  final Box<dynamic> _medicinesBox;
  final Box<dynamic> _intakesBox;
  final Box<dynamic> _settingsBox;

  static Future<HiveLocalStore> open() async {
    if (!Hive.isBoxOpen(_settingsName)) {
      await Hive.initFlutter();
    }
    return HiveLocalStore(
      pressureBox: await _openBox(_pressureName),
      medicinesBox: await _openBox(_medicinesName),
      intakesBox: await _openBox(_intakesName),
      settingsBox: await _openBox(_settingsName),
    );
  }

  static Future<Box<dynamic>> _openBox(String name) {
    if (Hive.isBoxOpen(name)) {
      return Future.value(Hive.box<dynamic>(name));
    }
    return Hive.openBox<dynamic>(name);
  }

  @override
  List<PressureReading> readPressure() {
    return [
      for (final value in _pressureBox.values)
        if (value is Map)
          PressureReading.fromMap(Map<dynamic, dynamic>.from(value)),
    ];
  }

  @override
  Future<void> writePressure(List<PressureReading> items) async {
    await _pressureBox.clear();
    await _pressureBox.putAll({
      for (final item in items) item.id: item.toMap(),
    });
  }

  @override
  List<Medicine> readMedicines() {
    return [
      for (final value in _medicinesBox.values)
        if (value is Map) Medicine.fromMap(Map<dynamic, dynamic>.from(value)),
    ];
  }

  @override
  Future<void> writeMedicines(List<Medicine> items) async {
    await _medicinesBox.clear();
    await _medicinesBox.putAll({
      for (final item in items) item.id: item.toMap(),
    });
  }

  @override
  List<MedicineIntake> readIntakes() {
    return [
      for (final value in _intakesBox.values)
        if (value is Map)
          MedicineIntake.fromMap(Map<dynamic, dynamic>.from(value)),
    ];
  }

  @override
  Future<void> writeIntakes(List<MedicineIntake> items) async {
    await _intakesBox.clear();
    await _intakesBox.putAll({for (final item in items) item.id: item.toMap()});
  }

  @override
  AppSettings readSettings() {
    final raw = _settingsBox.get(_settingsKey);
    if (raw is Map) {
      return AppSettings.fromMap(Map<dynamic, dynamic>.from(raw));
    }
    return const AppSettings();
  }

  @override
  Future<void> writeSettings(AppSettings settings) {
    return _settingsBox.put(_settingsKey, settings.toMap());
  }

  @override
  Future<void> clearHealthData() async {
    await _pressureBox.clear();
    await _medicinesBox.clear();
    await _intakesBox.clear();
  }
}
