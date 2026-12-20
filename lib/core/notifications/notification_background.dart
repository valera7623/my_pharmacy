import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/medicines/intake_ledger.dart';
import '../storage/hive_local_store.dart';
import 'notification_payload.dart';

/// Фоновый ответ на кнопку уведомления, если система не открыла экран.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  unawaited(applyMedicineNotification(response));
}

/// Отмечает приём прямо в Hive. Нужен отдельный запуск хранилища в изоляте.
Future<bool> applyMedicineNotification(NotificationResponse response) async {
  if (response.actionId != medicineTakenActionId) {
    return false;
  }
  final payload = MedicineNotificationPayload.tryParse(response.payload);
  if (payload == null) {
    return false;
  }
  WidgetsFlutterBinding.ensureInitialized();
  final store = await HiveLocalStore.open();
  final ledger = IntakeLedger(
    medicines: store.readMedicines(),
    intakes: store.readIntakes(),
  );
  final next = ledger.markTaken(
    medicineId: payload.medicineId,
    scheduledAt: payload.scheduledToday(),
  );
  if (next.intakes.length == ledger.intakes.length) {
    return false;
  }
  await store.writeMedicines(next.medicines);
  await store.writeIntakes(next.intakes);
  return true;
}
