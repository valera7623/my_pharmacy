import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';

/// Первый запуск: коротко объясняем приложение и хранение данных.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;

  static const _pages = [
    _OnboardingPage(
      icon: Icons.favorite_outline,
      colorKind: _PageColor.home,
      title: 'Моя аптека',
      text: 'Здесь можно записывать давление и не забывать лекарства. Всё крупно и по шагам.',
    ),
    _OnboardingPage(
      icon: Icons.phone_android,
      colorKind: _PageColor.settings,
      title: 'Данные остаются на телефоне',
      text: 'Приложение работает без интернета. Записи хранятся только на этом устройстве и никуда не отправляются.',
    ),
    _OnboardingPage(
      icon: Icons.monitor_heart,
      colorKind: _PageColor.pressure,
      title: 'Давление',
      text: 'Нажмите «Записать давление», поставьте числа кнопками или голосом и сохраните. Цвет — только ориентир для дневника, не диагноз.',
    ),
    _OnboardingPage(
      icon: Icons.medication,
      colorKind: _PageColor.medicine,
      title: 'Лекарства',
      text: 'Добавьте препарат и время приёма. Когда выпьете лекарство, нажмите «Принял». Если нажали по ошибке, отметку можно снять.',
    ),
  ];

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final settings = ref.read(settingsProvider);
    await ref
        .read(settingsProvider.notifier)
        .update(settings.copyWith(onboardingCompleted: true));
  }

  Future<void> _next() async {
    if (_index >= _pages.length - 1) {
      await _finish();
      return;
    }
    await _page.nextPage(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _index == _pages.length - 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Моя аптека')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _page,
                  itemCount: _pages.length,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (context, index) {
                    return _OnboardingPageView(page: _pages[index]);
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    Container(
                      width: i == _index ? 22 : 12,
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: i == _index
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              LargePrimaryButton(
                label: last ? 'Начать' : 'Далее',
                icon: last ? Icons.check : Icons.arrow_forward,
                onPressed: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _PageColor { home, pressure, medicine, settings }

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.colorKind,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final _PageColor colorKind;
  final String title;
  final String text;
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final color = switch (page.colorKind) {
      _PageColor.home => AppColors.sectionHome(brightness),
      _PageColor.pressure => AppColors.sectionPressure(brightness),
      _PageColor.medicine => AppColors.sectionMedicine(brightness),
      _PageColor.settings => AppColors.sectionSettings(brightness),
    };
    final soft = switch (page.colorKind) {
      _PageColor.home => AppColors.sectionHomeSoft(brightness),
      _PageColor.pressure => AppColors.sectionPressureSoft(brightness),
      _PageColor.medicine => AppColors.sectionMedicineSoft(brightness),
      _PageColor.settings => color.withValues(alpha: 0.16),
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AccentIcon(
          icon: page.icon,
          color: color,
          background: soft,
          size: 64,
          box: 120,
        ),
        const SizedBox(height: 28),
        Text(
          page.title,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          page.text,
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
