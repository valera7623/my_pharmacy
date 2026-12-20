import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';

/// Версия, назначение приложения и понятная политика данных.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const privacySummary =
      '«Моя аптека» работает без интернета. Дневник давления, список лекарств и фото упаковок хранятся только на этом телефоне. Приложение не создаёт аккаунт и не отправляет записи разработчику или третьим лицам.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return Scaffold(
      appBar: AppBar(title: const Text('О приложении')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Center(
            child: AccentIcon(
              icon: Icons.health_and_safety_outlined,
              color: AppColors.heading(brightness),
              size: 40,
              box: 80,
            ),
          ),
          const SizedBox(height: 16),
          Text(AppConstants.appName, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Версия ${AppConstants.appVersion}',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          const SectionTitle('Что делает приложение'),
          Text(
            'Помогает вести дневник давления и помнить о приёме лекарств. Это помощник для ежедневных записей, а не медицинский прибор и не замена врачу.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          const SectionTitle('Где хранятся данные'),
          Text(privacySummary, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 12),
          Text(
            'Чтобы удалить все данные, откройте Настройки и нажмите «Очистить все данные». Можно также очистить данные приложения в настройках телефона.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          const SectionTitle('Разрешения'),
          Text(
            'Микрофон нужен только для голосового ввода. Камера и галерея — только для фото упаковки. Уведомления — только для напоминаний. Эти разрешения можно не давать: дневник всё равно можно вести вручную.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          const SectionTitle('Важно'),
          Text(
            AppConstants.pressureDisclaimer,
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
