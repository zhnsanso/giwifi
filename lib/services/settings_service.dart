import '../core/settings_repository.dart';
import '../models/log_entry.dart';
import '../models/settings.dart';

export '../models/log_entry.dart';
export '../models/settings.dart';

/// 兼容门面：P1 期间保留旧的静态 API，内部委托 [SettingsRepository]。
/// P2 结束后改用构造注入的仓储。
class SettingsService {
  static const String kUsername = Settings.keyUsername;
  static const String kPassword = Settings.keyPassword;
  static const String kServerUrl = Settings.keyServerUrl;
  static const String kWlanAcName = Settings.keyWlanAcName;
  static const String kProfileId = Settings.keyProfileId;
  static const String kCustomUa = Settings.keyCustomUa;
  static const String kRemember = Settings.keyRemember;
  static const String kLog = SettingsRepository.keyLog;
  static const int kMaxLog = 50;

  /// 测试专用：覆盖配置目录（正常使用请保持为 null）。
  static String? configDirOverride;

  static SettingsRepository? _repository;
  static String? _repositoryDir;

  static SettingsRepository get _repo {
    final dir = configDirOverride;
    if (_repository == null || _repositoryDir != dir) {
      _repository = SettingsRepository(configDirOverride: dir);
      _repositoryDir = dir;
    }
    return _repository!;
  }

  static Future<void> saveLoginInfo({
    required String username,
    required String password,
    required String serverUrl,
    String wlanAcName = 'GiWiFi_lnsfHG',
    required String profileId,
    required String customUa,
    required bool remember,
  }) {
    return _repo.save(
      Settings(
        username: username,
        password: password,
        serverUrl: serverUrl,
        wlanAcName: wlanAcName,
        profileId: profileId,
        customUa: customUa,
        remember: remember,
      ),
    );
  }

  static Future<Map<String, Object>> loadLoginInfo() async {
    final settings = await _repo.load();
    return <String, Object>{
      kUsername: settings.username,
      kPassword: settings.password,
      kServerUrl: settings.serverUrl,
      kWlanAcName: settings.wlanAcName,
      kProfileId: settings.profileId,
      kCustomUa: settings.customUa,
      kRemember: settings.remember,
    };
  }

  static Future<List<LogEntry>> loadLog() => _repo.loadLog();

  static Future<void> appendLog(LogEntry entry) => _repo.appendLog(entry);

  static Future<void> clearLog() => _repo.clearLog();
}
