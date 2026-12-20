import 'dart:convert';

import 'package:share_plus/share_plus.dart';

import '../../core/utils/app_dates.dart';
import 'pressure_reading.dart';
import 'pressure_status.dart';

/// Простой CSV-отчёт для врача или родственника.
String buildPressureCsv(List<PressureReading> readings) {
  final buffer = StringBuffer('Дата;Время;Верхнее;Нижнее;Пульс;Оценка\n');
  final ordered = [...readings]
    ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
  for (final reading in ordered) {
    buffer.writeln(
      [
        AppDates.csvDate(reading.measuredAt),
        AppDates.csvTime(reading.measuredAt),
        reading.systolic,
        reading.diastolic,
        reading.pulse,
        reading.level.label,
      ].join(';'),
    );
  }
  return buffer.toString();
}

Future<void> sharePressureCsv(List<PressureReading> readings) async {
  final csv = buildPressureCsv(readings);
  final bytes = utf8.encode(csv);
  const name = 'dnevnik_davleniya.csv';
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'text/csv', name: name)],
      fileNameOverrides: [name],
      subject: 'Дневник давления',
      text: 'Дневник артериального давления из приложения «Моя аптека».',
    ),
  );
}
