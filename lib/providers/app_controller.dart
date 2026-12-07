import 'package:flutter/foundation.dart';

import '../core/settings_repository.dart';
import 'auth_controller.dart';
import 'keep_alive_controller.dart';
import 'log_controller.dart';
import 'settings_controller.dart';

/// 应用根状态：配置、认证、记录、保活四个子控制器。
///
/// 子控制器各自 `notifyListeners`，这里统一转发给 [AppScope]，让视图只订阅
/// 一个入口；将来换状态管理只改本类与 `AppScope`。
class AppController extends ChangeNotifier {
  AppController({
    required this.settings,
    required this.auth,
    required this.logs,
  }) {
    keepAlive = KeepAliveController(settings: settings, auth: auth);
    settings.addListener(notifyListeners);
    auth.addListener(notifyListeners);
    logs.addListener(notifyListeners);
    keepAlive.addListener(notifyListeners);
  }

  /// 生产环境的默认装配；[configDirOverride] 只用于测试与自检。
  factory AppController.production({String? configDirOverride}) {
    final repository = SettingsRepository(configDirOverride: configDirOverride);
    final logs = LogController(repository);
    return AppController(
      settings: SettingsController(repository),
      auth: AuthController(logs: logs),
      logs: logs,
    );
  }

  final SettingsController settings;
  final AuthController auth;
  final LogController logs;
  late final KeepAliveController keepAlive;

  Future<void> load() async {
    await settings.load();
    await logs.load();
    keepAlive.start();
  }

  @override
  void dispose() {
    settings.removeListener(notifyListeners);
    auth.removeListener(notifyListeners);
    logs.removeListener(notifyListeners);
    keepAlive.removeListener(notifyListeners);
    keepAlive.dispose();
    settings.dispose();
    auth.dispose();
    logs.dispose();
    super.dispose();
  }
}
