import 'package:material_ui/material_ui.dart';

/// Светлая дружелюбная палитра: молочный фон, свежий морской акцент,
/// точечный коралл и зелень. Контраст рассчитан на возраст 55–75 лет.
abstract final class AppColors {
  /// Кнопки и активные элементы: мягкий морской, не тёмно-зелёный.
  static const sea = Color(0xFF1B7A84);
  static const seaDeep = Color(0xFF0F6A74);
  static const seaSoft = Color(0xFFD4F0F2);

  /// Точечный тёплый акцент.
  static const coral = Color(0xFFB84E44);
  static const coralSoft = Color(0xFFF8E4DF);

  /// Разделы нижней панели и карточек.
  static const home = Color(0xFF2F6F96);
  static const homeSoft = Color(0xFFDCEAF3);
  static const pressure = Color(0xFFB84E44);
  static const pressureSoft = Color(0xFFF8E4DF);
  static const medicine = Color(0xFF247554);
  static const medicineSoft = Color(0xFFD9F0E5);
  static const settings = Color(0xFF4E627A);
  static const settingsSoft = Color(0xFFE4EAF1);

  static const milk = Color(0xFFFFFBF6);
  static const cream = Color(0xFFFFF8F1);
  static const creamDeep = Color(0xFFF3EBE1);
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF243033);
  static const muted = Color(0xFF4A585C);
  static const line = Color(0xFFE4DDD4);
  static const cardLine = Color(0xFFB7D9DC);

  static const night = Color(0xFF1A2326);
  static const nightRaised = Color(0xFF243034);
  static const nightCard = Color(0xFF222C2F);
  static const nightInk = Color(0xFFF6F1EA);
  static const nightMuted = Color(0xFFC9D0D1);
  static const seaNight = Color(0xFF7ED0D4);
  static const headingNight = Color(0xFF8FDEE2);
  static const coralNight = Color(0xFFF0A898);
  static const homeNight = Color(0xFF9EC4E0);
  static const medicineNight = Color(0xFF8ED4B0);
  static const settingsNight = Color(0xFFB7C5D6);

  /// Норма / повышенное / высокое — читаемые, но не мрачные.
  static const normal = Color(0xFF247554);
  static const elevated = Color(0xFF9A6410);
  static const high = Color(0xFFB03A32);
  static const low = Color(0xFF2F6F96);

  static const normalNight = Color(0xFF8ED4B0);
  static const elevatedNight = Color(0xFFE6C36A);
  static const highNight = Color(0xFFF0A0A0);
  static const lowNight = Color(0xFF9EC4E0);

  static Color heading(Brightness brightness) {
    return brightness == Brightness.dark ? headingNight : seaDeep;
  }

  static Color sectionHome(Brightness brightness) {
    return brightness == Brightness.dark ? homeNight : home;
  }

  static Color sectionPressure(Brightness brightness) {
    return brightness == Brightness.dark ? coralNight : pressure;
  }

  static Color sectionMedicine(Brightness brightness) {
    return brightness == Brightness.dark ? medicineNight : medicine;
  }

  static Color sectionSettings(Brightness brightness) {
    return brightness == Brightness.dark ? settingsNight : settings;
  }

  static Color sectionHomeSoft(Brightness brightness) {
    return brightness == Brightness.dark
        ? homeNight.withValues(alpha: 0.18)
        : homeSoft;
  }

  static Color sectionPressureSoft(Brightness brightness) {
    return brightness == Brightness.dark
        ? coralNight.withValues(alpha: 0.18)
        : pressureSoft;
  }

  static Color sectionMedicineSoft(Brightness brightness) {
    return brightness == Brightness.dark
        ? medicineNight.withValues(alpha: 0.18)
        : medicineSoft;
  }
}
