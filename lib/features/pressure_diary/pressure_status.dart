import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Ориентир для дневника. Это не диагноз и не замена врачу.
enum PressureLevel { low, normal, elevated, high }

extension PressureLevelX on PressureLevel {
  String get label => switch (this) {
    PressureLevel.low => 'Пониженное',
    PressureLevel.normal => 'Норма',
    PressureLevel.elevated => 'Повышенное',
    PressureLevel.high => 'Высокое',
  };

  Color color({required bool dark}) {
    return switch (this) {
      PressureLevel.low => dark ? AppColors.lowNight : AppColors.low,
      PressureLevel.normal => dark ? AppColors.normalNight : AppColors.normal,
      PressureLevel.elevated =>
        dark ? AppColors.elevatedNight : AppColors.elevated,
      PressureLevel.high => dark ? AppColors.highNight : AppColors.high,
    };
  }
}

/// Оценка по систолическому и диастолическому значению.
/// Берём более тревожную из двух границ.
PressureLevel classifyPressure(int systolic, int diastolic) {
  if (systolic < 90 || diastolic < 60) {
    return PressureLevel.low;
  }
  if (systolic >= 160 || diastolic >= 100) {
    return PressureLevel.high;
  }
  if (systolic >= 140 || diastolic >= 90) {
    return PressureLevel.elevated;
  }
  return PressureLevel.normal;
}

bool isValidPressure({
  required int systolic,
  required int diastolic,
  required int pulse,
}) {
  return systolic >= 60 &&
      systolic <= 260 &&
      diastolic >= 30 &&
      diastolic <= 180 &&
      pulse >= 30 &&
      pulse <= 220 &&
      systolic > diastolic;
}
