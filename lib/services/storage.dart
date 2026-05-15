import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:period_tracker/models/models.dart';

class StorageService {
  static StorageService? _instance;
  File? _file;
  List<PeriodRecord> _records = [];
  AppSettings _settings = AppSettings();
  bool _loaded = false;

  StorageService._();

  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }

  List<PeriodRecord> get records => List.unmodifiable(_records);
  AppSettings get settings => _settings;

  Future<void> init() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final appDir = Directory('${dir.path}/period_tracker');
      if (!await appDir.exists()) await appDir.create(recursive: true);
      _file = File('${appDir.path}/data.json');
    } catch (_) {
      // Web 不支持 path_provider，使用内存存储
      _loaded = true;
      return;
    }
    await load();
  }

  bool get _canPersist => _file != null;

  Future<void> load() async {
    if (_loaded) return;
    if (!_canPersist || !await _file!.exists()) {
      _records = [];
      _settings = AppSettings();
      _loaded = true;
      return;
    }
    try {
      final json = jsonDecode(await _file!.readAsString()) as Map<String, dynamic>;
      _records = (json['records'] as List?)?.map((e) => PeriodRecord.fromJson(e as Map<String, dynamic>)).toList() ?? [];
      _settings = json['settings'] != null ? AppSettings.fromJson(json['settings'] as Map<String, dynamic>) : AppSettings();
    } catch (_) {
      _records = [];
      _settings = AppSettings();
    }
    _loaded = true;
  }

  Future<void> _save() async {
    if (!_canPersist) return;
    final json = {
      'records': _records.map((r) => r.toJson()).toList(),
      'settings': _settings.toJson(),
    };
    await _file!.writeAsString(jsonEncode(json));
  }

  Future<void> addRecord(PeriodRecord record) async {
    _records.add(record);
    await _save();
  }

  Future<void> updateRecord(int index, PeriodRecord record) async {
    if (index >= 0 && index < _records.length) {
      _records[index] = record;
      await _save();
    }
  }

  Future<void> deleteRecord(int index) async {
    if (index >= 0 && index < _records.length) {
      _records.removeAt(index);
      await _save();
    }
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    await _save();
  }

  bool hasRecordOn(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return _records.any((r) =>
      DateTime(r.startDate.year, r.startDate.month, r.startDate.day) == d);
  }

  PeriodRecord? getRecordOn(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    for (final r in _records) {
      final rs = DateTime(r.startDate.year, r.startDate.month, r.startDate.day);
      if (rs == d) return r;
    }
    return null;
  }
}
