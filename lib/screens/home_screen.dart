import 'package:flutter/material.dart';
import 'package:period_tracker/models/models.dart';
import 'package:period_tracker/services/calculator.dart';
import 'package:period_tracker/services/storage.dart';
import 'package:period_tracker/screens/tracking_screen.dart';
import 'package:period_tracker/screens/timeline_screen.dart';
import 'package:period_tracker/screens/prediction_detail_screen.dart';
import 'package:period_tracker/screens/settings_screen.dart';
import 'package:period_tracker/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late StorageService _storage;
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedMonth = DateTime.now();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _storage = StorageService.instance;
  }

  List<PeriodRecord> get _records => _storage.records;
  AppSettings get _settings => _storage.settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _currentPage == 0 ? _buildMainPage() : _buildOtherPage(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildOtherPage() {
    switch (_currentPage) {
      case 1: return const TimelineScreen();
      case 2: return const SettingsScreen();
      case 3: return const ProfileScreen();
      default: return _buildMainPage();
    }
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF0E0E0))),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentPage,
        onTap: (i) => setState(() => _currentPage = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFE86B8C),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.timeline), label: '模拟'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), label: '提醒'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: '我的'),
        ],
      ),
    );
  }

  Widget _buildMainPage() {
    final phase = PeriodCalculator.getCurrentPhase(
      _records, cycleLength: _settings.cycleLength, periodLength: _settings.periodLength,
    );
    final prediction = PeriodCalculator.predictNext(
      _records, cycleLength: _settings.cycleLength,
    );
    final marks = PeriodCalculator.getCalendarMarks(
      _records, cycleLength: _settings.cycleLength, periodLength: _settings.periodLength,
    );

    return SafeArea(
      child: Column(
        children: [
          _buildHeader(phase),
          _buildCalendar(marks),
          _buildInfoCards(prediction),
        ],
      ),
    );
  }

  Widget _buildHeader(String phase) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFCE4EC), Color(0xFFFFF0F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('经期助手', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF4A3030))),
              InkWell(
                onTap: () => _showAddDialog(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE86B8C),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('+ 记录经期', style: TextStyle(color: Colors.white, fontSize: 14)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.favorite, color: Color(0xFFE86B8C), size: 18),
                const SizedBox(width: 8),
                Text('当前阶段：$phase', style: const TextStyle(fontSize: 15, color: Color(0xFF4A3030), fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(Map<DateTime, String> marks) {
    final year = _focusedMonth.year;
    final month = _focusedMonth.month;
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    final firstWeekday = firstDay.weekday % 7;
    final totalDays = lastDay.day;
    final today = DateTime.now();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() => _focusedMonth = DateTime(year, month - 1, 1)),
              ),
              Text('$year年$month月', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => setState(() => _focusedMonth = DateTime(year, month + 1, 1)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Weekday header
          Row(
            children: ['日', '一', '二', '三', '四', '五', '六']
              .map((d) => Expanded(child: Center(child: Text(d, style: const TextStyle(fontSize: 12, color: Colors.grey)))))
              .toList(),
          ),
          // Calendar grid
          ...List.generate((firstWeekday + totalDays + 6) ~/ 7, (row) {
            return Row(
              children: List.generate(7, (col) {
                final day = row * 7 + col - firstWeekday + 1;
                if (day < 1 || day > totalDays) return const Expanded(child: SizedBox(height: 44));
                final date = DateTime(year, month, day);
                final markType = marks[_normalize(date)];
                final isToday = _normalize(date) == _normalize(today);
                final isSelected = _normalize(date) == _normalize(_selectedDate);

                Color bg = Colors.transparent;
                Color fg = const Color(0xFF4A3030);
                if (markType == 'period') {
                  bg = const Color(0xFFE86B8C);
                  fg = Colors.white;
                } else if (markType == 'predicted') {
                  bg = const Color(0xFFF0B8C8);
                  fg = Colors.white;
                } else if (markType == 'fertile') {
                  bg = const Color(0xFFFFF3E0);
                  fg = const Color(0xFFE65100);
                }
                if (isToday && markType == null) {
                  bg = const Color(0xFFFCE4EC);
                }
                if (isSelected) {
                  bg = const Color(0xFFE86B8C);
                  fg = Colors.white;
                }

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDate = date),
                    child: Container(
                      height: 44,
                      margin: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(isToday ? 22 : 8),
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 14,
                            color: fg,
                            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInfoCards(CyclePrediction? prediction) {
    if (prediction == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            children: [
              Icon(Icons.info_outline, color: Color(0xFFE86B8C), size: 32),
              SizedBox(height: 8),
              Text('点击右上角"记录经期"开始记录', style: TextStyle(color: Color(0xFF8A6A6A), fontSize: 14)),
              Text('记录一次后即可查看预测', style: TextStyle(color: Color(0xFF8A6A6A), fontSize: 12)),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _infoCard('下次经期', '${prediction.daysUntilNext}天后', '${prediction.nextPeriodStart.month}/${prediction.nextPeriodStart.day}', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => PredictionDetailScreen(
                prediction: prediction,
                settings: _settings,
              )));
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _infoCard('排卵期', '${prediction.fertileStart.month}/${prediction.fertileStart.day}-${prediction.fertileEnd.month}/${prediction.fertileEnd.day}', '易受孕', null),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String title, String value, String subtitle, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Color(0xFF8A6A6A), fontSize: 12)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A3030))),
            Text(subtitle, style: const TextStyle(color: Color(0xFFB08A8A), fontSize: 11)),
          ],
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    DateTime picked = _selectedDate;
    final isAlreadyRecorded = _storage.hasRecordOn(picked);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 20),
                  const Text('记录经期开始日', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A3030))),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setModalState(() => picked = picked.subtract(const Duration(days: 1))),
                      ),
                      Text('${picked.year}年${picked.month}月${picked.day}日', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => setModalState(() => picked = picked.add(const Duration(days: 1))),
                      ),
                    ],
                  ),
                  if (isAlreadyRecorded)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('该日期已有记录', style: TextStyle(color: Color(0xFFE86B8C), fontSize: 13)),
                    ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final record = PeriodRecord(startDate: picked);
                        _storage.addRecord(record).then((_) {
                          Navigator.pop(ctx);
                          setState(() {});
                          Navigator.push(context, MaterialPageRoute(
                            builder: (_) => TrackingScreen(record: record),
                          ));
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE86B8C),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('确定', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  DateTime _normalize(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
}
