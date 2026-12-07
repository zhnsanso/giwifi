import 'package:flutter/foundation.dart';

import '../core/settings_repository.dart';
import '../models/log_entry.dart';

/// 认证记录列表。
///
/// 追加时先更新内存快照再落盘，界面无需等待磁盘；仓储内部串行写入并保证
/// 同一份上限与顺序。
class LogController extends ChangeNotifier {
  LogController(this._repository);

  final SettingsRepository _repository;
  List<LogEntry> _entries = const <LogEntry>[];

  List<LogEntry> get entries => _entries;

  Future<void> load() async {
    _entries = await _repository.loadLog();
    notifyListeners();
  }

  Future<void> append(LogEntry entry) async {
    _entries = <LogEntry>[entry, ..._entries]
        .take(_repository.maxLogEntries)
        .toList(growable: false);
    notifyListeners();
    await _repository.appendLog(entry);
  }

  Future<void> clear() async {
    _entries = const <LogEntry>[];
    notifyListeners();
    await _repository.clearLog();
  }
}
