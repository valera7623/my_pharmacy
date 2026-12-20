import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/notifications/notification_background.dart';
import 'core/notifications/notification_service.dart';
import 'core/providers/app_providers.dart';
import 'core/storage/hive_local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru');
  final store = await HiveLocalStore.open();
  final notifications = NotificationService();
  await notifications.prepare(
    onResponse: (response) => NotificationResponseBus.handler?.call(response),
    onBackgroundResponse: notificationTapBackground,
  );
  runApp(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: const MyPharmacyApp(),
    ),
  );
}
