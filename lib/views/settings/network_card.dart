import 'package:flutter/material.dart';

import '../../ui/components/app_card.dart';
import '../../ui/components/app_text_field.dart';
import '../../ui/components/setting_row.dart';
import 'settings_widgets.dart';

/// 设置页的网络分组：服务器、AC、保活开关。
class SettingsNetworkCard extends StatelessWidget {
  const SettingsNetworkCard({
    super.key,
    required this.server,
    required this.acName,
    required this.keepAlive,
    required this.onKeepAliveChanged,
  });

  final TextEditingController server;
  final TextEditingController acName;
  final bool keepAlive;
  final ValueChanged<bool> onKeepAliveChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: SectionHeader(title: '网络'),
          ),
          SettingsLabeledField(
            label: '服务器地址',
            child: AppTextField(
              controller: server,
              bare: true,
              monospace: true,
              hint: 'http://100.100.9.2',
            ),
          ),
          const SettingsDivider(),
          SettingsLabeledField(
            label: 'AC 名称',
            child: AppTextField(
              controller: acName,
              bare: true,
              monospace: true,
              hint: 'GiWiFi_lnsfHG',
            ),
          ),
          SettingRow(
            title: '断线自动重连',
            subtitle: '每 60 秒检测一次，掉线无人值守重连',
            trailing: AppSwitch(
              value: keepAlive,
              onChanged: onKeepAliveChanged,
            ),
          ),
        ],
      ),
    );
  }
}
