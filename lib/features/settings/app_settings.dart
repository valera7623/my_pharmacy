/// Тема оформления. Системная следует настройке телефона.
enum AppThemePreference { system, light, dark }

/// Размер шрифта внутри приложения. Системное увеличение сохраняется отдельно.
enum AppFontSize { normal, large, extraLarge }

extension AppFontSizeX on AppFontSize {
  String get label => switch (this) {
    AppFontSize.normal => 'Обычный',
    AppFontSize.large => 'Крупный',
    AppFontSize.extraLarge => 'Очень крупный',
  };

  double get scale => switch (this) {
    AppFontSize.normal => 1.0,
    AppFontSize.large => 1.15,
    AppFontSize.extraLarge => 1.3,
  };
}

extension AppThemePreferenceX on AppThemePreference {
  String get label => switch (this) {
    AppThemePreference.system => 'Как в телефоне',
    AppThemePreference.light => 'Светлая',
    AppThemePreference.dark => 'Тёмная',
  };
}

/// Настройки, которые человек меняет сам.
class AppSettings {
  const AppSettings({
    this.userName = '',
    this.fontSize = AppFontSize.large,
    this.theme = AppThemePreference.system,
    this.pressureReminderEnabled = false,
    this.pressureReminderHour = 8,
    this.pressureReminderMinute = 0,
    this.onboardingCompleted = false,
    this.explainedNotifications = false,
    this.explainedMicrophone = false,
    this.explainedCamera = false,
  });

  final String userName;
  final AppFontSize fontSize;
  final AppThemePreference theme;
  final bool pressureReminderEnabled;
  final int pressureReminderHour;
  final int pressureReminderMinute;
  final bool onboardingCompleted;
  final bool explainedNotifications;
  final bool explainedMicrophone;
  final bool explainedCamera;

  AppSettings copyWith({
    String? userName,
    AppFontSize? fontSize,
    AppThemePreference? theme,
    bool? pressureReminderEnabled,
    int? pressureReminderHour,
    int? pressureReminderMinute,
    bool? onboardingCompleted,
    bool? explainedNotifications,
    bool? explainedMicrophone,
    bool? explainedCamera,
  }) {
    return AppSettings(
      userName: userName ?? this.userName,
      fontSize: fontSize ?? this.fontSize,
      theme: theme ?? this.theme,
      pressureReminderEnabled:
          pressureReminderEnabled ?? this.pressureReminderEnabled,
      pressureReminderHour: pressureReminderHour ?? this.pressureReminderHour,
      pressureReminderMinute:
          pressureReminderMinute ?? this.pressureReminderMinute,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      explainedNotifications:
          explainedNotifications ?? this.explainedNotifications,
      explainedMicrophone: explainedMicrophone ?? this.explainedMicrophone,
      explainedCamera: explainedCamera ?? this.explainedCamera,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userName': userName,
      'fontSize': fontSize.name,
      'theme': theme.name,
      'pressureReminderEnabled': pressureReminderEnabled,
      'pressureReminderHour': pressureReminderHour,
      'pressureReminderMinute': pressureReminderMinute,
      'onboardingCompleted': onboardingCompleted,
      'explainedNotifications': explainedNotifications,
      'explainedMicrophone': explainedMicrophone,
      'explainedCamera': explainedCamera,
    };
  }

  factory AppSettings.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) {
      return const AppSettings();
    }
    // Старые установки 1.0 уже пользовались приложением: онбординг им не нужен.
    final upgraded = !map.containsKey('onboardingCompleted');
    return AppSettings(
      userName: map['userName'] as String? ?? '',
      fontSize: AppFontSize.values.firstWhere(
        (value) => value.name == map['fontSize'],
        orElse: () => AppFontSize.large,
      ),
      theme: AppThemePreference.values.firstWhere(
        (value) => value.name == map['theme'],
        orElse: () => AppThemePreference.system,
      ),
      pressureReminderEnabled: map['pressureReminderEnabled'] as bool? ?? false,
      pressureReminderHour: map['pressureReminderHour'] as int? ?? 8,
      pressureReminderMinute: map['pressureReminderMinute'] as int? ?? 0,
      onboardingCompleted: upgraded
          ? true
          : map['onboardingCompleted'] as bool? ?? false,
      explainedNotifications: map['explainedNotifications'] as bool? ?? false,
      explainedMicrophone: map['explainedMicrophone'] as bool? ?? false,
      explainedCamera: map['explainedCamera'] as bool? ?? false,
    );
  }
}
