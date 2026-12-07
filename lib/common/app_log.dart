import 'package:flutter/foundation.dart';

/// 轻量运行日志：内存环形缓冲 + 可替换的输出去向。
///
/// 默认用 [debugPrint]（debug 构建可见）；测试可用 [setSink] 收集文本断言。
class AppLog {
  AppLog._();

  static const int _capacity = 200;
  static final List<String> _entries = <String>[];
  static void Function(String line) _sink = debugPrint;

  /// 最近写入的日志，最旧在前。
  static List<String> get entries => List<String>.unmodifiable(_entries);

  static void setSink(void Function(String line) sink) {
    _sink = sink;
  }

  static void info(String tag, String message) => _write('I', tag, message);

  static void warn(String tag, String message) => _write('W', tag, message);

  static void clear() => _entries.clear();

  static void _write(String level, String tag, String message) {
    final line = '[$level][$tag] $message';
    _entries.add(line);
    if (_entries.length > _capacity) _entries.removeAt(0);
    if (kDebugMode) _sink(line);
  }
}
