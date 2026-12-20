import 'package:flutter_test/flutter_test.dart';
import 'package:my_pharmacy/features/pressure_diary/pressure_status.dart';

void main() {
  test('норма, повышенное и высокое давление', () {
    expect(classifyPressure(120, 80), PressureLevel.normal);
    expect(classifyPressure(145, 92), PressureLevel.elevated);
    expect(classifyPressure(165, 100), PressureLevel.high);
    expect(classifyPressure(85, 55), PressureLevel.low);
  });

  test('проверка допустимых значений', () {
    expect(isValidPressure(systolic: 120, diastolic: 80, pulse: 70), isTrue);
    expect(isValidPressure(systolic: 80, diastolic: 90, pulse: 70), isFalse);
  });
}
