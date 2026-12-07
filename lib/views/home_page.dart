import 'dart:async';

import 'package:flutter/material.dart';

import '../core/auth_service.dart' show OnlineStatus;
import '../core/platform/open_url.dart';
import '../models/device_profile.dart';
import '../models/settings.dart';
import '../providers/app_controller.dart';
import '../providers/auth_controller.dart';
import '../providers/log_controller.dart';
import 'home/account_section.dart';
import 'home/action_row.dart';
import 'home/advanced_section.dart';
import 'home/custom_ua_section.dart';
import 'home/device_section.dart';
import 'home/footer_note.dart';
import 'home/home_header.dart';
import 'home/log_section.dart';
import 'home/result_banner.dart';

/// 项目仓库地址（右上角入口按钮跳转）。
const String kRepoUrl = 'https://github.com/Eternite-0/LNU_Giwifi_HG';

/// 首页：只保存表单草稿与定时器，认证与存储状态来自 [AppController]。
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _serverCtrl = TextEditingController();
  final TextEditingController _acNameCtrl = TextEditingController();
  final TextEditingController _customUaCtrl = TextEditingController();

  String _profileId = 'pc';
  bool _remember = true;
  bool _obscurePassword = true;
  bool _keepAlive = false;
  Timer? _keepAliveTimer;

  AppController get _app => widget.controller;
  AuthController get _auth => _app.auth;
  LogController get _logs => _app.logs;

  @override
  void initState() {
    super.initState();
    final settings = _app.settings.settings;
    _usernameCtrl.text = settings.username;
    _passwordCtrl.text = settings.password;
    _serverCtrl.text = settings.serverUrl;
    _acNameCtrl.text = settings.wlanAcName;
    _customUaCtrl.text = settings.customUa;
    _profileId = settings.profileId;
    _remember = settings.remember;
  }

  @override
  void dispose() {
    _keepAliveTimer?.cancel();
    _auth.abort();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _serverCtrl.dispose();
    _acNameCtrl.dispose();
    _customUaCtrl.dispose();
    super.dispose();
  }

  DeviceProfile get _selectedProfile {
    if (_profileId == 'custom') {
      return DeviceProfile(
        id: 'custom',
        label: '自定义',
        userAgent: _customUaCtrl.text.trim(),
      );
    }
    return DeviceProfile.byId(_profileId);
  }

  Settings _draftSettings() => Settings(
        username: _usernameCtrl.text.trim(),
        password: _passwordCtrl.text,
        serverUrl: _serverCtrl.text.trim(),
        wlanAcName: _acNameCtrl.text.trim(),
        profileId: _profileId,
        customUa: _customUaCtrl.text.trim(),
        remember: _remember,
      );

  Future<void> _saveSettings() => _app.settings.save(_draftSettings());

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ================= 动作 =================

  Future<void> _doLogin({bool interactive = true}) async {
    final settings = _draftSettings();
    if (settings.username.isEmpty || settings.password.isEmpty) {
      _showSnack('请先填写账号和密码');
      return;
    }
    final profile = _selectedProfile;
    if (profile.userAgent.isEmpty) {
      _showSnack('请选择设备类型（自定义模式需填写 UA）');
      return;
    }

    await _saveSettings();
    await _auth.login(
      settings: _draftSettings(),
      userAgent: profile.userAgent,
      deviceLabel: profile.label,
      autoSwitch: !interactive,
      onRebindConfirm: interactive ? _confirmRebindDialog : null,
      onSwitchConfirm: interactive ? _confirmSwitchDialog : null,
    );
  }

  /// 服务器要求更换绑定设备时弹窗确认（resultCode=124）。
  Future<bool> _confirmRebindDialog(String info) async {
    if (!mounted) return false;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.devices_other_rounded, color: scheme.primary),
          title: const Text('确认更换绑定设备'),
          content: Text(
            info,
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('确认换绑'),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  /// 当前设备已在线时弹窗询问是否下线切换。
  Future<bool> _confirmSwitchDialog() async {
    if (!mounted) return false;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.swap_horiz_rounded, color: scheme.primary),
          title: const Text('当前设备已在线'),
          content: const Text(
            '要继续切换设备吗？将先注销当前在线设备，'
            '再按所选设备类型重新认证（会校验账号密码）。',
            style: TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('下线并切换'),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  void _cancelLogin() => _auth.cancel();

  Future<void> _checkOnline() async {
    final profile = _selectedProfile;
    if (profile.userAgent.isEmpty) {
      _showSnack('请选择设备类型（自定义模式需填写 UA）');
      return;
    }
    await _auth.checkOnline(
      settings: _draftSettings(),
      userAgent: profile.userAgent,
    );
  }

  void _toggleKeepAlive(bool value) {
    setState(() => _keepAlive = value);
    _keepAliveTimer?.cancel();
    if (value) {
      _keepAliveTimer = Timer.periodic(
        const Duration(seconds: 60),
        (_) => _keepAliveTick(),
      );
      _showSnack('已开启断线自动重连（每 60 秒检测一次）');
    }
  }

  Future<void> _keepAliveTick() async {
    if (_auth.busy) return;
    final profile = _selectedProfile;
    if (profile.userAgent.isEmpty) return;
    await _auth.checkOnline(
      settings: _draftSettings(),
      userAgent: profile.userAgent,
    );
    if (_auth.onlineStatus == OnlineStatus.offline && mounted) {
      await _doLogin(interactive: false);
    }
  }

  Future<void> _clearLog() async {
    await _logs.clear();
    if (!mounted) return;
    _showSnack('日志已清除');
  }

  Future<void> _openRepo() async {
    final opened = await openExternalUrl(kRepoUrl);
    if (!opened) _showSnack('未能打开浏览器，仓库地址：$kRepoUrl');
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final profile = _selectedProfile;
    return ListenableBuilder(
      listenable: _app,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              HomeHeader(status: _auth.onlineStatus, onOpenRepo: _openRepo),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                      children: [
                        DeviceSection(
                          profileId: _profileId,
                          onSelect: (id) => setState(() => _profileId = id),
                        ),
                        const SizedBox(height: 16),
                        AccountSection(
                          usernameController: _usernameCtrl,
                          passwordController: _passwordCtrl,
                          obscurePassword: _obscurePassword,
                          onToggleObscure: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          remember: _remember,
                          onRememberChanged: (v) =>
                              setState(() => _remember = v),
                        ),
                        if (profile.id == 'custom') ...[
                          const SizedBox(height: 16),
                          CustomUaSection(controller: _customUaCtrl),
                        ],
                        const SizedBox(height: 16),
                        AdvancedSection(
                          serverController: _serverCtrl,
                          acNameController: _acNameCtrl,
                          keepAlive: _keepAlive,
                          onKeepAliveChanged: _toggleKeepAlive,
                        ),
                        const SizedBox(height: 20),
                        ActionRow(
                          busy: _auth.busy,
                          checking: _auth.checking,
                          onPrimary: _auth.busy ? _cancelLogin : _doLogin,
                          onCheck: _checkOnline,
                        ),
                        ResultBanner(
                          message: _auth.busy
                              ? _auth.progressMessage
                              : _auth.message,
                          tone: _auth.busy
                              ? ResultTone.progress
                              : (_auth.success
                                  ? ResultTone.success
                                  : ResultTone.failure),
                        ),
                        const SizedBox(height: 16),
                        LogSection(entries: _logs.entries, onClear: _clearLog),
                        const FooterNote(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
