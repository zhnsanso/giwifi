import 'package:flutter/foundation.dart';

import '../common/errors.dart';
import '../core/auth_service.dart';
import '../models/log_entry.dart';
import '../models/settings.dart';
import 'log_controller.dart';

/// 认证动作与结果状态。
///
/// 视图只读 [busy]、[checking]、[message] 等字段，通过 [login] / [checkOnline] /
/// [cancel] 发动作；HTTP 与门户细节仍留在 `core/`。
class AuthController extends ChangeNotifier {
  AuthController({
    required LogController logs,
    AuthService Function(String baseUrl, String wlanAcName)? createService,
  })  : _logs = logs,
        _createService = createService ?? _defaultService;

  static const Map<OnlineStatus, String> _statusMessages =
      <OnlineStatus, String>{
    OnlineStatus.online: '当前设备已在线',
    OnlineStatus.offline: '当前设备未认证（离线）',
    OnlineStatus.unknown: '状态未知（可能不在校园网）',
  };

  static AuthService _defaultService(String baseUrl, String wlanAcName) {
    return AuthService(baseUrl: baseUrl, wlanAcName: wlanAcName);
  }

  final LogController _logs;
  final AuthService Function(String baseUrl, String wlanAcName) _createService;

  AuthService? _active;
  LoginOutcome? _outcome;
  String? _message;
  bool _success = false;
  bool _busy = false;
  bool _checking = false;
  OnlineStatus? _onlineStatus;

  LoginOutcome? get outcome => _outcome;
  String? get message => _message;
  bool get success => _success;
  bool get busy => _busy;
  bool get checking => _checking;
  OnlineStatus? get onlineStatus => _onlineStatus;

  /// 执行一次完整认证；进度文案通过 [message] 实时更新。
  Future<void> login({
    required Settings settings,
    required String userAgent,
    required String deviceLabel,
    Future<bool> Function(String info)? onRebindConfirm,
    Future<bool> Function()? onSwitchConfirm,
  }) async {
    if (_busy) return;

    _busy = true;
    _outcome = null;
    _message = null;
    _success = false;
    notifyListeners();

    final auth = _createService(settings.serverUrl, settings.wlanAcName);
    _active = auth;
    try {
      final outcome = await auth.login(
        username: settings.username,
        password: settings.password,
        userAgent: userAgent,
        onRebindConfirm: onRebindConfirm,
        onSwitchConfirm: onSwitchConfirm,
        onStatus: (status) {
          _message = status;
          _success = false;
          notifyListeners();
        },
      );
      _outcome = outcome;
      _message = outcome.message;
      _success = outcome.success;
      _onlineStatus =
          outcome.success ? OnlineStatus.online : OnlineStatus.offline;
      notifyListeners();
      await _logs.append(
        LogEntry(
          time: DateTime.now(),
          device: deviceLabel,
          success: outcome.success,
          message: outcome.message,
        ),
      );
    } catch (error) {
      final cancelled = error is AuthCancelledException || auth.isCancelled;
      final message = cancelled ? '认证已停止' : userFacingMessage(error);
      _success = false;
      _message = message;
      _onlineStatus = OnlineStatus.unknown;
      notifyListeners();
      await _logs.append(
        LogEntry(
          time: DateTime.now(),
          device: deviceLabel,
          success: false,
          message: message,
        ),
      );
    } finally {
      if (identical(_active, auth)) _active = null;
      _busy = false;
      notifyListeners();
    }
  }

  /// 查询当前设备在线状态；失败时显示友好文案并标记未知。
  Future<void> checkOnline({
    required Settings settings,
    required String userAgent,
  }) async {
    if (_checking) return;

    _checking = true;
    notifyListeners();
    try {
      final status = await _createService(
        settings.serverUrl,
        settings.wlanAcName,
      ).checkOnline(userAgent);
      _onlineStatus = status;
      _success = status == OnlineStatus.online;
      _message = _statusMessages[status];
    } catch (error) {
      _onlineStatus = OnlineStatus.unknown;
      _success = false;
      _message = userFacingMessage(error);
    } finally {
      _checking = false;
      notifyListeners();
    }
  }

  /// 中断正在进行的认证。
  void cancel() {
    if (!_busy) return;
    _active?.cancel();
    _message = '正在停止认证…';
    notifyListeners();
  }

  /// 页面销毁时终止在途请求，但不改变界面状态。
  void abort() {
    _active?.cancel();
  }
}
