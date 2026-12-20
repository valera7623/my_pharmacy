import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/backup/backup_actions.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dates.dart';
import '../../core/widgets/permission_explain.dart';
import '../../core/widgets/ui_kit.dart';
import 'about_screen.dart';
import 'app_settings.dart';

/// Имя, шрифт, тема, напоминания и данные приложения.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _name;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: ref.read(settingsProvider).userName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(AppSettings next) {
    return ref.read(settingsProvider.notifier).update(next);
  }

  Future<void> _pickPressureTime() async {
    final settings = ref.read(settingsProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.pressureReminderHour,
        minute: settings.pressureReminderMinute,
      ),
      helpText: 'Время измерения давления',
      cancelText: 'Отмена',
      confirmText: 'Готово',
    );
    if (picked == null) {
      return;
    }
    await _save(
      settings.copyWith(
        pressureReminderHour: picked.hour,
        pressureReminderMinute: picked.minute,
      ),
    );
  }

  Future<void> _togglePressureReminder(bool enabled) async {
    if (enabled) {
      final explained = await explainPermission(
        context,
        ref,
        PermissionKind.notifications,
      );
      if (!explained) {
        return;
      }
      final allowed = await ref
          .read(notificationServiceProvider)
          .requestPermission();
      if (!allowed && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Разрешите уведомления в настройках телефона, иначе напоминание не придёт.',
            ),
          ),
        );
      }
    }
    final settings = ref.read(settingsProvider);
    await _save(settings.copyWith(pressureReminderEnabled: enabled));
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      await BackupActions(ref).shareBackup();
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Не удалось подготовить файл копии. Попробуйте ещё раз.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _import() async {
    setState(() => _busy = true);
    try {
      final backup = await BackupActions(ref).pickBackup();
      if (backup == null || !mounted) {
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Заменить данные копией?'),
            content: const Text(
              'Текущие записи давления и лекарств на этом телефоне будут заменены данными из файла.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Оставить как есть'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Заменить'),
              ),
            ],
          );
        },
      );
      if (confirmed != true) {
        return;
      }
      await BackupActions(ref).restore(backup);
      if (mounted) {
        _name.text = ref.read(settingsProvider).userName;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Копия загружена.')));
      }
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Не удалось прочитать файл. Выберите копию «Моя аптека».',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Очистить все данные?'),
          content: const Text(
            'Будут удалены записи давления, лекарства, отметки о приёме и фото упаковок. Это нельзя отменить.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Оставить'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Удалить всё'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    setState(() => _busy = true);
    try {
      await BackupActions(ref).clearAll();
      if (mounted) {
        _name.clear();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Данные удалены.')));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          TextField(
            controller: _name,
            style: theme.textTheme.titleMedium,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Ваше имя',
              hintText: 'Как к вам обращаться',
            ),
            onSubmitted: (value) {
              _save(settings.copyWith(userName: value.trim()));
            },
          ),
          const SizedBox(height: 12),
          LargeOutlinedButton(
            label: 'Сохранить имя',
            icon: Icons.check,
            onPressed: () async {
              await _save(settings.copyWith(userName: _name.text.trim()));
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Имя сохранено.')));
              }
            },
          ),
          const SizedBox(height: 24),
          const SectionTitle('Размер букв'),
          RadioGroup<AppFontSize>(
            groupValue: settings.fontSize,
            onChanged: (value) {
              if (value != null) {
                _save(settings.copyWith(fontSize: value));
              }
            },
            child: Column(
              children: [
                for (final size in AppFontSize.values)
                  RadioListTile<AppFontSize>(
                    value: size,
                    title: Text(size.label),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SectionTitle('Тема'),
          RadioGroup<AppThemePreference>(
            groupValue: settings.theme,
            onChanged: (value) {
              if (value != null) {
                _save(settings.copyWith(theme: value));
              }
            },
            child: Column(
              children: [
                for (final mode in AppThemePreference.values)
                  RadioListTile<AppThemePreference>(
                    value: mode,
                    title: Text(mode.label),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SectionTitle('Напоминание о давлении'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Напоминать измерять давление'),
            value: settings.pressureReminderEnabled,
            onChanged: _busy ? null : _togglePressureReminder,
          ),
          Card(
            child: ListTile(
              leading: AccentIcon(
                icon: Icons.schedule,
                color: AppColors.sectionSettings(theme.brightness),
                size: 28,
                box: 48,
              ),
              title: const Text('Время напоминания'),
              subtitle: Text(
                AppDates.timeOfDay(
                  settings.pressureReminderHour,
                  settings.pressureReminderMinute,
                ),
              ),
              onTap: _pickPressureTime,
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Данные'),
          LargePrimaryButton(
            label: 'Экспортировать данные',
            icon: Icons.ios_share,
            onPressed: _busy ? null : _export,
          ),
          const SizedBox(height: 12),
          LargeOutlinedButton(
            label: 'Загрузить копию',
            icon: Icons.folder_open,
            onPressed: _busy ? null : _import,
          ),
          const SizedBox(height: 12),
          LargeOutlinedButton(
            label: 'Очистить все данные',
            icon: Icons.delete_outline,
            onPressed: _busy ? null : _clear,
          ),
          const SizedBox(height: 12),
          Text(
            'В файл копии входят записи давления и лекарств. Фото упаковок остаются на этом телефоне.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          LargeOutlinedButton(
            label: 'О приложении и данных',
            icon: Icons.info_outline,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
