import 'package:flutter/material.dart';
import 'package:period_tracker/models/models.dart';
import 'package:period_tracker/services/calculator.dart';
import 'package:period_tracker/services/storage.dart';

class TrackingScreen extends StatefulWidget {
  final PeriodRecord record;
  const TrackingScreen({super.key, required this.record});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late StorageService _storage;
  final _flowLevels = ['轻', '中', '重'];
  final _symptoms = ['腹痛', '疲劳', '头痛', '乳房胀痛', '情绪波动', '腰酸', '恶心', '水肿'];
  final _selectedSymptoms = <String>[];
  late String _flow;
  late TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _storage = StorageService.instance;
    _flow = widget.record.flowLevel;
    _selectedSymptoms.addAll(widget.record.symptoms);
    _notesCtrl = TextEditingController(text: widget.record.notes);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final day = PeriodCalculator.getCurrentPeriodDay(_storage.records);
    final prediction = PeriodCalculator.predictNext(
      _storage.records, cycleLength: _storage.settings.cycleLength,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFF4A3030),
        elevation: 0,
        title: const Text('经期记录'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('保存', style: TextStyle(color: Color(0xFFE86B8C), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 经期状态卡片
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFCE4EC), Color(0xFFFFF0F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.water_drop, color: Color(0xFFE86B8C), size: 28),
                    const SizedBox(width: 8),
                    Text('经期第$day天', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF4A3030))),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '开始于 ${widget.record.startDate.month}/${widget.record.startDate.day}',
                  style: const TextStyle(color: Color(0xFF8A6A6A)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 流量
          const Text('流量', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF4A3030))),
          const SizedBox(height: 8),
          Row(
            children: _flowLevels.map((f) {
              final selected = _flow == f;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Center(child: Text(f)),
                    selected: selected,
                    onSelected: (_) => setState(() => _flow = f),
                    selectedColor: const Color(0xFFE86B8C),
                    labelStyle: TextStyle(color: selected ? Colors.white : const Color(0xFF4A3030)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // 症状
          const Text('症状', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF4A3030))),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _symptoms.map((s) {
              final selected = _selectedSymptoms.contains(s);
              return FilterChip(
                label: Text(s),
                selected: selected,
                onSelected: (v) {
                  setState(() {
                    if (v) { _selectedSymptoms.add(s); }
                    else { _selectedSymptoms.remove(s); }
                  });
                },
                selectedColor: const Color(0xFFFCE4EC),
                checkmarkColor: const Color(0xFFE86B8C),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // 备注
          const Text('备注', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF4A3030))),
          const SizedBox(height: 8),
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: '记录一下身体感受...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 20),

          // 预测信息
          if (prediction != null) ...[
            const Divider(),
            const SizedBox(height: 12),
            const Text('预测信息', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF4A3030))),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _infoRow(Icons.schedule, '下次经期', '${prediction.daysUntilNext}天后 (${prediction.nextPeriodStart.month}/${prediction.nextPeriodStart.day})'),
                  const Divider(height: 16),
                  _infoRow(Icons.favorite, '排卵期', '${prediction.fertileStart.month}/${prediction.fertileStart.day} - ${prediction.fertileEnd.month}/${prediction.fertileEnd.day}'),
                  const Divider(height: 16),
                  _infoRow(Icons.info_outline, '安全期', '其他时间'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFE86B8C), size: 18),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Color(0xFF8A6A6A))),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF4A3030))),
      ],
    );
  }

  void _save() async {
    final records = _storage.records;
    final idx = records.indexOf(widget.record);
    if (idx >= 0) {
      widget.record.flowLevel = _flow;
      widget.record.symptoms = List.from(_selectedSymptoms);
      widget.record.notes = _notesCtrl.text;
      await _storage.updateRecord(idx, widget.record);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已保存'), backgroundColor: Color(0xFFE86B8C)),
      );
      Navigator.pop(context);
    }
  }
}
