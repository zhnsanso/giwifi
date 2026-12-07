/// 本机保存的登录与网络设置。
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
  });

  static const String keyUsername = 'username';
  static const String keyPassword = 'password';
  static const String keyServerUrl = 'server_url';
  static const String keyWlanAcName = 'wlan_ac_name';
  static const String keyProfileId = 'profile_id';
  static const String keyCustomUa = 'custom_ua';
  static const String keyRemember = 'remember';

  final String username;
  final String password;
  final String serverUrl;
  final String wlanAcName;
  final String profileId;
  final String customUa;
  final bool remember;

  Settings copyWith({
    String? username,
    String? password,
    String? serverUrl,
    String? wlanAcName,
    String? profileId,
    String? customUa,
    bool? remember,
  }) {
    return Settings(
      username: username ?? this.username,
      password: password ?? this.password,
      serverUrl: serverUrl ?? this.serverUrl,
      wlanAcName: wlanAcName ?? this.wlanAcName,
      profileId: profileId ?? this.profileId,
      customUa: customUa ?? this.customUa,
      remember: remember ?? this.remember,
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
      };

  factory Settings.fromJson(Map<String, Object?> json) {
    String readString(String key, String fallback) {
      final value = json[key];
      return value is String ? value : fallback;
    }

    return Settings(
      username: readString(keyUsername, ''),
      password: readString(keyPassword, ''),
      serverUrl: readString(keyServerUrl, 'http://100.100.9.2'),
      wlanAcName: readString(keyWlanAcName, 'GiWiFi_lnsfHG'),
      profileId: readString(keyProfileId, 'pc'),
      customUa: readString(keyCustomUa, ''),
      remember: json[keyRemember] is bool ? json[keyRemember]! as bool : true,
    );
  }
}
