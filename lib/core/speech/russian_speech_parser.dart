/// Разбор русской речи: цифры, слова и смешанные фразы вроде «сто двадцать на 80».
abstract final class RussianSpeechParser {
  static final _token = RegExp(r'\d+|[а-я]+');

  static const _stopWords = {
    'на',
    'и',
    'пульс',
    'давление',
    'верхнее',
    'нижнее',
    'систолическое',
    'диастолическое',
    'мм',
    'мг',
    'ртутного',
    'столба',
    'удар',
    'ударов',
    'удара',
    'через',
    'дробь',
  };

  static const _values = {
    'ноль': 0,
    'один': 1,
    'одна': 1,
    'раз': 1,
    'два': 2,
    'две': 2,
    'три': 3,
    'четыре': 4,
    'пять': 5,
    'шесть': 6,
    'семь': 7,
    'восемь': 8,
    'девять': 9,
    'десять': 10,
    'одиннадцать': 11,
    'двенадцать': 12,
    'тринадцать': 13,
    'четырнадцать': 14,
    'пятнадцать': 15,
    'шестнадцать': 16,
    'семнадцать': 17,
    'восемнадцать': 18,
    'девятнадцать': 19,
    'двадцать': 20,
    'тридцать': 30,
    'сорок': 40,
    'пятьдесят': 50,
    'шестьдесят': 60,
    'семьдесят': 70,
    'восемьдесят': 80,
    'девяносто': 90,
    'сто': 100,
    'полтораста': 150,
    'двести': 200,
  };

  /// Частые ошибки распознавания без мягкого знака и слитно.
  static const _aliases = {
    'восемдесят': 'восемьдесят',
    'семдесят': 'семьдесят',
    'шестдесят': 'шестьдесят',
    'пятдесят': 'пятьдесят',
    'одинадцать': 'одиннадцать',
    'двенацать': 'двенадцать',
    'тринацать': 'тринадцать',
    'четырнацать': 'четырнадцать',
    'пятнацать': 'пятнадцать',
    'шеснацать': 'шестнадцать',
    'семнацать': 'семнадцать',
    'восемнацать': 'восемнадцать',
    'девятнацать': 'девятнадцать',
    'девяноста': 'девяносто',
    'стодвадцать': 'сто двадцать',
    'стотридцать': 'сто тридцать',
    'стосорок': 'сто сорок',
    'стопятьдесят': 'сто пятьдесят',
    'стошестьдесят': 'сто шестьдесят',
    'стосемьдесят': 'сто семьдесят',
    'стовосемьдесят': 'сто восемьдесят',
  };

  /// Все числа из фразы: цифры и слова читаются вместе, слева направо.
  static List<int> extractNumbers(String raw) {
    final tokens = <String>[];
    for (final match in _token.allMatches(_normalize(raw))) {
      final rawToken = match.group(0)!;
      final expanded = _aliases[rawToken] ?? rawToken;
      tokens.addAll(expanded.split(' '));
    }

    final result = <int>[];
    var current = 0;
    var hasCurrent = false;

    void flush() {
      if (hasCurrent) {
        result.add(current);
      }
      current = 0;
      hasCurrent = false;
    }

    for (final token in tokens) {
      final digits = int.tryParse(token);
      if (digits != null) {
        flush();
        result.add(digits);
        continue;
      }
      if (_stopWords.contains(token)) {
        flush();
        continue;
      }
      final value = _values[token];
      if (value == null) {
        flush();
        continue;
      }
      if (!hasCurrent) {
        current = value;
        hasCurrent = true;
        continue;
      }
      // «сто двадцать», «семьдесят два» продолжают одно число.
      final canAppend =
          (current >= 100 && current % 100 == 0 && value < 100) ||
          (current >= 20 && current % 10 == 0 && current < 100 && value < 10);
      if (canAppend) {
        current += value;
      } else {
        flush();
        current = value;
        hasCurrent = true;
      }
    }
    flush();
    return result;
  }

  static int? firstNumber(String raw) {
    final numbers = extractNumbers(raw);
    return numbers.isEmpty ? null : numbers.first;
  }

  static String _normalize(String raw) {
    return raw
        .toLowerCase()
        .replaceAll('ё', 'е')
        .replaceAll('/', ' ')
        .replaceAll('\\', ' ')
        .replaceAll('-', ' ')
        .trim();
  }
}
