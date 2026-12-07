import 'package:flutter/material.dart';

import '../../models/device_profile.dart';
import 'section_title.dart';

/// 认证设备选择：决定占用哪个终端槽位。
class DeviceSection extends StatelessWidget {
  const DeviceSection({
    super.key,
    required this.profileId,
    required this.onSelect,
  });

  final String profileId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              icon: Icons.devices_rounded,
              title: '认证设备',
              subtitle: '决定占用哪个终端槽位',
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 10.0;
                final width = (constraints.maxWidth - spacing * 2) / 3;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final p in DeviceProfile.presets)
                      _DeviceTile(
                        width: width,
                        profile: p,
                        selected: profileId == p.id,
                        onTap: () => onSelect(p.id),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

IconData _iconFor(String id) => switch (id) {
      'pc' => Icons.computer_rounded,
      'android_phone' => Icons.smartphone_rounded,
      'iphone' => Icons.phone_iphone_rounded,
      'ipad' => Icons.tablet_mac_rounded,
      'android_tablet' => Icons.tablet_android_rounded,
      'custom' => Icons.tune_rounded,
      _ => Icons.devices_rounded,
    };

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.width,
    required this.profile,
    required this.selected,
    required this.onTap,
  });

  final double width;
  final DeviceProfile profile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    return SizedBox(
      width: width,
      child: Material(
        color: selected
            ? scheme.primary
            : scheme.surfaceContainerHighest.withValues(alpha: .45),
        animationDuration: const Duration(milliseconds: 160),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 86,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? scheme.primary
                    : scheme.outlineVariant.withValues(alpha: .55),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_iconFor(profile.id), size: 24, color: fg),
                const SizedBox(height: 7),
                Text(
                  profile.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
