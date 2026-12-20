import 'package:intl/intl.dart';

/// Русские подписи дат для дневника и расписания.
abstract final class AppDates {
  static final _dayMonth = DateFormat('d MMMM', 'ru');
  static final _dayMonthYear = DateFormat('d MMMM y', 'ru');
  static final _time = DateFormat('HH:mm', 'ru');
  static final _csvDate = DateFormat('dd.MM.yyyy');
  static final _csvTime = DateFormat('HH:mm');

  static String dayMonth(DateTime value) => _dayMonth.format(value);

  static String dayMonthYear(DateTime value) => _dayMonthYear.format(value);

  static String time(DateTime value) => _time.format(value);

  static String timeOfDay(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String csvDate(DateTime value) => _csvDate.format(value);

  static String csvTime(DateTime value) => _csvTime.format(value);

  static String weekdayShort(int weekday) {
    const labels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return labels[weekday - 1];
  }

  static String weekdayLong(int weekday) {
    const labels = [
      'понедельник',
      'вторник',
      'среда',
      'четверг',
      'пятница',
      'суббота',
      'воскресенье',
    ];
    return labels[weekday - 1];
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
