import 'pressure_status.dart';

/// Одно измерение артериального давления.
class PressureReading {
  const PressureReading({
    required this.id,
    required this.systolic,
    required this.diastolic,
    required this.pulse,
    required this.measuredAt,
    this.note = '',
  });

  final String id;
  final int systolic;
  final int diastolic;
  final int pulse;
  final DateTime measuredAt;
  final String note;

  PressureLevel get level => classifyPressure(systolic, diastolic);

  String get summary => '$systolic/$diastolic, пульс $pulse';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'systolic': systolic,
      'diastolic': diastolic,
      'pulse': pulse,
      'measuredAt': measuredAt.toIso8601String(),
      'note': note,
    };
  }

  factory PressureReading.fromMap(Map<dynamic, dynamic> map) {
    return PressureReading(
      id: map['id'] as String,
      systolic: map['systolic'] as int,
      diastolic: map['diastolic'] as int,
      pulse: map['pulse'] as int,
      measuredAt: DateTime.parse(map['measuredAt'] as String),
      note: map['note'] as String? ?? '',
    );
  }
}
