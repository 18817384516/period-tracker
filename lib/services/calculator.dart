import 'package:period_tracker/models/models.dart';

class PeriodCalculator {
  /// 计算平均周期长度
  static int calculateCycleLength(List<PeriodRecord> records) {
    if (records.length < 2) return 28;
    final sorted = List<PeriodRecord>.from(records)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    int total = 0;
    for (int i = 1; i < sorted.length; i++) {
      total += sorted[i].startDate.difference(sorted[i - 1].startDate).inDays;
    }
    return (total / (sorted.length - 1)).round();
  }

  /// 获取最近一次记录
  static PeriodRecord? getLastRecord(List<PeriodRecord> records) {
    if (records.isEmpty) return null;
    return records.reduce((a, b) => a.startDate.isAfter(b.startDate) ? a : b);
  }

  /// 计算下次预测
  static CyclePrediction? predictNext(List<PeriodRecord> records, {int? cycleLength}) {
    final last = getLastRecord(records);
    if (last == null) return null;

    final cl = cycleLength ?? calculateCycleLength(records);
    final nextStart = last.startDate.add(Duration(days: cl));
    final ovulation = nextStart.subtract(const Duration(days: 14));
    final fertileStart = ovulation.subtract(const Duration(days: 5));
    final fertileEnd = ovulation.add(const Duration(days: 1));

    return CyclePrediction(
      nextPeriodStart: nextStart,
      ovulationDate: ovulation,
      fertileStart: fertileStart,
      fertileEnd: fertileEnd,
    );
  }

  /// 判断今天处于什么阶段
  static String getCurrentPhase(List<PeriodRecord> records, {int? cycleLength, int? periodLength}) {
    final pl = periodLength ?? 5;
    final prediction = predictNext(records, cycleLength: cycleLength);
    if (prediction == null) return '暂无数据';

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    // 检查是否在预测的经期内
    for (int i = 0; i < pl; i++) {
      final day = prediction.nextPeriodStart.add(Duration(days: i));
      final d = DateTime(day.year, day.month, day.day);
      if (d == todayDate) return '经期';
    }

    // 检查是否在当前经期内（如果有记录且未结束）
    final last = getLastRecord(records);
    if (last != null) {
      final lastStart = DateTime(last.startDate.year, last.startDate.month, last.startDate.day);
      final lastEnd = last.endDate ?? last.startDate.add(Duration(days: pl - 1));
      final lastEndDate = DateTime(lastEnd.year, lastEnd.month, lastEnd.day);
      if (todayDate.isAfter(lastStart.subtract(const Duration(days: 1))) && todayDate.isBefore(lastEndDate.add(const Duration(days: 1)))) {
        final day = todayDate.difference(lastStart).inDays + 1;
        return '经期第${day}天';
      }
    }

    // 排卵期
    final fStart = DateTime(prediction.fertileStart.year, prediction.fertileStart.month, prediction.fertileStart.day);
    final fEnd = DateTime(prediction.fertileEnd.year, prediction.fertileEnd.month, prediction.fertileEnd.day);
    if (todayDate.isAfter(fStart.subtract(const Duration(days: 1))) && todayDate.isBefore(fEnd.add(const Duration(days: 1)))) {
      return '排卵期';
    }

    // 安全期
    return '安全期';
  }

  /// 获取经期天数（从当前记录）
  static int getCurrentPeriodDay(List<PeriodRecord> records) {
    final last = getLastRecord(records);
    if (last == null) return 0;
    final today = DateTime.now();
    final diff = today.difference(last.startDate).inDays;
    return diff + 1;
  }

  /// 生成日历标记数据
  static Map<DateTime, String> getCalendarMarks(List<PeriodRecord> records, {int? cycleLength, int? periodLength}) {
    final marks = <DateTime, String>{};
    final pl = periodLength ?? 5;

    // 标记过去的经期
    for (final record in records) {
      final end = record.endDate ?? record.startDate.add(Duration(days: pl - 1));
      for (int i = 0; i <= end.difference(record.startDate).inDays; i++) {
        marks[_normalize(record.startDate.add(Duration(days: i)))] = 'period';
      }
    }

    // 预测未来的经期
    final prediction = predictNext(records, cycleLength: cycleLength);
    if (prediction != null) {
      for (int i = 0; i < pl; i++) {
        marks[_normalize(prediction.nextPeriodStart.add(Duration(days: i)))] = 'predicted';
      }

      // 标记排卵期
      final fStart = _normalize(prediction.fertileStart);
      final fEnd = _normalize(prediction.fertileEnd);
      for (int i = 0; i <= fEnd.difference(fStart).inDays; i++) {
        final day = fStart.add(Duration(days: i));
        if (!marks.containsKey(day)) {
          marks[day] = 'fertile';
        }
      }
    }

    return marks;
  }

  static DateTime _normalize(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day);
  }
}
