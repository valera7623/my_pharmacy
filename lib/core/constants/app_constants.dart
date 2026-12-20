/// Общие константы приложения «Моя аптека».
abstract final class AppConstants {
  static const appName = 'Моя аптека';
  static const appVersion = '1.1.0';

  /// Минимальная высота кнопок и крупных элементов управления.
  static const minTapSize = 64.0;

  /// Порог остатка по умолчанию: предупреждаем, когда таблеток мало.
  static const defaultLowStockThreshold = 7;

  /// Сколько дней истории давления показываем на графике.
  static const chartDays = 14;

  static const pressureDisclaimer =
      'Цвет показывает ориентир для дневника и не заменяет совет врача. '
      'При плохом самочувствии обратитесь за медицинской помощью.';
}
