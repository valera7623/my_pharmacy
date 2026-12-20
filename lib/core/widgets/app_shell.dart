import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/home_screen.dart';
import '../../features/medicines/medicines_screen.dart';
import '../../features/pressure_diary/pressure_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';

/// Нижняя панель с крупными вкладками, цветными иконками и подписями.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(shellIndexProvider);
    final brightness = Theme.of(context).brightness;
    const screens = [
      HomeScreen(),
      PressureScreen(),
      MedicinesScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          ref.read(shellIndexProvider.notifier).go(value);
        },
        destinations: [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
              color: AppColors.sectionHome(brightness),
            ),
            selectedIcon: Icon(
              Icons.home,
              color: AppColors.sectionHome(brightness),
            ),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.monitor_heart_outlined,
              color: AppColors.sectionPressure(brightness),
            ),
            selectedIcon: Icon(
              Icons.monitor_heart,
              color: AppColors.sectionPressure(brightness),
            ),
            label: 'Давление',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.medication_outlined,
              color: AppColors.sectionMedicine(brightness),
            ),
            selectedIcon: Icon(
              Icons.medication,
              color: AppColors.sectionMedicine(brightness),
            ),
            label: 'Лекарства',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.settings_outlined,
              color: AppColors.sectionSettings(brightness),
            ),
            selectedIcon: Icon(
              Icons.settings,
              color: AppColors.sectionSettings(brightness),
            ),
            label: 'Настройки',
          ),
        ],
      ),
    );
  }
}
