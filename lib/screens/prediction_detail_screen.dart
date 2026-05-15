import 'package:flutter/material.dart';
import 'package:period_tracker/models/models.dart';
import 'package:period_tracker/services/storage.dart';

class PredictionDetailScreen extends StatefulWidget {
  final CyclePrediction prediction;
  final AppSettings settings;
  const PredictionDetailScreen({super.key, required this.prediction, required this.settings});

  @override
  State<PredictionDetailScreen> createState() => _PredictionDetailScreenState();
}

class _PredictionDetailScreenState extends State<PredictionDetailScreen> {
  late StorageService _storage;

  @override
  void initState() {
    super.initState();
    _storage = StorageService.instance;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.prediction;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFF4A3030),
        elevation: 0,
        title: const Text('下次经期详情'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 主卡片
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFCE4EC), Color(0xFFFFF0F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.water_drop, color: Color(0xFFE86B8C), size: 40),
                const SizedBox(height: 12),
                Text('距下次经期还有', style: const TextStyle(color: Color(0xFF8A6A6A), fontSize: 14)),
                const SizedBox(height: 8),
                Text('${p.daysUntilNext}', style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Color(0xFFE86B8C))),
                Text('天', style: const TextStyle(color: Color(0xFF8A6A6A), fontSize: 14)),
                const SizedBox(height: 12),
                Text('预计 ${p.nextPeriodStart.month}月${p.nextPeriodStart.day}日 开始', style: const TextStyle(fontSize: 16, color: Color(0xFF4A3030))),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 周期详情
          _section('周期信息', [
            _detailRow('周期长度', '${widget.settings.cycleLength}天'),
            _detailRow('经期长度', '${widget.settings.periodLength}天'),
            _detailRow('下次经期', '${p.nextPeriodStart.month}/${p.nextPeriodStart.day}'),
          ]),
          const SizedBox(height: 16),

          // 排卵信息
          _section('排卵信息', [
            _detailRow('排卵日', '${p.ovulationDate.month}/${p.ovulationDate.day}'),
            _detailRow('易孕期', '${p.fertileStart.month}/${p.fertileStart.day} - ${p.fertileEnd.month}/${p.fertileEnd.day}'),
          ]),
          const SizedBox(height: 16),

          // 过往记录
          _section('过往记录', _buildHistoryTiles()),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A3030))),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF8A6A6A))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF4A3030))),
        ],
      ),
    );
  }

  List<Widget> _buildHistoryTiles() {
    final records = _storage.records;
    if (records.isEmpty) {
      return [const Padding(padding: EdgeInsets.all(12), child: Text('暂无记录', style: TextStyle(color: Color(0xFF8A6A6A))))];
    }
    final sorted = List<PeriodRecord>.from(records)..sort((a, b) => b.startDate.compareTo(a.startDate));
    return sorted.take(5).map((r) {
      final end = r.endDate ?? r.startDate.add(Duration(days: widget.settings.periodLength - 1));
      return ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.water_drop, color: Color(0xFFE86B8C), size: 18),
        title: Text('${r.startDate.month}/${r.startDate.day} - ${end.month}/${end.day}', style: const TextStyle(fontSize: 14, color: Color(0xFF4A3030))),
        trailing: Text('${r.flowLevel}', style: const TextStyle(color: Color(0xFF8A6A6A))),
      );
    }).toList();
  }
}
