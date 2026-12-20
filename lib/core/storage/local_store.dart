import '../../features/medicines/medicine.dart';
import '../../features/medicines/medicine_intake.dart';
import '../../features/pressure_diary/pressure_reading.dart';
import '../../features/settings/app_settings.dart';

/// Локальное хранилище. Hive — в приложении, память — в тестах.
abstract class LocalStore {
  List<PressureReading> readPressure();

  Future<void> writePressure(List<PressureReading> items);

  List<Medicine> readMedicines();

  Future<void> writeMedicines(List<Medicine> items);

  List<MedicineIntake> readIntakes();

  Future<void> writeIntakes(List<MedicineIntake> items);

  AppSettings readSettings();

  Future<void> writeSettings(AppSettings settings);

  /// Стирает дневник, лекарства и отметки. Настройки пишутся отдельно.
  Future<void> clearHealthData();
}
