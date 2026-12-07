/// 一次认证操作的日志条目。
class LogEntry {
  const LogEntry({
    required this.time,
    required this.device,
    required this.success,
    required this.message,
  });

  final DateTime time;
  final String device;
  final bool success;
  final String message;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'time': time.millisecondsSinceEpoch,
        'device': device,
        'success': success,
        'message': message,
      };

  factory LogEntry.fromJson(Map<String, dynamic> json) => LogEntry(
        time: DateTime.fromMillisecondsSinceEpoch(json['time'] as int? ?? 0),
        device: json['device'] as String? ?? '',
        success: json['success'] as bool? ?? false,
        message: json['message'] as String? ?? '',
      );
}
