import 'dart:convert';

/// Данные уведомления о лекарстве: какой слот отметить кнопкой «Принял».
class MedicineNotificationPayload {
  const MedicineNotificationPayload({
    required this.medicineId,
    required this.hour,
    required this.minute,
  });

  final String medicineId;
  final int hour;
  final int minute;

  String encode() {
    return jsonEncode({
      'kind': 'medicine',
      'medicineId': medicineId,
      'hour': hour,
      'minute': minute,
    });
  }

  DateTime scheduledToday([DateTime? now]) {
    final moment = now ?? DateTime.now();
    return DateTime(moment.year, moment.month, moment.day, hour, minute);
  }

  static MedicineNotificationPayload? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      if (decoded['kind'] != 'medicine') {
        return null;
      }
      final id = decoded['medicineId'];
      final hour = decoded['hour'];
      final minute = decoded['minute'];
      if (id is! String || hour is! int || minute is! int) {
        return null;
      }
      return MedicineNotificationPayload(
        medicineId: id,
        hour: hour,
        minute: minute,
      );
    } on Object {
      return null;
    }
  }
}

const medicineTakenActionId = 'taken';
