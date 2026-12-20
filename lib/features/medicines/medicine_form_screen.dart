import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/providers/app_providers.dart';
import '../../core/speech/russian_speech_parser.dart';
import '../../core/utils/app_dates.dart';
import '../../core/utils/ids.dart';
import '../../core/widgets/permission_explain.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/voice_mic_button.dart';
import 'medicine.dart';

/// Добавление и правка лекарства: название, доза, расписание, остаток, фото.
class MedicineFormScreen extends ConsumerStatefulWidget {
  const MedicineFormScreen({super.key, this.existing});

  final Medicine? existing;

  @override
  ConsumerState<MedicineFormScreen> createState() => _MedicineFormScreenState();
}

class _MedicineFormScreenState extends ConsumerState<MedicineFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _dosage;
  late final TextEditingController _notes;
  late MedicineForm _form;
  late int _remaining;
  late int _threshold;
  late int _doseAmount;
  late bool _remindersEnabled;
  late bool _everyDay;
  late List<int> _weekdays;
  late List<MedicineTime> _times;
  String? _photoPath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _dosage = TextEditingController(text: existing?.dosage ?? '');
    _notes = TextEditingController(text: existing?.notes ?? '');
    _form = existing?.form ?? MedicineForm.tablet;
    _remaining = existing?.remaining ?? 30;
    _threshold = existing?.lowStockThreshold ?? 7;
    _doseAmount = existing?.doseAmount ?? _form.defaultDoseAmount;
    _remindersEnabled = existing?.remindersEnabled ?? true;
    _everyDay = existing?.everyDay ?? true;
    _weekdays = [
      ...(existing?.weekdays ?? const [1, 2, 3, 4, 5, 6, 7]),
    ];
    _times = [
      ...(existing?.times ?? const [MedicineTime(hour: 9, minute: 0)]),
    ];
    _photoPath = existing?.photoPath;
  }

  @override
  void dispose() {
    _name.dispose();
    _dosage.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Время приёма',
      cancelText: 'Отмена',
      confirmText: 'Готово',
    );
    if (picked == null) {
      return;
    }
    final time = MedicineTime(hour: picked.hour, minute: picked.minute);
    if (_times.contains(time)) {
      return;
    }
    setState(() {
      _times = [..._times, time]
        ..sort((a, b) {
          final left = a.hour * 60 + a.minute;
          final right = b.hour * 60 + b.minute;
          return left.compareTo(right);
        });
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (source == ImageSource.camera) {
      final explained = await explainPermission(
        context,
        ref,
        PermissionKind.camera,
      );
      if (!explained) {
        return;
      }
    }
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, imageQuality: 80);
    if (file == null) {
      return;
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      final photos = Directory('${dir.path}/medicine_photos');
      if (!photos.existsSync()) {
        photos.createSync(recursive: true);
      }
      final id = widget.existing?.id ?? createId();
      final dest = File('${photos.path}/$id.jpg');
      await File(file.path).copy(dest.path);
      if (!mounted) {
        return;
      }
      setState(() => _photoPath = dest.path);
    } on Object {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить фото.')),
      );
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Напишите название лекарства.')),
      );
      return;
    }
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавьте хотя бы одно время приёма.')),
      );
      return;
    }
    if (!_everyDay && _weekdays.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Выберите дни недели.')));
      return;
    }
    if (_remindersEnabled) {
      final explained = await explainPermission(
        context,
        ref,
        PermissionKind.notifications,
      );
      if (explained) {
        final allowed = await ref
            .read(notificationServiceProvider)
            .requestPermission();
        if (!allowed && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Лекарство сохранится, но напоминание придёт только после разрешения уведомлений.',
              ),
            ),
          );
        }
      }
    }
    setState(() => _saving = true);
    final medicine = Medicine(
      id: widget.existing?.id ?? createId(),
      name: name,
      dosage: _dosage.text.trim(),
      form: _form,
      remaining: _remaining,
      lowStockThreshold: _threshold,
      times: _times,
      everyDay: _everyDay,
      weekdays: _everyDay ? const [1, 2, 3, 4, 5, 6, 7] : _weekdays,
      photoPath: _photoPath,
      notes: _notes.text.trim(),
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
      doseAmount: _doseAmount,
      remindersEnabled: _remindersEnabled,
    );
    await ref.read(medicinesProvider.notifier).saveMedicine(medicine);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Лекарство' : 'Новое лекарство')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          TextField(
            controller: _name,
            style: theme.textTheme.titleMedium,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Название',
              hintText: 'Например, Конкор',
            ),
          ),
          const SizedBox(height: 12),
          VoiceListenButton(
            label: 'Сказать название',
            onText: (text) => setState(() => _name.text = text),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _dosage,
            style: theme.textTheme.titleMedium,
            decoration: const InputDecoration(
              labelText: 'Дозировка',
              hintText: 'Например, 5 мг',
            ),
          ),
          const SizedBox(height: 12),
          VoiceListenButton(
            label: 'Сказать дозировку',
            onText: (text) {
              final number = RussianSpeechParser.firstNumber(text);
              setState(() {
                _dosage.text = number == null ? text : '$number мг';
              });
              if (number == null && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Услышал: «$text». Если число неверное, поправьте его вручную.',
                    ),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 20),
          const SectionTitle('Форма'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final form in MedicineForm.values)
                ChoiceChip(
                  label: Text(form.label),
                  selected: _form == form,
                  onSelected: (_) {
                    setState(() {
                      if (_doseAmount == _form.defaultDoseAmount) {
                        _doseAmount = form.defaultDoseAmount;
                      }
                      _form = form;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          NumberStepper(
            label: 'Сколько осталось',
            hint: 'Считаем в ${_form.unitLabel}',
            value: _remaining,
            min: 0,
            max: 500,
            onChanged: (value) => setState(() => _remaining = value),
          ),
          const SizedBox(height: 12),
          NumberStepper(
            label: 'Списывать за один приём',
            hint: _form.doseHint,
            value: _doseAmount,
            min: 0,
            max: 50,
            onChanged: (value) => setState(() => _doseAmount = value),
          ),
          const SizedBox(height: 12),
          NumberStepper(
            label: 'Предупредить, когда останется',
            hint: 'Напомним заранее купить лекарство',
            value: _threshold,
            min: 1,
            max: 60,
            onChanged: (value) => setState(() => _threshold = value),
          ),
          const SizedBox(height: 20),
          const SectionTitle('Когда принимать'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Напоминать об этом лекарстве'),
            value: _remindersEnabled,
            onChanged: (value) => setState(() => _remindersEnabled = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Каждый день'),
            value: _everyDay,
            onChanged: (value) => setState(() => _everyDay = value),
          ),
          if (!_everyDay)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var day = 1; day <= 7; day++)
                  FilterChip(
                    label: Text(AppDates.weekdayShort(day)),
                    selected: _weekdays.contains(day),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _weekdays = [..._weekdays, day]..sort();
                        } else {
                          _weekdays = [
                            for (final item in _weekdays)
                              if (item != day) item,
                          ];
                        }
                      });
                    },
                  ),
              ],
            ),
          const SizedBox(height: 12),
          for (final time in _times)
            Card(
              child: ListTile(
                leading: const Icon(Icons.schedule, size: 32),
                title: Text(time.label),
                trailing: IconButton(
                  tooltip: 'Убрать время',
                  onPressed: _times.length == 1
                      ? null
                      : () {
                          setState(() {
                            _times = [
                              for (final item in _times)
                                if (item != time) item,
                            ];
                          });
                        },
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          const SizedBox(height: 12),
          LargeOutlinedButton(
            label: 'Добавить время',
            icon: Icons.add,
            onPressed: _addTime,
          ),
          const SizedBox(height: 20),
          const SectionTitle('Фото упаковки'),
          if (_photoPath != null && File(_photoPath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                File(_photoPath!),
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 12),
          LargeOutlinedButton(
            label: 'Сфотографировать',
            icon: Icons.photo_camera,
            onPressed: () => _pickPhoto(ImageSource.camera),
          ),
          const SizedBox(height: 12),
          LargeOutlinedButton(
            label: 'Выбрать из галереи',
            icon: Icons.photo,
            onPressed: () => _pickPhoto(ImageSource.gallery),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _notes,
            style: theme.textTheme.bodyLarge,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Заметка, если нужна'),
          ),
          const SizedBox(height: 24),
          LargePrimaryButton(
            label: _saving ? 'Сохраняю…' : 'Сохранить лекарство',
            icon: Icons.check,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
