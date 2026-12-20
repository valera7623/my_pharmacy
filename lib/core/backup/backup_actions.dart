import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/medicines/medicine.dart';
import '../providers/app_providers.dart';
import 'app_backup.dart';

/// Собрать, отправить, загрузить и очистить локальные данные.
class BackupActions {
  BackupActions(this._ref);

  final WidgetRef _ref;

  AppBackup snapshot() {
    final store = _ref.read(localStoreProvider);
    return AppBackup(
      settings: store.readSettings(),
      pressure: store.readPressure(),
      medicines: store.readMedicines(),
      intakes: store.readIntakes(),
      exportedAt: DateTime.now(),
    );
  }

  Future<void> shareBackup() async {
    final json = snapshot().toJson();
    const name = 'moya_apteka_kopiya.json';
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            utf8.encode(json),
            mimeType: 'application/json',
            name: name,
          ),
        ],
        fileNameOverrides: [name],
        subject: 'Копия данных «Моя аптека»',
        text: 'Резервная копия дневника давления и лекарств.',
      ),
    );
  }

  Future<AppBackup?> pickBackup() async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Выберите файл копии',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) {
      return null;
    }
    final bytes = await file.readAsBytes();
    return AppBackup.fromJson(utf8.decode(bytes));
  }

  Future<void> restore(AppBackup backup) async {
    final store = _ref.read(localStoreProvider);
    final medicines = [
      for (final medicine in backup.medicines) _withoutMissingPhoto(medicine),
    ];
    await store.writePressure(backup.pressure);
    await store.writeMedicines(medicines);
    await store.writeIntakes(backup.intakes);
    final current = store.readSettings();
    await store.writeSettings(
      backup.settings.copyWith(
        onboardingCompleted: true,
        fontSize: current.fontSize,
        theme: current.theme,
      ),
    );
    _ref.read(settingsProvider.notifier).reload();
    _ref.read(pressureDiaryProvider.notifier).reload();
    _ref.read(medicinesProvider.notifier).reload();
  }

  Future<void> clearAll() async {
    final store = _ref.read(localStoreProvider);
    final current = store.readSettings();
    await store.clearHealthData();
    await _deletePhotos();
    await store.writeSettings(current.copyWith(userName: ''));
    _ref.read(settingsProvider.notifier).reload();
    _ref.read(pressureDiaryProvider.notifier).reload();
    _ref.read(medicinesProvider.notifier).reload();
    await _ref.read(notificationServiceProvider).cancelAll();
  }

  Medicine _withoutMissingPhoto(Medicine medicine) {
    final path = medicine.photoPath;
    if (path == null || path.isEmpty) {
      return medicine;
    }
    if (File(path).existsSync()) {
      return medicine;
    }
    return medicine.copyWith(clearPhoto: true);
  }

  Future<void> _deletePhotos() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final photos = Directory('${dir.path}/medicine_photos');
      if (photos.existsSync()) {
        await photos.delete(recursive: true);
      }
    } on Object {
      // На вебе и в тестах каталога документов может не быть.
    }
  }
}
