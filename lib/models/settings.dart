import '../enum/app_color_style.dart';
import '../enum/app_theme_mode.dart';
import 'device_profile.dart';

/// 本机保存的登录、网络与外观设置。
///
/// 字段与 `settings.json` 的键一一对应；读取时任何缺失或类型不符都回落默认值，
/// 不允许把存储异常抛到界面。
class Settings {
  const Settings({
    this.username = '',
    this.password = '',
    this.serverUrl = 'http://100.100.9.2',
    this.wlanAcName = 'GiWiFi_lnsfHG',
    this.profileId = 'pc',
    this.customUa = '',
    this.remember = true,
    this.keepAlive = false,
    this.themeMode = AppThemeMode.system,
    this.seedColor = defaultSeedColor,
    this.colorStyle = AppColorStyle.vivid,
    this.pureBlack = false,
  });

  /// 默认主色：FlClash 蓝。与 `ui/theme/color.dart` 的 `kSeedBlue` 同值；
  /// `models/` 不引用 `ui/`，因此这里用字面量。
  static const int defaultSeedColor = 0xFF007AFF;

  static const String keyUsername = 'username';
  static const String keyPassword = 'password';
  static const String keyServerUrl = 'server_url';
  static const String keyWlanAcName = 'wlan_ac_name';
  static const String keyProfileId = 'profile_id';
  static const String keyCustomUa = 'custom_ua';
  static const String keyRemember = 'remember';
  static const String keyKeepAlive = 'keep_alive';
  static const String keyThemeMode = 'theme_mode';
  static const String keySeedColor = 'seed_color';
  static const String keyColorStyle = 'color_style';
  static const String keyPureBlack = 'pure_black';

  final String username;
  final String password;
  final String serverUrl;
  final String wlanAcName;
  final String profileId;
  final String customUa;
  final bool remember;
  final bool keepAlive;
  final AppThemeMode themeMode;
  final int seedColor;
  final AppColorStyle colorStyle;
  final bool pureBlack;

  /// 当前选择对应的认证设备；自定义模式取填写的 UA。
  DeviceProfile get profile {
    if (profileId == 'custom') {
      return DeviceProfile(
        id: 'custom',
        label: '自定义',
        userAgent: customUa.trim(),
      );
    }
    return DeviceProfile.byId(profileId);
  }

  Settings copyWith({
    String? username,
    String? password,
    String? serverUrl,
    String? wlanAcName,
    String? profileId,
    String? customUa,
    bool? remember,
    bool? keepAlive,
    AppThemeMode? themeMode,
    int? seedColor,
    AppColorStyle? colorStyle,
    bool? pureBlack,
  }) {
    return Settings(
      username: username ?? this.username,
      password: password ?? this.password,
      serverUrl: serverUrl ?? this.serverUrl,
      wlanAcName: wlanAcName ?? this.wlanAcName,
      profileId: profileId ?? this.profileId,
      customUa: customUa ?? this.customUa,
      remember: remember ?? this.remember,
      keepAlive: keepAlive ?? this.keepAlive,
      themeMode: themeMode ?? this.themeMode,
      seedColor: seedColor ?? this.seedColor,
      colorStyle: colorStyle ?? this.colorStyle,
      pureBlack: pureBlack ?? this.pureBlack,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        keyUsername: username,
        keyPassword: password,
        keyServerUrl: serverUrl,
        keyWlanAcName: wlanAcName,
        keyProfileId: profileId,
        keyCustomUa: customUa,
        keyRemember: remember,
        keyKeepAlive: keepAlive,
        keyThemeMode: themeMode.name,
        keySeedColor: seedColor,
        keyColorStyle: colorStyle.name,
        keyPureBlack: pureBlack,
      };

  factory Settings.fromJson(Map<String, Object?> json) {
    String readString(String key, String fallback) {
      final value = json[key];
      return value is String ? value : fallback;
    }

    bool readBool(String key, bool fallback) {
      final value = json[key];
      return value is bool ? value : fallback;
    }

    T readEnum<T extends Enum>(List<T> values, String key, T fallback) {
      final value = json[key];
      if (value is String) {
        for (final candidate in values) {
          if (candidate.name == value) return candidate;
        }
      }
      return fallback;
    }

    final rawSeed = json[keySeedColor];
    final seed = rawSeed is int && rawSeed > 0 && rawSeed <= 0xFFFFFFFF
        ? rawSeed
        : defaultSeedColor;

    return Settings(
      username: readString(keyUsername, ''),
      password: readString(keyPassword, ''),
      serverUrl: readString(keyServerUrl, 'http://100.100.9.2'),
      wlanAcName: readString(keyWlanAcName, 'GiWiFi_lnsfHG'),
      profileId: readString(keyProfileId, 'pc'),
      customUa: readString(keyCustomUa, ''),
      remember: readBool(keyRemember, true),
      keepAlive: readBool(keyKeepAlive, false),
      themeMode: readEnum(
        AppThemeMode.values,
        keyThemeMode,
        AppThemeMode.system,
      ),
      seedColor: seed,
      colorStyle: readEnum(
        AppColorStyle.values,
        keyColorStyle,
        AppColorStyle.vivid,
      ),
      pureBlack: readBool(keyPureBlack, false),
    );
  }
}
