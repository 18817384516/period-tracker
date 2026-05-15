import 'package:flutter/material.dart';
import 'package:period_tracker/models/models.dart';
import 'package:period_tracker/services/calculator.dart';
import 'package:period_tracker/services/storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late StorageService _storage;

  @override
  void initState() {
    super.initState();
    _storage = StorageService.instance;
  }

  @override
  Widget build(BuildContext context) {
    final records = _storage.records;
    final sorted = List<PeriodRecord>.from(records)..sort((a, b) => b.startDate.compareTo(a.startDate));

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFF4A3030),
        elevation: 0,
        title: const Text('我的记录'),
      ),
      body: Column(
        children: [
          // 统计卡片
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFCE4EC), Color(0xFFFFF0F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _statItem(Icons.water_drop, '${records.length}', '记录次数'),
                Container(width: 1, height: 40, color: const Color(0xFFE0D0D0)),
                _statItem(Icons.calendar_today, '${_storage.settings.cycleLength}', '平均周期'),
                Container(width: 1, height: 40, color: const Color(0xFFE0D0D0)),
                _statItem(Icons.trending_up, '${PeriodCalculator.calculateCycleLength(records)}', '推算周期'),
              ],
            ),
          ),
          // 记录列表
          Expanded(
            child: sorted.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 60, color: Color(0xFFE0D0D0)),
                      SizedBox(height: 16),
                      Text('还没有记录', style: TextStyle(color: Color(0xFF8A6A6A), fontSize: 16)),
                      SizedBox(height: 8),
                      Text('在首页点击"记录经期"开始', style: TextStyle(color: Color(0xFFB0A0A0), fontSize: 13)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: sorted.length,
                  itemBuilder: (ctx, i) {
                    final r = sorted[i];
                    final end = r.endDate ?? r.startDate.add(Duration(days: _storage.settings.periodLength - 1));
                    return Dismissible(
                      key: ValueKey('${r.startDate.millisecondsSinceEpoch}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete, color: Colors.red),
                      ),
                      onDismissed: (_) async {
                        final idx = _storage.records.indexOf(r);
                        if (idx >= 0) {
                          await _storage.deleteRecord(idx);
                          setState(() {});
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF0E0E0)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFCE4EC),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.water_drop, color: Color(0xFFE86B8C), size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${r.startDate.year}年${r.startDate.month}月${r.startDate.day}日 - ${end.month}月${end.day}日', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF4A3030))),
                                  if (r.symptoms.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(r.symptoms.join('、'), style: const TextStyle(fontSize: 12, color: Color(0xFF8A6A6A))),
                                    ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFCE4EC),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(r.flowLevel, style: const TextStyle(fontSize: 12, color: Color(0xFFE86B8C))),
                            ),
                          ],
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

  Widget _statItem(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFE86B8C), size: 22),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF4A3030))),
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF8A6A6A))),
        ],
      ),
    );
  }
}
