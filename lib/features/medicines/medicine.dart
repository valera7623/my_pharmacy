import '../../core/constants/app_constants.dart';
import '../../core/utils/app_dates.dart';

/// Форма выпуска лекарства.
enum MedicineForm { tablet, capsule, drops, syrup, injection, ointment, other }

extension MedicineFormX on MedicineForm {
  String get label => switch (this) {
    MedicineForm.tablet => 'Таблетки',
    MedicineForm.capsule => 'Капсулы',
    MedicineForm.drops => 'Капли',
    MedicineForm.syrup => 'Сироп',
    MedicineForm.injection => 'Укол',
    MedicineForm.ointment => 'Мазь',
    MedicineForm.other => 'Другое',
  };

  String get unitLabel => switch (this) {
    MedicineForm.tablet => 'таблеток',
    MedicineForm.capsule => 'капсул',
    MedicineForm.drops => 'мл',
    MedicineForm.syrup => 'мл',
    MedicineForm.injection => 'ампул',
    MedicineForm.ointment => 'упаковок',
    MedicineForm.other => 'шт.',
  };

  /// Сколько обычно списывать за один приём. Мазь по умолчанию не списываем.
  int get defaultDoseAmount => switch (this) {
    MedicineForm.tablet => 1,
    MedicineForm.capsule => 1,
    MedicineForm.drops => 1,
    MedicineForm.syrup => 5,
    MedicineForm.injection => 1,
    MedicineForm.ointment => 0,
    MedicineForm.other => 1,
  };

  String get doseHint => switch (this) {
    MedicineForm.ointment =>
      'Для мази обычно ставят 0: остаток удобнее поправить вручную.',
    MedicineForm.syrup => 'Для сиропа часто списывают 5 мл.',
    MedicineForm.drops => 'Укажите, сколько миллилитров уходит за один приём.',
    _ => 'Сколько единиц списывать, когда отмечаете приём.',
  };
}

/// Время одного приёма в течение дня.
class MedicineTime {
  const MedicineTime({required this.hour, required this.minute});

  final int hour;
  final int minute;

  String get label => AppDates.timeOfDay(hour, minute);

  Map<String, dynamic> toMap() => {'hour': hour, 'minute': minute};

  factory MedicineTime.fromMap(Map<dynamic, dynamic> map) {
    return MedicineTime(hour: map['hour'] as int, minute: map['minute'] as int);
  }

  @override
  bool operator ==(Object other) {
    return other is MedicineTime &&
        other.hour == hour &&
        other.minute == minute;
  }

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// Карточка принимаемого препарата.
class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.form,
    required this.remaining,
    required this.times,
    required this.createdAt,
    this.everyDay = true,
    this.weekdays = const [1, 2, 3, 4, 5, 6, 7],
    this.lowStockThreshold = AppConstants.defaultLowStockThreshold,
    this.photoPath,
    this.notes = '',
    this.doseAmount = 1,
    this.remindersEnabled = true,
  });

  final String id;
  final String name;
  final String dosage;
  final MedicineForm form;
  final int remaining;
  final int lowStockThreshold;
  final List<MedicineTime> times;
  final bool everyDay;

  /// Дни недели: 1 = понедельник … 7 = воскресенье.
  final List<int> weekdays;
  final String? photoPath;
  final String notes;
  final DateTime createdAt;

  /// Сколько единиц остатка списывать за один отмеченный приём.
  final int doseAmount;
  final bool remindersEnabled;

  bool get isLowStock => remaining <= lowStockThreshold;

  bool isScheduledOn(DateTime day) {
    if (everyDay) {
      return true;
    }
    return weekdays.contains(day.weekday);
  }

  String get scheduleLabel {
    final timesLabel = times.map((time) => time.label).join(', ');
    if (everyDay) {
      return 'Каждый день, $timesLabel';
    }
    final days = (weekdays.toList()..sort())
        .map(AppDates.weekdayShort)
        .join(', ');
    return '$days, $timesLabel';
  }

  Medicine copyWith({
    String? name,
    String? dosage,
    MedicineForm? form,
    int? remaining,
    int? lowStockThreshold,
    List<MedicineTime>? times,
    bool? everyDay,
    List<int>? weekdays,
    String? photoPath,
    bool clearPhoto = false,
    String? notes,
    int? doseAmount,
    bool? remindersEnabled,
  }) {
    return Medicine(
      id: id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      form: form ?? this.form,
      remaining: remaining ?? this.remaining,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      times: times ?? this.times,
      everyDay: everyDay ?? this.everyDay,
      weekdays: weekdays ?? this.weekdays,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      notes: notes ?? this.notes,
      createdAt: createdAt,
      doseAmount: doseAmount ?? this.doseAmount,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'form': form.name,
      'remaining': remaining,
      'lowStockThreshold': lowStockThreshold,
      'times': times.map((time) => time.toMap()).toList(),
      'everyDay': everyDay,
      'weekdays': weekdays,
      'photoPath': photoPath,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'doseAmount': doseAmount,
      'remindersEnabled': remindersEnabled,
    };
  }

  factory Medicine.fromMap(Map<dynamic, dynamic> map) {
    return Medicine(
      id: map['id'] as String,
      name: map['name'] as String,
      dosage: map['dosage'] as String? ?? '',
      form: MedicineForm.values.firstWhere(
        (value) => value.name == map['form'],
        orElse: () => MedicineForm.tablet,
      ),
      remaining: map['remaining'] as int? ?? 0,
      lowStockThreshold:
          map['lowStockThreshold'] as int? ??
          AppConstants.defaultLowStockThreshold,
      times: [
        for (final item in (map['times'] as List? ?? const []))
          MedicineTime.fromMap(Map<dynamic, dynamic>.from(item as Map)),
      ],
      everyDay: map['everyDay'] as bool? ?? true,
      weekdays: [
        for (final day
            in (map['weekdays'] as List? ?? const [1, 2, 3, 4, 5, 6, 7]))
          day as int,
      ],
      photoPath: map['photoPath'] as String?,
      notes: map['notes'] as String? ?? '',
      createdAt: DateTime.parse(
        map['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      ),
      doseAmount: map['doseAmount'] as int? ?? 1,
      remindersEnabled: map['remindersEnabled'] as bool? ?? true,
    );
  }
}
