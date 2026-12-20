import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dates.dart';
import '../../core/widgets/ui_kit.dart';
import '../medicines/medicine.dart';
import '../medicines/medicine_form_screen.dart';
import '../pressure_diary/add_pressure_screen.dart';

/// Главная: приветствие и две большие карточки разделов.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final readings = ref.watch(pressureDiaryProvider);
    final medicines = ref.watch(medicinesProvider);
    final doses = ref.watch(todayDosesProvider);
    final theme = Theme.of(context);
    final name = settings.userName.trim();
    final greeting = name.isEmpty ? 'Здравствуйте' : 'Здравствуйте, $name';
    final last = readings.isEmpty ? null : readings.first;
    final pending = doses.where((dose) => !dose.taken).length;
    final brightness = theme.brightness;

    return Scaffold(
      appBar: AppBar(title: const Text('Моя аптека')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(greeting, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Выберите раздел. Всё крупно и по шагам.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          _HomeCard(
            icon: Icons.monitor_heart,
            title: 'Давление',
            subtitle: last == null
                ? 'Записать новое измерение'
                : 'Последнее: ${last.summary}',
            accent: AppColors.sectionPressure(brightness),
            accentSoft: AppColors.sectionPressureSoft(brightness),
            onTap: () => ref.read(shellIndexProvider.notifier).go(1),
          ),
          const SizedBox(height: 16),
          _HomeCard(
            icon: Icons.medication,
            title: 'Лекарства',
            subtitle: medicines.medicines.isEmpty
                ? 'Добавить препарат и расписание'
                : pending == 0
                ? 'На сегодня все приёмы отмечены'
                : 'Осталось принять сегодня: $pending',
            accent: AppColors.sectionMedicine(brightness),
            accentSoft: AppColors.sectionMedicineSoft(brightness),
            onTap: () => ref.read(shellIndexProvider.notifier).go(2),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Быстрые действия'),
          LargePrimaryButton(
            label: 'Записать давление',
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
            label: 'Добавить лекарство',
            icon: Icons.add,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MedicineFormScreen(),
                ),
              );
            },
          ),
          if (medicines.lowStock.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionTitle('Заканчиваются'),
            for (final medicine in medicines.lowStock)
              Card(
                child: ListTile(
                  leading: AccentIcon(
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.sectionPressure(brightness),
                    background: AppColors.sectionPressureSoft(brightness),
                  ),
                  title: Text(medicine.name),
                  subtitle: Text(
                    'Осталось ${medicine.remaining} ${medicine.form.unitLabel}',
                  ),
                ),
              ),
          ],
          if (doses.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionTitle('Приём сегодня'),
            for (final dose in doses.take(4))
              Card(
                child: ListTile(
                  leading: AccentIcon(
                    icon: dose.taken ? Icons.check_circle : Icons.schedule,
                    color: dose.taken
                        ? AppColors.sectionMedicine(brightness)
                        : AppColors.sectionHome(brightness),
                    background: dose.taken
                        ? AppColors.sectionMedicineSoft(brightness)
                        : AppColors.sectionHomeSoft(brightness),
                  ),
                  title: Text(dose.medicineName),
                  subtitle: Text(
                    dose.taken
                        ? '${AppDates.time(dose.scheduledAt)} · принято'
                        : '${AppDates.time(dose.scheduledAt)} · ${dose.dosage}',
                  ),
                  onTap: () => ref.read(shellIndexProvider.notifier).go(2),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.accentSoft,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color accentSoft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: accent, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          child: Row(
            children: [
              AccentIcon(
                icon: icon,
                color: accent,
                background: accentSoft,
                size: 40,
                box: 72,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 36, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
