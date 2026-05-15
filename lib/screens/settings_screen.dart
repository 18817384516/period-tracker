import 'package:flutter/material.dart';
import 'package:period_tracker/models/models.dart';
import 'package:period_tracker/services/storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late StorageService _storage;
  late AppSettings _settings;
  late TextEditingController _cycleCtrl;
  late TextEditingController _periodCtrl;

  @override
  void initState() {
    super.initState();
    _storage = StorageService.instance;
    _settings = _storage.settings;
    _cycleCtrl = TextEditingController(text: '${_settings.cycleLength}');
    _periodCtrl = TextEditingController(text: '${_settings.periodLength}');
  }

  @override
  void dispose() {
    _cycleCtrl.dispose();
    _periodCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFF4A3030),
        elevation: 0,
        title: const Text('提醒设置'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 周期设置
          _section('周期设置', [
            _inputRow('平均周期长度（天）', _cycleCtrl, (v) {
              final val = int.tryParse(v);
              if (val != null && val > 0) {
                _settings.cycleLength = val;
                _storage.updateSettings(_settings);
              }
            }),
            _inputRow('经期长度（天）', _periodCtrl, (v) {
              final val = int.tryParse(v);
              if (val != null && val > 0) {
                _settings.periodLength = val;
                _storage.updateSettings(_settings);
              }
            }),
          ]),
          const SizedBox(height: 16),

          // 提醒设置
          _section('提醒设置', [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('开启经期提醒', style: TextStyle(color: Color(0xFF4A3030))),
              value: _settings.remindEnabled,
              activeColor: const Color(0xFFE86B8C),
              onChanged: (v) {
                setState(() {
                  _settings.remindEnabled = v;
                  _storage.updateSettings(_settings);
                });
              },
            ),
            if (_settings.remindEnabled) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('提前提醒', style: TextStyle(color: Color(0xFF4A3030))),
                subtitle: const Text('在预计经期前提醒', style: TextStyle(fontSize: 12, color: Color(0xFF8A6A6A))),
                value: _settings.remindBeforeDays,
                activeColor: const Color(0xFFE86B8C),
                onChanged: (v) {
                  setState(() {
                    _settings.remindBeforeDays = v;
                    _storage.updateSettings(_settings);
                  });
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('提醒时间', style: TextStyle(color: Color(0xFF4A3030))),
                trailing: Text('${_settings.remindHour.toString().padLeft(2, '0')}:${_settings.remindMinute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 16, color: Color(0xFFE86B8C))),
                onTap: () => _pickTime(),
              ),
            ],
          ]),
          const SizedBox(height: 16),

          // 使用说明
          _section('使用说明', [
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.looks_one, color: Color(0xFFE86B8C)),
              title: Text('在首页点击"记录经期"', style: TextStyle(fontSize: 14, color: Color(0xFF4A3030))),
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.looks_two, color: Color(0xFFE86B8C)),
              title: Text('记录你的身体症状', style: TextStyle(fontSize: 14, color: Color(0xFF4A3030))),
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.looks_3, color: Color(0xFFE86B8C)),
              title: Text('自动推算下次经期和排卵期', style: TextStyle(fontSize: 14, color: Color(0xFF4A3030))),
            ),
          ]),
          const SizedBox(height: 20),

          Center(
            child: Text(
              '经期助手 v1.0.0',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A3030))),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _inputRow(String label, TextEditingController ctrl, void Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Color(0xFF4A3030)))),
          SizedBox(
            width: 60,
            child: TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                isDense: true,
              ),
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: 8),
          const Text('天', style: TextStyle(color: Color(0xFF8A6A6A))),
        ],
      ),
    );
  }

  void _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _settings.remindHour, minute: _settings.remindMinute),
    );
    if (t != null) {
      setState(() {
        _settings.remindHour = t.hour;
        _settings.remindMinute = t.minute;
        _storage.updateSettings(_settings);
      });
    }
  }
}
