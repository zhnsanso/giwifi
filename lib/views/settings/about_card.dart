import 'package:flutter/material.dart';

import '../../common/app_info.dart';
import '../../ui/components/app_card.dart';
import '../../ui/components/setting_row.dart';
import '../../ui/icons.dart';
import '../../ui/theme/typography.dart';

/// 设置页的关于分组。
class AboutCard extends StatelessWidget {
  const AboutCard({super.key, required this.onOpenRepo});

  final VoidCallback onOpenRepo;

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
            child: SectionHeader(title: '关于'),
          ),
          const SettingRow(title: '版本', trailing: Text(kAppVersion)),
          SettingRow(
            title: 'GitHub 仓库',
            subtitle: kRepoUrl,
            trailing: Icon(AppIcons.open, size: 16, color: scheme.primary),
            onTap: onOpenRepo,
            showDivider: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Text(
              '仅供个人学习与校园网自用。请遵守学校网络使用规定，'
              '不要用于绕过任何访问控制。',
              style: AppTextStyle.footnote.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
