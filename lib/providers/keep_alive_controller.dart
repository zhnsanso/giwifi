import 'dart:async';

import 'package:flutter/foundation.dart';

import '../common/app_log.dart';
import '../core/auth_service.dart' show OnlineStatus;
import 'auth_controller.dart';
import 'settings_controller.dart';

/// 断线自动重连：每 60 秒检查一次在线状态，掉线就无人值守地重新认证。
///
/// 开关持久化在 [Settings.keepAlive]；本类只负责计时与动作，界面不再持有
/// 定时器，避免页面切走后重连停摆、或后台认证弹出对话框。
class KeepAliveController extends ChangeNotifier {
  KeepAliveController({
    required SettingsController settings,
    required AuthController auth,
    this.interval = const Duration(seconds: 60),
  })  : _settings = settings,
        _auth = auth {
    _wasEnabled = enabled;
    _settings.addListener(_onSettingsChanged);
  }

  final SettingsController _settings;
  final AuthController _auth;
  final Duration interval;

  Timer? _timer;
  bool _wasEnabled = false;
  bool _disposed = false;

  bool get enabled => _settings.settings.keepAlive;

  /// 只应在配置加载完成后调用一次，恢复上次退出时的计时器。
  void start() {
    _wasEnabled = enabled;
    _syncTimer();
  }

  Future<void> setEnabled(bool value) async {
    final settings = _settings.settings;
    if (settings.keepAlive == value) return;
    await _settings.save(settings.copyWith(keepAlive: value));
    AppLog.info('keepalive', value ? '已开启断线自动重连' : '已关闭断线自动重连');
  }

  void _onSettingsChanged() {
    if (enabled == _wasEnabled) return;
    _wasEnabled = enabled;
    _syncTimer();
    notifyListeners();
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (!enabled) return;
    _timer = Timer.periodic(interval, (_) => _tick());
  }

  Future<void> _tick() async {
    if (_disposed || _auth.busy || _auth.checking) return;
    final settings = _settings.settings;
    final profile = settings.profile;
    if (profile.userAgent.isEmpty) return;

    await _auth.checkOnline(settings: settings, userAgent: profile.userAgent);
    if (_disposed || _auth.onlineStatus != OnlineStatus.offline) return;
    await _auth.login(
      settings: settings,
      userAgent: profile.userAgent,
      deviceLabel: profile.label,
      autoSwitch: true,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _settings.removeListener(_onSettingsChanged);
    super.dispose();
  }
}
