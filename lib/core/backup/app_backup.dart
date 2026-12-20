import 'dart:convert';

import '../../features/medicines/medicine.dart';
import '../../features/medicines/medicine_intake.dart';
import '../../features/pressure_diary/pressure_reading.dart';
import '../../features/settings/app_settings.dart';

/// Резервная копия дневника и лекарств. Фото упаковок в файл не входят.
class AppBackup {
  const AppBackup({
    required this.settings,
    required this.pressure,
    required this.medicines,
    required this.intakes,
    required this.exportedAt,
  });

  static const formatVersion = 1;
  static const appId = 'my_pharmacy';

  final AppSettings settings;
  final List<PressureReading> pressure;
  final List<Medicine> medicines;
  final List<MedicineIntake> intakes;
  final DateTime exportedAt;

  Map<String, dynamic> toMap() {
    return {
      'app': appId,
      'formatVersion': formatVersion,
      'exportedAt': exportedAt.toIso8601String(),
      'settings': settings.toMap(),
      'pressure': [for (final item in pressure) item.toMap()],
      'medicines': [for (final item in medicines) item.toMap()],
      'intakes': [for (final item in intakes) item.toMap()],
    };
  }

  String toJson() => const JsonEncoder.withIndent('  ').convert(toMap());

  factory AppBackup.fromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map) {
      throw const FormatException('Файл копии повреждён.');
    }
    return AppBackup.fromMap(Map<String, dynamic>.from(decoded));
  }

  factory AppBackup.fromMap(Map<String, dynamic> map) {
    if (map['app'] != appId) {
      throw const FormatException('Это не копия приложения «Моя аптека».');
    }
    final version = map['formatVersion'];
    if (version is! int || version > formatVersion) {
      throw const FormatException(
        'Эта копия сделана в более новой версии приложения.',
      );
    }
    return AppBackup(
      exportedAt:
          DateTime.tryParse(map['exportedAt'] as String? ?? '') ??
          DateTime.now(),
      settings: AppSettings.fromMap(
        map['settings'] is Map
            ? Map<dynamic, dynamic>.from(map['settings'] as Map)
            : null,
      ),
      pressure: [
        for (final item in (map['pressure'] as List? ?? const []))
          PressureReading.fromMap(Map<dynamic, dynamic>.from(item as Map)),
      ],
      medicines: [
        for (final item in (map['medicines'] as List? ?? const []))
          Medicine.fromMap(Map<dynamic, dynamic>.from(item as Map)),
      ],
      intakes: [
        for (final item in (map['intakes'] as List? ?? const []))
          MedicineIntake.fromMap(Map<dynamic, dynamic>.from(item as Map)),
      ],
    );
  }
}
