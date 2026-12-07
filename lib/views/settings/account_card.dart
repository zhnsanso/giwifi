import 'package:flutter/material.dart';

import '../../ui/components/app_card.dart';
import '../../ui/components/app_text_field.dart';
import '../../ui/components/setting_row.dart';
import '../../ui/icons.dart';
import 'settings_widgets.dart';

/// 设置页的账号分组：账号、密码、是否记住。
class AccountCard extends StatelessWidget {
  const AccountCard({
    super.key,
    required this.username,
    required this.password,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.remember,
    required this.onRememberChanged,
  });

  final TextEditingController username;
  final TextEditingController password;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final bool remember;
  final ValueChanged<bool> onRememberChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: SectionHeader(
              title: '账号',
              subtitle: '用于 GiWiFi 门户认证，仅保存在本机',
            ),
          ),
          SettingsLabeledField(
            label: '上网账号',
            child: AppTextField(
              controller: username,
              bare: true,
              hint: '学号 / 手机号',
              textInputAction: TextInputAction.next,
            ),
          ),
          const SettingsDivider(),
          SettingsLabeledField(
            label: '密码',
            child: AppTextField(
              controller: password,
              bare: true,
              obscure: obscurePassword,
              hint: '门户密码',
              textInputAction: TextInputAction.done,
              suffix: IconButton(
                onPressed: onToggleObscure,
                tooltip: obscurePassword ? '显示密码' : '隐藏密码',
                icon: Icon(
                  obscurePassword ? AppIcons.eye : AppIcons.eyeOff,
                  size: 18,
                ),
              ),
            ),
          ),
          SettingRow(
            title: '记住账号密码',
            subtitle: '关闭后不写入本机配置文件',
            trailing: AppSwitch(
              value: remember,
              onChanged: onRememberChanged,
            ),
          ),
        ],
      ),
    );
  }
}
