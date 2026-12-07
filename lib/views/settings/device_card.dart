import 'package:flutter/material.dart';

import '../../models/device_profile.dart';
import '../../ui/components/app_card.dart';
import '../../ui/components/app_text_field.dart';
import '../../ui/components/setting_row.dart';
import '../../ui/icons.dart';

/// 设置页的认证设备分组：五个预设与自定义 UA。
class SettingsDeviceCard extends StatelessWidget {
  const SettingsDeviceCard({
    super.key,
    required this.profileId,
    required this.customUa,
    required this.onSelect,
  });

  final String profileId;
  final TextEditingController customUa;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: SectionHeader(
              title: '认证设备',
              subtitle: '决定门户分配的手机 / 平板 / 电脑槽位',
            ),
          ),
          for (var i = 0; i < DeviceProfile.presets.length; i++)
            SettingRow(
              title: DeviceProfile.presets[i].label,
              trailing: profileId == DeviceProfile.presets[i].id
                  ? Icon(AppIcons.check, size: 18, color: scheme.primary)
                  : null,
              showDivider: i != DeviceProfile.presets.length - 1,
              onTap: () => onSelect(DeviceProfile.presets[i].id),
            ),
          if (profileId == 'custom')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: AppTextField(
                controller: customUa,
                bare: true,
                hint: '粘贴自定义 User-Agent',
              ),
            ),
        ],
      ),
    );
  }
}
