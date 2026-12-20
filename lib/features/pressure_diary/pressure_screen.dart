import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dates.dart';
import '../../core/widgets/ui_kit.dart';
import 'add_pressure_screen.dart';
import 'pressure_chart.dart';
import 'pressure_export.dart';
import 'pressure_reading.dart';
import 'pressure_status.dart';

/// Дневник: последнее значение, график, список и экспорт.
class PressureScreen extends ConsumerWidget {
  const PressureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readings = ref.watch(pressureDiaryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Давление')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          LargePrimaryButton(
            label: 'Добавить измерение',
            icon: Icons.add,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddPressureScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          LargeOutlinedButton(
            label: 'Поделиться дневником',
            icon: Icons.ios_share,
            onPressed: readings.isEmpty
                ? null
                : () => sharePressureCsv(readings),
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.pressureDisclaimer,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (readings.isEmpty)
            EmptyState(
              icon: Icons.monitor_heart_outlined,
              title: 'Пока нет записей',
              message: 'Нажмите «Добавить измерение» после того, как измерите давление. Запись сохранится только на этом телефоне.',
              color: AppColors.sectionPressure(theme.brightness),
            )
          else ...[
            const SectionTitle('График'),
            PressureChart(readings: readings),
            const SizedBox(height: 20),
            const SectionTitle('История'),
            for (final reading in readings)
              _ReadingTile(
                reading: reading,
                onDelete: () => _confirmDelete(context, ref, reading),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PressureReading reading,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Удалить запись?'),
          content: Text(
            '${reading.summary}\n${AppDates.dayMonthYear(reading.measuredAt)}, ${AppDates.time(reading.measuredAt)}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Оставить'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await ref.read(pressureDiaryProvider.notifier).remove(reading.id);
    }
  }
}

class _ReadingTile extends StatelessWidget {
  const _ReadingTile({required this.reading, required this.onDelete});

  final PressureReading reading;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = reading.level.color(
      dark: theme.brightness == Brightness.dark,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 72,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${reading.systolic} / ${reading.diastolic}',
                      style: theme.textTheme.headlineSmall,
                    ),
                    Text(
                      'Пульс ${reading.pulse} · ${reading.level.label}',
                      style: theme.textTheme.bodyLarge?.copyWith(color: color),
                    ),
                    Text(
                      '${AppDates.dayMonthYear(reading.measuredAt)}, ${AppDates.time(reading.measuredAt)}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Удалить',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
