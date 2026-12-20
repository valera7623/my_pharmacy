import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/app_providers.dart';

enum PermissionKind { notifications, microphone, camera }

/// Короткое пояснение перед системным запросом разрешения.
Future<bool> explainPermission(
  BuildContext context,
  WidgetRef ref,
  PermissionKind kind,
) async {
  final settings = ref.read(settingsProvider);
  final already = switch (kind) {
    PermissionKind.notifications => settings.explainedNotifications,
    PermissionKind.microphone => settings.explainedMicrophone,
    PermissionKind.camera => settings.explainedCamera,
  };
  if (already) {
    return true;
  }
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(_title(kind)),
        content: Text(_message(kind)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Не сейчас'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Понятно'),
          ),
        ],
      );
    },
  );
  if (accepted != true) {
    return false;
  }
  final next = switch (kind) {
    PermissionKind.notifications => settings.copyWith(
      explainedNotifications: true,
    ),
    PermissionKind.microphone => settings.copyWith(explainedMicrophone: true),
    PermissionKind.camera => settings.copyWith(explainedCamera: true),
  };
  await ref.read(settingsProvider.notifier).update(next);
  return true;
}

String _title(PermissionKind kind) {
  return switch (kind) {
    PermissionKind.notifications => 'Нужны уведомления',
    PermissionKind.microphone => 'Нужен микрофон',
    PermissionKind.camera => 'Нужна камера',
  };
}

String _message(PermissionKind kind) {
  return switch (kind) {
    PermissionKind.notifications => 'Разрешите уведомления, чтобы приложение могло напомнить о давлении и лекарствах. Без этого напоминания не придут.',
    PermissionKind.microphone => 'Микрофон нужен только чтобы услышать число или название. Запись никуда не отправляется.',
    PermissionKind.camera => 'Камера нужна, чтобы сфотографировать упаковку лекарства. Фото хранится только на этом телефоне.',
  };
}
