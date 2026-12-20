import '../../features/medicines/medicine.dart';
import '../../features/medicines/medicine_intake.dart';
import '../../features/pressure_diary/pressure_reading.dart';
import '../../features/settings/app_settings.dart';
import 'local_store.dart';

/// Хранилище в памяти для тестов и предпросмотра.
class MemoryLocalStore implements LocalStore {
  MemoryLocalStore({
    List<PressureReading>? pressure,
    List<Medicine>? medicines,
    List<MedicineIntake>? intakes,
    AppSettings? settings,
  }) : _pressure = [...?pressure],
       _medicines = [...?medicines],
       _intakes = [...?intakes],
       _settings = settings ?? const AppSettings();

  List<PressureReading> _pressure;
  List<Medicine> _medicines;
  List<MedicineIntake> _intakes;
  AppSettings _settings;

  @override
  List<PressureReading> readPressure() => [..._pressure];

  @override
  Future<void> writePressure(List<PressureReading> items) async {
    _pressure = [...items];
  }

  @override
  List<Medicine> readMedicines() => [..._medicines];

  @override
  Future<void> writeMedicines(List<Medicine> items) async {
    _medicines = [...items];
  }

  @override
  List<MedicineIntake> readIntakes() => [..._intakes];

  @override
  Future<void> writeIntakes(List<MedicineIntake> items) async {
    _intakes = [...items];
  }

  @override
  AppSettings readSettings() => _settings;

  @override
  Future<void> writeSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearHealthData() async {
    _pressure = [];
    _medicines = [];
    _intakes = [];
  }
}
