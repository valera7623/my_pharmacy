import 'package:flutter_test/flutter_test.dart';
import 'package:my_pharmacy/core/speech/russian_speech_parser.dart';

void main() {
  test('читает цифры из фразы про давление', () {
    expect(RussianSpeechParser.extractNumbers('120 на 80 пульс 72'), [
      120,
      80,
      72,
    ]);
  });

  test('читает числа словами', () {
    expect(
      RussianSpeechParser.extractNumbers(
        'сто двадцать на восемьдесят пульс семьдесят два',
      ),
      [120, 80, 72],
    );
  });

  test('берёт первое число для одного поля', () {
    expect(RussianSpeechParser.firstNumber('пульс семьдесят'), 70);
  });

  test('читает давление через косую черту', () {
    expect(RussianSpeechParser.extractNumbers('120/80'), [120, 80]);
  });

  test('не теряет слова, если рядом уже есть цифра', () {
    expect(RussianSpeechParser.extractNumbers('сто двадцать на 80'), [120, 80]);
  });

  test('понимает частые ошибки распознавания', () {
    expect(RussianSpeechParser.extractNumbers('сто двадцать на восемдесят'), [
      120,
      80,
    ]);
    expect(RussianSpeechParser.firstNumber('полтораста'), 150);
  });
}
