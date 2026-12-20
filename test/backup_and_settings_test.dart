import 'package:flutter_test/flutter_test.dart';
import 'package:my_pharmacy/core/backup/app_backup.dart';
import 'package:my_pharmacy/core/notifications/notification_payload.dart';
import 'package:my_pharmacy/features/medicines/medicine.dart';
import 'package:my_pharmacy/features/pressure_diary/pressure_reading.dart';
import 'package:my_pharmacy/features/settings/app_settings.dart';

void main() {
  test('старые настройки без онбординга считаются уже пройденными', () {
    final settings = AppSettings.fromMap({
      'userName': 'Анна',
      'fontSize': 'large',
      'theme': 'light',
    });

    expect(settings.userName, 'Анна');
    expect(settings.onboardingCompleted, isTrue);
  });

  test('новая установка показывает онбординг', () {
    expect(const AppSettings().onboardingCompleted, isFalse);
    expect(AppSettings.fromMap(null).onboardingCompleted, isFalse);
  });

  test('копия данных читается обратно без потерь', () {
    final backup = AppBackup(
      exportedAt: DateTime(2026, 12, 20, 12),
      settings: const AppSettings(userName: 'Иван', onboardingCompleted: true),
      pressure: [
        PressureReading(
          id: 'p1',
          systolic: 128,
          diastolic: 82,
          pulse: 70,
          measuredAt: DateTime(2026, 12, 19, 8, 30),
        ),
      ],
      medicines: [
        Medicine(
          id: 'm1',
          name: 'Конкор',
          dosage: '5 мг',
          form: MedicineForm.tablet,
          remaining: 12,
          times: const [MedicineTime(hour: 9, minute: 0)],
          createdAt: DateTime(2026, 12, 1),
          doseAmount: 1,
          remindersEnabled: false,
        ),
      ],
      intakes: const [],
    );

    final restored = AppBackup.fromJson(backup.toJson());
    expect(restored.settings.userName, 'Иван');
    expect(restored.pressure.single.systolic, 128);
    expect(restored.medicines.single.remindersEnabled, isFalse);
    expect(restored.medicines.single.remaining, 12);
  });

  test('чужой файл копии отклоняется', () {
    expect(
      () => AppBackup.fromJson('{"app":"other","formatVersion":1}'),
      throwsFormatException,
    );
  });

  test('payload уведомления лекарства разбирается', () {
    const payload = MedicineNotificationPayload(
      medicineId: 'm1',
      hour: 9,
      minute: 5,
    );
    final parsed = MedicineNotificationPayload.tryParse(payload.encode());
    expect(parsed?.medicineId, 'm1');
    expect(
      parsed?.scheduledToday(DateTime(2026, 12, 20, 18)),
      DateTime(2026, 12, 20, 9, 5),
    );
  });
}
