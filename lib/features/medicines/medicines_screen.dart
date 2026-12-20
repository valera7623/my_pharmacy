import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dates.dart';
import '../../core/widgets/ui_kit.dart';
import 'medicine.dart';
import 'medicine_form_screen.dart';
import 'medicine_intake.dart';

/// Список лекарств, сегодняшние приёмы и предупреждения об остатке.
class MedicinesScreen extends ConsumerWidget {
  const MedicinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(medicinesProvider);
    final doses = ref.watch(todayDosesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Лекарства')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          LargePrimaryButton(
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
          const SizedBox(height: 20),
          if (doses.isNotEmpty) ...[
            const SectionTitle('Сегодня принять'),
            for (final dose in doses)
              _DoseCard(
                dose: dose,
                onTaken: dose.taken
                    ? null
                    : () {
                        ref
                            .read(medicinesProvider.notifier)
                            .markTaken(
                              medicineId: dose.medicineId,
                              scheduledAt: dose.scheduledAt,
                            );
                      },
                onUndo: dose.taken
                    ? () {
                        ref
                            .read(medicinesProvider.notifier)
                            .unmarkTaken(
                              medicineId: dose.medicineId,
                              scheduledAt: dose.scheduledAt,
                            );
                      }
                    : null,
              ),
            const SizedBox(height: 12),
          ],
          const SectionTitle('Мои лекарства'),
          if (state.medicines.isEmpty)
            EmptyState(
              icon: Icons.medication_outlined,
              title: 'Список пуст',
              message: 'Добавьте препарат, время приёма и остаток. Когда выпьете лекарство, нажмите «Принял».',
              color: AppColors.sectionMedicine(Theme.of(context).brightness),
            )
          else
            for (final medicine in state.medicines)
              _MedicineCard(
                medicine: medicine,
                onOpen: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => MedicineFormScreen(existing: medicine),
                    ),
                  );
                },
                onDelete: () => _confirmDelete(context, ref, medicine),
              ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Medicine medicine,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Удалить лекарство?'),
          content: Text(medicine.name),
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
      await ref.read(medicinesProvider.notifier).removeMedicine(medicine.id);
    }
  }
}

class _DoseCard extends StatelessWidget {
  const _DoseCard({
    required this.dose,
    required this.onTaken,
    required this.onUndo,
  });

  final PlannedDose dose;
  final VoidCallback? onTaken;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                dose.medicineName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${AppDates.time(dose.scheduledAt)} · ${dose.dosage}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              if (dose.taken) ...[
                StatusBadge(
                  label: 'Принято',
                  color: AppColors.sectionMedicine(
                    Theme.of(context).brightness,
                  ),
                ),
                const SizedBox(height: 12),
                LargeOutlinedButton(
                  label: 'Отменить отметку',
                  icon: Icons.undo,
                  onPressed: onUndo,
                ),
              ] else
                LargePrimaryButton(
                  label: 'Принял',
                  icon: Icons.check,
                  onPressed: onTaken,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({
    required this.medicine,
    required this.onOpen,
    required this.onDelete,
  });

  final Medicine medicine;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photo = medicine.photoPath;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (photo != null && File(photo).existsSync())
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          File(photo),
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      AccentIcon(
                        icon: Icons.medication,
                        color: AppColors.sectionMedicine(theme.brightness),
                        background: AppColors.sectionMedicineSoft(
                          theme.brightness,
                        ),
                        size: 34,
                        box: 64,
                      ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medicine.name,
                            style: theme.textTheme.titleLarge,
                          ),
                          Text(
                            [
                              if (medicine.dosage.isNotEmpty) medicine.dosage,
                              medicine.form.label,
                            ].join(' · '),
                            style: theme.textTheme.bodyLarge,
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
                const SizedBox(height: 10),
                Text(medicine.scheduleLabel, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 6),
                Text(
                  medicine.remindersEnabled
                      ? 'Напоминания включены'
                      : 'Напоминания выключены',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Осталось ${medicine.remaining} ${medicine.form.unitLabel}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: medicine.isLowStock
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurface,
                  ),
                ),
                if (medicine.isLowStock) ...[
                  const SizedBox(height: 8),
                  StatusBadge(
                    label: 'Пора купить',
                    color: theme.colorScheme.error,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
