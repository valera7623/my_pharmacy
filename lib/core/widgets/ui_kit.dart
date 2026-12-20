import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Цветная иконка на мягком круге: так разделы отличаются друг от друга.
class AccentIcon extends StatelessWidget {
  const AccentIcon({
    super.key,
    required this.icon,
    required this.color,
    this.background,
    this.size = 32,
    this.box = 56,
  });

  final IconData icon;
  final Color color;
  final Color? background;
  final double size;
  final double box;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: box,
      height: box,
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, size: size, color: color),
    );
  }
}

/// Крупная основная кнопка с иконкой и подписью.
class LargePrimaryButton extends StatelessWidget {
  const LargePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? Text(label, textAlign: TextAlign.center)
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28),
              const SizedBox(width: 12),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppConstants.minTapSize),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: onPressed, child: child),
      ),
    );
  }
}

/// Крупная вторичная кнопка.
class LargeOutlinedButton extends StatelessWidget {
  const LargeOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? Text(label, textAlign: TextAlign.center)
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28),
              const SizedBox(width: 12),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppConstants.minTapSize),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(onPressed: onPressed, child: child),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        children: [
          AccentIcon(icon: icon, color: accent, size: 36, box: 72),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color),
      ),
    );
  }
}

/// Крупный степпер: минус, число, плюс. Удобнее мелкой клавиатуры.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
    required this.min,
    required this.max,
    this.onVoice,
  });

  final String label;
  final String hint;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final VoidCallback? onVoice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.heading(theme.brightness),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hint,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StepButton(
                  icon: Icons.remove,
                  label: 'Меньше',
                  onPressed: value > min ? () => onChanged(value - 1) : null,
                ),
                Expanded(
                  child: Text(
                    '$value',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall,
                  ),
                ),
                _StepButton(
                  icon: Icons.add,
                  label: 'Больше',
                  onPressed: value < max ? () => onChanged(value + 1) : null,
                ),
              ],
            ),
            if (onVoice != null) ...[
              const SizedBox(height: 12),
              LargeOutlinedButton(
                label: 'Сказать число',
                icon: Icons.mic,
                onPressed: onVoice,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: 72,
        height: 72,
        child: FilledButton.tonal(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Icon(icon, size: 36),
        ),
      ),
    );
  }
}
