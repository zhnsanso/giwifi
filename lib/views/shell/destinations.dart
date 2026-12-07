import 'package:flutter/material.dart';

import '../../ui/icons.dart';

/// 壳层的三个页面。
enum ShellPage { status, settings, logs }

/// 导航项定义，侧栏与底部导航共用。
class ShellDestination {
  const ShellDestination({
    required this.page,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final ShellPage page;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<ShellDestination> shellDestinations = <ShellDestination>[
  ShellDestination(
    page: ShellPage.status,
    label: '状态',
    icon: AppIcons.status,
    selectedIcon: AppIcons.status,
  ),
  ShellDestination(
    page: ShellPage.settings,
    label: '设置',
    icon: AppIcons.settings,
    selectedIcon: AppIcons.settings,
  ),
  ShellDestination(
    page: ShellPage.logs,
    label: '记录',
    icon: AppIcons.logs,
    selectedIcon: AppIcons.logs,
  ),
];
