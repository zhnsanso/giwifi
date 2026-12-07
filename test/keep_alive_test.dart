import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:giwifi_ua_switcher/core/settings_repository.dart';
import 'package:giwifi_ua_switcher/enum/app_color_style.dart';
import 'package:giwifi_ua_switcher/enum/app_theme_mode.dart';
import 'package:giwifi_ua_switcher/models/settings.dart';
import 'package:giwifi_ua_switcher/providers/auth_controller.dart';
import 'package:giwifi_ua_switcher/providers/keep_alive_controller.dart';
import 'package:giwifi_ua_switcher/providers/log_controller.dart';
import 'package:giwifi_ua_switcher/providers/settings_controller.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('giwifi_keepalive_test');
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('保活开关写入配置并可恢复', () async {
    final repository = SettingsRepository(configDirOverride: dir.path);
    final settings = SettingsController(repository);
    await settings.load();
    final logs = LogController(repository);
    final auth = AuthController(logs: logs);
    final keepAlive = KeepAliveController(settings: settings, auth: auth);
    addTearDown(() {
      keepAlive.dispose();
      auth.dispose();
      logs.dispose();
      settings.dispose();
    });

    expect(keepAlive.enabled, isFalse);
    await keepAlive.setEnabled(true);
    expect(keepAlive.enabled, isTrue);
    expect((await repository.load()).keepAlive, isTrue);

    await keepAlive.setEnabled(false);
    expect(keepAlive.enabled, isFalse);
    expect((await repository.load()).keepAlive, isFalse);
  });

  test('自定义设备用填写的 UA，预设设备取内置 UA', () {
    const custom = Settings(profileId: 'custom', customUa: ' MyUA ');
    expect(custom.profile.id, 'custom');
    expect(custom.profile.userAgent, 'MyUA');

    const preset = Settings(profileId: 'ipad');
    expect(preset.profile.userAgent, contains('iPad'));
  });

  test('外观字段缺省与脏值回落默认', () {
    final fallback = Settings.fromJson(const <String, Object?>{});
    expect(fallback.themeMode, AppThemeMode.system);
    expect(fallback.colorStyle, AppColorStyle.vivid);
    expect(fallback.seedColor, Settings.defaultSeedColor);
    expect(fallback.pureBlack, isFalse);

    final dirty = Settings.fromJson(const <String, Object?>{
      'theme_mode': 'neon',
      'color_style': 7,
      'seed_color': -1,
      'pure_black': 'yes',
    });
    expect(dirty.themeMode, AppThemeMode.system);
    expect(dirty.colorStyle, AppColorStyle.vivid);
    expect(dirty.seedColor, Settings.defaultSeedColor);
    expect(dirty.pureBlack, isFalse);
  });

  test('外观字段可往返存储', () async {
    final repository = SettingsRepository(configDirOverride: dir.path);
    await repository.save(
      const Settings(
        themeMode: AppThemeMode.dark,
        seedColor: 0xFFF3D223,
        colorStyle: AppColorStyle.tinted,
        pureBlack: true,
      ),
    );

    final loaded = await repository.load();
    expect(loaded.themeMode, AppThemeMode.dark);
    expect(loaded.seedColor, 0xFFF3D223);
    expect(loaded.colorStyle, AppColorStyle.tinted);
    expect(loaded.pureBlack, isTrue);
  });
}
