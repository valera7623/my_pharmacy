import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/medicines/data/medicine_repository.dart';
import '../../features/medicines/intake_ledger.dart';
import '../../features/medicines/medicine.dart';
import '../../features/medicines/medicine_intake.dart';
import '../../features/pressure_diary/data/pressure_repository.dart';
import '../../features/pressure_diary/pressure_reading.dart';
import '../../features/settings/app_settings.dart';
import '../notifications/notification_service.dart';
import '../speech/speech_service.dart';
import '../storage/local_store.dart';

/// Хранилище передаётся из main или из теста.
final localStoreProvider = Provider<LocalStore>((ref) {
  throw StateError('LocalStore должен быть передан в ProviderScope');
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final speechServiceProvider = Provider<SpeechService>((ref) {
  return SpeechService();
});

final pressureRepositoryProvider = Provider<PressureRepository>((ref) {
  return PressureRepository(ref.watch(localStoreProvider));
});

final medicineRepositoryProvider = Provider<MedicineRepository>((ref) {
  return MedicineRepository(ref.watch(localStoreProvider));
});

/// Индекс нижней панели: 0 главная, 1 давление, 2 лекарства, 3 настройки.
final shellIndexProvider = NotifierProvider<ShellIndex, int>(ShellIndex.new);

class ShellIndex extends Notifier<int> {
  @override
  int build() => 0;

  void go(int index) => state = index;
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(localStoreProvider).readSettings();

  Future<void> update(AppSettings next) async {
    state = next;
    await ref.read(localStoreProvider).writeSettings(next);
  }

  void reload() {
    state = ref.read(localStoreProvider).readSettings();
  }
}

final pressureDiaryProvider =
    NotifierProvider<PressureDiaryController, List<PressureReading>>(
      PressureDiaryController.new,
    );

class PressureDiaryController extends Notifier<List<PressureReading>> {
  @override
  List<PressureReading> build() {
    return ref.read(pressureRepositoryProvider).loadAll();
  }

  Future<void> add(PressureReading reading) async {
    final next = [reading, ...state]
      ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    state = next;
    await ref.read(pressureRepositoryProvider).saveAll(next);
  }

  Future<void> remove(String id) async {
    final next = [
      for (final item in state)
        if (item.id != id) item,
    ];
    state = next;
    await ref.read(pressureRepositoryProvider).saveAll(next);
  }

  void reload() {
    state = ref.read(pressureRepositoryProvider).loadAll();
  }

  Future<void> replaceAll(List<PressureReading> items) async {
    final next = [...items]
      ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    state = next;
    await ref.read(pressureRepositoryProvider).saveAll(next);
  }
}

class MedicinesState {
  const MedicinesState({required this.medicines, required this.intakes});

  final List<Medicine> medicines;
  final List<MedicineIntake> intakes;

  Set<String> get takenSlots => {for (final intake in intakes) intake.slotKey};

  List<Medicine> get lowStock => [
    for (final medicine in medicines)
      if (medicine.isLowStock) medicine,
  ];
}

final medicinesProvider = NotifierProvider<MedicinesController, MedicinesState>(
  MedicinesController.new,
);

class MedicinesController extends Notifier<MedicinesState> {
  @override
  MedicinesState build() {
    final repo = ref.read(medicineRepositoryProvider);
    return MedicinesState(
      medicines: repo.loadMedicines(),
      intakes: repo.loadIntakes(),
    );
  }

  Future<void> saveMedicine(Medicine medicine) async {
    final exists = state.medicines.any((item) => item.id == medicine.id);
    final medicines = [
      if (!exists) medicine,
      for (final item in state.medicines)
        if (item.id == medicine.id) medicine else item,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    state = MedicinesState(medicines: medicines, intakes: state.intakes);
    await ref.read(medicineRepositoryProvider).saveMedicines(medicines);
  }

  Future<void> removeMedicine(String id) async {
    final medicines = [
      for (final item in state.medicines)
        if (item.id != id) item,
    ];
    final intakes = [
      for (final item in state.intakes)
        if (item.medicineId != id) item,
    ];
    state = MedicinesState(medicines: medicines, intakes: intakes);
    final repo = ref.read(medicineRepositoryProvider);
    await repo.saveMedicines(medicines);
    await repo.saveIntakes(intakes);
  }

  void reload() {
    final repo = ref.read(medicineRepositoryProvider);
    state = MedicinesState(
      medicines: repo.loadMedicines(),
      intakes: repo.loadIntakes(),
    );
  }

  Future<void> replaceAll({
    required List<Medicine> medicines,
    required List<MedicineIntake> intakes,
  }) async {
    final sorted = [...medicines]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    state = MedicinesState(medicines: sorted, intakes: intakes);
    final repo = ref.read(medicineRepositoryProvider);
    await repo.saveMedicines(sorted);
    await repo.saveIntakes(intakes);
  }

  /// Отметить приём и списать выбранное количество остатка.
  Future<bool> markTaken({
    required String medicineId,
    required DateTime scheduledAt,
  }) async {
    final next = IntakeLedger(
      medicines: state.medicines,
      intakes: state.intakes,
    ).markTaken(medicineId: medicineId, scheduledAt: scheduledAt);
    if (next.intakes.length == state.intakes.length) {
      return false;
    }
    state = MedicinesState(medicines: next.medicines, intakes: next.intakes);
    final repo = ref.read(medicineRepositoryProvider);
    await repo.saveMedicines(next.medicines);
    await repo.saveIntakes(next.intakes);
    return true;
  }

  /// Снять ошибочную отметку и вернуть списанный остаток.
  Future<bool> unmarkTaken({
    required String medicineId,
    required DateTime scheduledAt,
  }) async {
    final next = IntakeLedger(
      medicines: state.medicines,
      intakes: state.intakes,
    ).unmarkTaken(medicineId: medicineId, scheduledAt: scheduledAt);
    if (next.intakes.length == state.intakes.length) {
      return false;
    }
    state = MedicinesState(medicines: next.medicines, intakes: next.intakes);
    final repo = ref.read(medicineRepositoryProvider);
    await repo.saveMedicines(next.medicines);
    await repo.saveIntakes(next.intakes);
    return true;
  }
}

/// Сегодняшние слоты приёма для главной и списка лекарств.
final todayDosesProvider = Provider<List<PlannedDose>>((ref) {
  final state = ref.watch(medicinesProvider);
  final now = DateTime.now();
  final doses = <PlannedDose>[];
  for (final medicine in state.medicines) {
    if (!medicine.isScheduledOn(now)) {
      continue;
    }
    for (final time in medicine.times) {
      final scheduled = DateTime(
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      );
      doses.add(
        PlannedDose(
          medicineId: medicine.id,
          medicineName: medicine.name,
          dosage: medicine.dosage,
          scheduledAt: scheduled,
          taken: state.takenSlots.contains(
            MedicineIntake.slotKeyOf(medicine.id, scheduled),
          ),
        ),
      );
    }
  }
  doses.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  return doses;
});
