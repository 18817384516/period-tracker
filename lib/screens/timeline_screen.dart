import 'package:flutter/material.dart';
import 'package:period_tracker/models/models.dart';
import 'package:period_tracker/services/calculator.dart';
import 'package:period_tracker/services/storage.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  late StorageService _storage;
  int _selectedMonthOffset = 0;

  @override
  void initState() {
    super.initState();
    _storage = StorageService.instance;
  }

  @override
  Widget build(BuildContext context) {
    final marks = PeriodCalculator.getCalendarMarks(
      _storage.records,
      cycleLength: _storage.settings.cycleLength,
      periodLength: _storage.settings.periodLength,
    );
    final prediction = PeriodCalculator.predictNext(
      _storage.records, cycleLength: _storage.settings.cycleLength,
    );

    final today = DateTime.now();
    final baseMonth = DateTime(today.year, today.month + _selectedMonthOffset, 1);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFF4A3030),
        elevation: 0,
        title: const Text('周期模拟'),
      ),
      body: Column(
        children: [
          // 图例
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFFFFF0F5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _legend(Icon(Icons.circle, size: 12, color: markColor('period')), '经期'),
                _legend(Icon(Icons.circle, size: 12, color: markColor('predicted')), '预测'),
                _legend(Icon(Icons.circle, size: 12, color: markColor('fertile')), '排卵期'),
                _legend(Icon(Icons.circle, size: 12, color: markColor('safe')), '安全期'),
              ],
            ),
          ),
          // 月份导航
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(() => _selectedMonthOffset--),
                ),
                Text('${baseMonth.year}年${baseMonth.month}月', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A3030))),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => setState(() => _selectedMonthOffset++),
                ),
              ],
            ),
          ),
          // 迷你日历
          Expanded(
            child: _buildMiniCalendar(baseMonth, marks, prediction),
          ),
          // 底部概览
          if (prediction != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFF0E0E0))),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    _statItem('${prediction.daysUntilNext}', '距下次经期'),
                    Container(width: 1, height: 40, color: const Color(0xFFF0E0E0)),
                    _statItem('${_storage.records.length}', '记录次数'),
                    Container(width: 1, height: 40, color: const Color(0xFFF0E0E0)),
                    _statItem('${_storage.settings.cycleLength}', '平均周期'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _legend(Widget icon, String label) {
    return Row(
      children: [icon, const SizedBox(width: 4), Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF8A6A6A)))],
    );
  }

  Widget _statItem(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFE86B8C))),
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF8A6A6A))),
        ],
      ),
    );
  }

  Color markColor(String type) {
    switch (type) {
      case 'period': return const Color(0xFFE86B8C);
      case 'predicted': return const Color(0xFFF0B8C8);
      case 'fertile': return const Color(0xFFFFCC80);
      case 'safe': return const Color(0xFFE0E0E0);
      default: return Colors.transparent;
    }
  }

  Widget _buildMiniCalendar(DateTime month, Map<DateTime, String> marks, CyclePrediction? prediction) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final firstWeekday = firstDay.weekday % 7;
    final totalDays = lastDay.day;
    final today = DateTime.now();

    // Generate cycle timeline data
    final events = <int, String>{};
    for (int d = 1; d <= totalDays; d++) {
      final date = DateTime(month.year, month.month, d);
      final normal = DateTime(date.year, date.month, date.day);
      final type = marks[normal];
      if (type != null) {
        events[d] = type;
      } else {
        events[d] = 'safe';
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Weekday header
          Row(
            children: ['日', '一', '二', '三', '四', '五', '六']
              .map((d) => Expanded(child: Center(child: Text(d, style: const TextStyle(fontSize: 12, color: Colors.grey)))))
              .toList(),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: firstWeekday + totalDays,
              itemBuilder: (ctx, i) {
                final day = i - firstWeekday + 1;
                if (day < 1 || day > totalDays) return const SizedBox();
                final date = DateTime(month.year, month.month, day);
                final normal = DateTime(date.year, date.month, date.day);
                final type = events[day] ?? 'safe';
                final isToday = normal == DateTime(today.year, today.month, today.day);

                Color bg;
                switch (type) {
                  case 'period': bg = const Color(0xFFE86B8C); break;
                  case 'predicted': bg = const Color(0xFFF0B8C8); break;
                  case 'fertile': bg = const Color(0xFFFFCC80); break;
                  default: bg = const Color(0xFFF5F0F0);
                }

                return Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(isToday ? 16 : 6),
                    border: isToday ? Border.all(color: const Color(0xFFE86B8C), width: 2) : null,
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                        color: type == 'period' || type == 'predicted' ? Colors.white : const Color(0xFF4A3030),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
