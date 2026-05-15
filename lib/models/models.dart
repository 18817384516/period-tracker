class PeriodRecord {
  final DateTime startDate;
  DateTime? endDate;
  String flowLevel; // '轻', '中', '重'
  List<String> symptoms;
  String notes;

  PeriodRecord({
    required this.startDate,
    this.endDate,
    this.flowLevel = '中',
    this.symptoms = const [],
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
    'startDate': startDate.toIso8601String(),
    'endDate': endDate?.toIso8601String(),
    'flowLevel': flowLevel,
    'symptoms': symptoms,
    'notes': notes,
  };

  factory PeriodRecord.fromJson(Map<String, dynamic> json) => PeriodRecord(
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
    flowLevel: json['flowLevel'] as String? ?? '中',
    symptoms: List<String>.from(json['symptoms'] ?? []),
    notes: json['notes'] as String? ?? '',
  );
}

class AppSettings {
  int cycleLength; // 平均周期长度（天）
  int periodLength; // 经期长度（天）
  int remindHour;
  int remindMinute;
  bool remindEnabled;
  bool remindBeforeDays;

  AppSettings({
    this.cycleLength = 28,
    this.periodLength = 5,
    this.remindHour = 8,
    this.remindMinute = 0,
    this.remindEnabled = false,
    this.remindBeforeDays = true,
  });

  Map<String, dynamic> toJson() => {
    'cycleLength': cycleLength,
    'periodLength': periodLength,
    'remindHour': remindHour,
    'remindMinute': remindMinute,
    'remindEnabled': remindEnabled,
    'remindBeforeDays': remindBeforeDays,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    cycleLength: json['cycleLength'] as int? ?? 28,
    periodLength: json['periodLength'] as int? ?? 5,
    remindHour: json['remindHour'] as int? ?? 8,
    remindMinute: json['remindMinute'] as int? ?? 0,
    remindEnabled: json['remindEnabled'] as bool? ?? false,
    remindBeforeDays: json['remindBeforeDays'] as bool? ?? true,
  );
}

class CyclePrediction {
  final DateTime nextPeriodStart;
  final DateTime ovulationDate;
  final DateTime fertileStart;
  final DateTime fertileEnd;
  final int daysUntilNext;

  CyclePrediction({
    required this.nextPeriodStart,
    required this.ovulationDate,
    required this.fertileStart,
    required this.fertileEnd,
  }) : daysUntilNext = DateTime.now().isAfter(nextPeriodStart)
        ? 0
        : nextPeriodStart.difference(DateTime.now()).inHours ~/ 24;
}
