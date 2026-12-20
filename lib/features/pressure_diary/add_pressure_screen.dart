import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/speech/russian_speech_parser.dart';
import '../../core/utils/app_dates.dart';
import '../../core/utils/ids.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/voice_mic_button.dart';
import 'pressure_reading.dart';
import 'pressure_status.dart';

/// Добавление измерения: крупные степперы, голос и понятная проверка.
class AddPressureScreen extends ConsumerStatefulWidget {
  const AddPressureScreen({super.key});

  @override
  ConsumerState<AddPressureScreen> createState() => _AddPressureScreenState();
}

class _AddPressureScreenState extends ConsumerState<AddPressureScreen> {
  int _systolic = 120;
  int _diastolic = 80;
  int _pulse = 70;
  DateTime _measuredAt = DateTime.now();
  bool _saving = false;

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _measuredAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      helpText: 'Дата измерения',
      cancelText: 'Отмена',
      confirmText: 'Готово',
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_measuredAt),
      helpText: 'Время измерения',
      cancelText: 'Отмена',
      confirmText: 'Готово',
    );
    if (time == null || !mounted) {
      return;
    }
    setState(() {
      _measuredAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _applyAllSpeech(String text) {
    final numbers = RussianSpeechParser.extractNumbers(text);
    if (numbers.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Услышал: «$text». Скажите два или три числа, например: 120 на 80, пульс 72.',
          ),
        ),
      );
      return;
    }
    setState(() {
      _systolic = numbers[0].clamp(60, 260);
      _diastolic = numbers[1].clamp(30, 180);
      if (numbers.length >= 3) {
        _pulse = numbers[2].clamp(30, 220);
      }
    });
  }

  void _applySingleSpeech(String text, void Function(int value) apply) {
    final number = RussianSpeechParser.firstNumber(text);
    if (number == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Услышал: «$text». Не разобрал число, попробуйте ещё раз.',
          ),
        ),
      );
      return;
    }
    setState(() => apply(number));
  }

  Future<void> _save() async {
    if (!isValidPressure(
      systolic: _systolic,
      diastolic: _diastolic,
      pulse: _pulse,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Проверьте числа: верхнее должно быть больше нижнего.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    await ref
        .read(pressureDiaryProvider.notifier)
        .add(
          PressureReading(
            id: createId(),
            systolic: _systolic,
            diastolic: _diastolic,
            pulse: _pulse,
            measuredAt: _measuredAt,
          ),
        );
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = classifyPressure(_systolic, _diastolic);

    return Scaffold(
      appBar: AppBar(title: const Text('Новое измерение')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Введите числа кнопками или скажите их вслух, не торопясь. Например: 120 на 80.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          VoiceListenButton(
            label: 'Сказать все числа сразу',
            onText: _applyAllSpeech,
          ),
          const SizedBox(height: 16),
          NumberStepper(
            label: 'Верхнее (систолическое)',
            hint: 'Обычно от 90 до 180',
            value: _systolic,
            min: 60,
            max: 260,
            onChanged: (value) => setState(() => _systolic = value),
            onVoice: null,
          ),
          const SizedBox(height: 8),
          VoiceListenButton(
            label: 'Сказать верхнее',
            onText: (text) => _applySingleSpeech(
              text,
              (value) => _systolic = value.clamp(60, 260),
            ),
          ),
          const SizedBox(height: 16),
          NumberStepper(
            label: 'Нижнее (диастолическое)',
            hint: 'Обычно от 60 до 110',
            value: _diastolic,
            min: 30,
            max: 180,
            onChanged: (value) => setState(() => _diastolic = value),
          ),
          const SizedBox(height: 8),
          VoiceListenButton(
            label: 'Сказать нижнее',
            onText: (text) => _applySingleSpeech(
              text,
              (value) => _diastolic = value.clamp(30, 180),
            ),
          ),
          const SizedBox(height: 16),
          NumberStepper(
            label: 'Пульс',
            hint: 'Ударов в минуту',
            value: _pulse,
            min: 30,
            max: 220,
            onChanged: (value) => setState(() => _pulse = value),
          ),
          const SizedBox(height: 8),
          VoiceListenButton(
            label: 'Сказать пульс',
            onText: (text) => _applySingleSpeech(
              text,
              (value) => _pulse = value.clamp(30, 220),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event, size: 32),
              title: const Text('Дата и время'),
              subtitle: Text(
                '${AppDates.dayMonthYear(_measuredAt)}, ${AppDates.time(_measuredAt)}',
              ),
              trailing: const Icon(Icons.edit, size: 28),
              onTap: _pickDateTime,
            ),
          ),
          const SizedBox(height: 16),
          StatusBadge(
            label: 'Оценка: ${level.label}',
            color: level.color(dark: theme.brightness == Brightness.dark),
          ),
          const SizedBox(height: 20),
          LargePrimaryButton(
            label: _saving ? 'Сохраняю…' : 'Сохранить измерение',
            icon: Icons.check,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
