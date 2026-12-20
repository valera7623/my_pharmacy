import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/notifications/notification_background.dart';
import 'core/notifications/notification_payload.dart';
import 'core/providers/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_shell.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/settings/app_settings.dart';

/// Корень приложения: тема, русский язык, масштаб шрифта и напоминания.
class MyPharmacyApp extends ConsumerStatefulWidget {
  const MyPharmacyApp({super.key});

  @override
  ConsumerState<MyPharmacyApp> createState() => _MyPharmacyAppState();
}

class _MyPharmacyAppState extends ConsumerState<MyPharmacyApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _syncReminders();
      await _handleLaunchNotification();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(settingsProvider.notifier).reload();
      ref.read(pressureDiaryProvider.notifier).reload();
      ref.read(medicinesProvider.notifier).reload();
      unawaited(_syncReminders());
    }
  }

  Future<void> _syncReminders() async {
    final settings = ref.read(settingsProvider);
    final medicines = ref.read(medicinesProvider).medicines;
    await ref
        .read(notificationServiceProvider)
        .sync(settings: settings, medicines: medicines);
  }

  Future<void> _handleLaunchNotification() async {
    final response = await ref
        .read(notificationServiceProvider)
        .launchResponse();
    if (response != null) {
      await handleNotificationResponse(ref, response);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    ref.listen(settingsProvider, (_, _) {
      unawaited(_syncReminders());
    });
    ref.listen(medicinesProvider, (_, _) {
      unawaited(_syncReminders());
    });

    NotificationResponseBus.handler = (response) {
      unawaited(handleNotificationResponse(ref, response));
    };

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: AppTheme.themeModeOf(settings.theme),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        // Системное увеличение шрифта сохраняем и умножаем на выбор в настройках.
        final systemScale = media.textScaler.scale(1);
        final combined = (systemScale * settings.fontSize.scale).clamp(
          1.0,
          2.2,
        );
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(combined)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: settings.onboardingCompleted
          ? const AppShell()
          : const OnboardingScreen(),
    );
  }
}

/// Мост между колбэком плагина и текущим ProviderScope.
abstract final class NotificationResponseBus {
  static void Function(NotificationResponse response)? handler;
}

Future<void> handleNotificationResponse(
  WidgetRef ref,
  NotificationResponse response,
) async {
  final payload = MedicineNotificationPayload.tryParse(response.payload);
  if (payload == null) {
    return;
  }
  ref.read(shellIndexProvider.notifier).go(2);
  if (response.actionId != medicineTakenActionId) {
    return;
  }
  final marked = await ref
      .read(medicinesProvider.notifier)
      .markTaken(
        medicineId: payload.medicineId,
        scheduledAt: payload.scheduledToday(),
      );
  if (!marked) {
    // Если основное хранилище ещё не успело, пробуем отметить напрямую.
    await applyMedicineNotification(response);
    ref.read(medicinesProvider.notifier).reload();
  }
}
