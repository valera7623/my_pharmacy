import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_pharmacy/app.dart';
import 'package:my_pharmacy/core/notifications/notification_service.dart';
import 'package:my_pharmacy/core/providers/app_providers.dart';
import 'package:my_pharmacy/core/storage/memory_local_store.dart';
import 'package:my_pharmacy/features/settings/app_settings.dart';

MemoryLocalStore _readyStore() {
  return MemoryLocalStore(
    settings: const AppSettings(onboardingCompleted: true),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('ru');
  });

  testWidgets('главная показывает два крупных раздела', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(_readyStore()),
          notificationServiceProvider.overrideWithValue(
            NotificationService(enabled: false),
          ),
        ],
        child: const MyPharmacyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Моя аптека'), findsOneWidget);
    expect(find.text('Давление'), findsWidgets);
    expect(find.text('Лекарства'), findsWidgets);
    expect(find.text('Записать давление'), findsOneWidget);
  });

  testWidgets('можно открыть форму измерения давления', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(_readyStore()),
          notificationServiceProvider.overrideWithValue(
            NotificationService(enabled: false),
          ),
        ],
        child: const MyPharmacyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Записать давление'));
    await tester.pumpAndSettle();

    expect(find.text('Новое измерение'), findsOneWidget);
    expect(find.text('Верхнее (систолическое)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Сохранить измерение'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Сохранить измерение'), findsOneWidget);
  });

  testWidgets('можно открыть форму добавления лекарства', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(_readyStore()),
          notificationServiceProvider.overrideWithValue(
            NotificationService(enabled: false),
          ),
        ],
        child: const MyPharmacyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Добавить лекарство'));
    await tester.pumpAndSettle();

    expect(find.text('Новое лекарство'), findsOneWidget);
    expect(find.text('Название'), findsOneWidget);
    expect(find.text('Сказать название'), findsOneWidget);
  });

  testWidgets('сохраняет измерение давления в дневник', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(_readyStore()),
          notificationServiceProvider.overrideWithValue(
            NotificationService(enabled: false),
          ),
        ],
        child: const MyPharmacyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Записать давление'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Сохранить измерение'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Сохранить измерение'));
    await tester.pumpAndSettle();

    expect(find.textContaining('120/80'), findsWidgets);
  });

  testWidgets('первый запуск показывает онбординг и кнопку Начать', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = MemoryLocalStore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(store),
          notificationServiceProvider.overrideWithValue(
            NotificationService(enabled: false),
          ),
        ],
        child: const MyPharmacyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Данные остаются на телефоне'), findsNothing);
    expect(find.text('Далее'), findsOneWidget);

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Данные остаются на телефоне'), findsOneWidget);

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Начать'), findsOneWidget);

    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();

    expect(store.readSettings().onboardingCompleted, isTrue);
    expect(find.text('Записать давление'), findsOneWidget);
  });

  testWidgets('из настроек открывается экран о приложении и данных', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 2800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(_readyStore()),
          notificationServiceProvider.overrideWithValue(
            NotificationService(enabled: false),
          ),
        ],
        child: const MyPharmacyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Настройки').last);
    await tester.pumpAndSettle();
    expect(find.text('Экспортировать данные'), findsOneWidget);
    expect(find.text('О приложении и данных'), findsOneWidget);
    await tester.tap(find.text('О приложении и данных'));
    await tester.pumpAndSettle();

    expect(find.text('Версия 1.1.0'), findsOneWidget);
    expect(find.textContaining('только на этом телефоне'), findsWidgets);
  });
}
