import 'package:material_ui/material_ui.dart';

import '../../features/settings/app_settings.dart';
import '../constants/app_constants.dart';
import 'app_colors.dart';

/// Material 3, адаптированный под людей 55–75 лет:
/// крупный текст, большие зоны нажатия, светлая свежая палитра.
abstract final class AppTheme {
  static ThemeMode themeModeOf(AppThemePreference pref) {
    return switch (pref) {
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
      AppThemePreference.system => ThemeMode.system,
    };
  }

  static ThemeData light() => _build(_lightScheme(), Brightness.light);

  static ThemeData dark() => _build(_darkScheme(), Brightness.dark);

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      brightness: brightness,
    );
    final text = _text(base.textTheme, scheme, brightness);
    final radius = BorderRadius.circular(18);
    final heading = AppColors.heading(brightness);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: text,
      iconTheme: IconThemeData(color: scheme.primary, size: 28),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: heading,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 72,
        titleTextStyle: text.titleLarge?.copyWith(
          color: heading,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: heading, size: 28),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 88,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: selected ? heading : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(size: 30, color: scheme.primary),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(AppConstants.minTapSize),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size.fromHeight(AppConstants.minTapSize),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          side: BorderSide(color: scheme.primary, width: 2),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: heading,
          minimumSize: const Size(AppConstants.minTapSize, 56),
          textStyle: text.titleMedium,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(
            AppConstants.minTapSize,
            AppConstants.minTapSize,
          ),
          iconSize: 32,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        selectedColor: scheme.primaryContainer,
        labelStyle: text.titleMedium?.copyWith(color: scheme.onSurface),
        side: BorderSide(color: scheme.outline, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        showCheckmark: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: text.titleMedium?.copyWith(color: scheme.onSurface),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outline, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outline, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 2.5),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: brightness == Brightness.dark
                ? scheme.outlineVariant
                : AppColors.cardLine,
            width: 1.5,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyLarge?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1.5,
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: 16,
        iconColor: scheme.primary,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Icon(Icons.check, size: 18);
          }
          return const Icon(Icons.close, size: 18);
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
      ),
    );
  }

  /// Базовый текст не меньше 20 sp. Заголовки — отдельный морской цвет.
  static TextTheme _text(
    TextTheme base,
    ColorScheme scheme,
    Brightness brightness,
  ) {
    final heading = AppColors.heading(brightness);

    TextStyle sized(
      TextStyle? style,
      double size,
      FontWeight weight, {
      Color? color,
    }) {
      return (style ?? const TextStyle()).copyWith(
        color: color ?? scheme.onSurface,
        fontSize: size,
        fontWeight: weight,
        height: 1.35,
      );
    }

    return base.copyWith(
      displaySmall: sized(
        base.displaySmall,
        32,
        FontWeight.w800,
        color: heading,
      ),
      headlineMedium: sized(
        base.headlineMedium,
        28,
        FontWeight.w800,
        color: heading,
      ),
      headlineSmall: sized(
        base.headlineSmall,
        26,
        FontWeight.w800,
        color: heading,
      ),
      titleLarge: sized(base.titleLarge, 26, FontWeight.w800, color: heading),
      titleMedium: sized(base.titleMedium, 22, FontWeight.w700),
      titleSmall: sized(base.titleSmall, 20, FontWeight.w600),
      bodyLarge: sized(base.bodyLarge, 20, FontWeight.w500),
      bodyMedium: sized(base.bodyMedium, 18, FontWeight.w500),
      bodySmall: sized(base.bodySmall, 16, FontWeight.w500),
      labelLarge: sized(base.labelLarge, 18, FontWeight.w700),
      labelMedium: sized(base.labelMedium, 16, FontWeight.w600),
    );
  }

  static ColorScheme _lightScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.sea,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.sea,
      onPrimary: Colors.white,
      primaryContainer: AppColors.seaSoft,
      onPrimaryContainer: AppColors.ink,
      secondary: AppColors.coral,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.coralSoft,
      onSecondaryContainer: AppColors.ink,
      tertiary: AppColors.medicine,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.medicineSoft,
      onTertiaryContainer: AppColors.ink,
      surface: AppColors.milk,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      surfaceContainerLowest: AppColors.card,
      surfaceContainerLow: AppColors.cream,
      surfaceContainer: AppColors.creamDeep,
      surfaceContainerHigh: const Color(0xFFE9E0D4),
      outline: const Color(0xFF7E8A8C),
      outlineVariant: AppColors.line,
      inverseSurface: AppColors.ink,
      onInverseSurface: AppColors.card,
      error: AppColors.high,
    );
  }

  static ColorScheme _darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.sea,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.seaNight,
      onPrimary: const Color(0xFF123033),
      primaryContainer: const Color(0xFF1F4549),
      onPrimaryContainer: AppColors.nightInk,
      secondary: AppColors.coralNight,
      onSecondary: const Color(0xFF3A1C18),
      secondaryContainer: const Color(0xFF4A2C28),
      onSecondaryContainer: AppColors.nightInk,
      tertiary: AppColors.medicineNight,
      onTertiary: const Color(0xFF123024),
      tertiaryContainer: const Color(0xFF1E3F32),
      onTertiaryContainer: AppColors.nightInk,
      surface: AppColors.night,
      onSurface: AppColors.nightInk,
      onSurfaceVariant: AppColors.nightMuted,
      surfaceContainerLowest: AppColors.nightCard,
      surfaceContainerLow: AppColors.nightRaised,
      surfaceContainer: const Color(0xFF2C383C),
      surfaceContainerHigh: const Color(0xFF354347),
      outline: const Color(0xFFA3B0B2),
      outlineVariant: const Color(0xFF3C4A4D),
      inverseSurface: AppColors.milk,
      onInverseSurface: AppColors.ink,
      error: AppColors.highNight,
    );
  }
}
