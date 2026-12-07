import 'package:flutter/material.dart';

import '../../ui/surface.dart';
import '../../ui/theme/typography.dart';

/// 设置卡片里的「小标题 + 控件」纵向布局。
class SettingsLabeledField extends StatelessWidget {
  const SettingsLabeledField({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: AppTextStyle.caption1.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// 与 [SettingsLabeledField] 同构，但内容左对齐，适合 Wrap / Row。
class SettingsLabeledWrap extends StatelessWidget {
  const SettingsLabeledWrap({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyle.caption1.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: scheme.divider,
    );
  }
}
