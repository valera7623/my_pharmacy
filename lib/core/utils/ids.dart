import 'dart:math';

final _random = Random();

/// Простой уникальный идентификатор без внешних пакетов.
String createId() {
  final now = DateTime.now().microsecondsSinceEpoch;
  final salt = _random.nextInt(1 << 32).toRadixString(16);
  return '$now-$salt';
}
