import 'package:flutter/material.dart';

import 'destinations.dart';

/// 移动端底部导航：64 高，三栏，选中图标用主色。
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ShellPage selected;
  final ValueChanged<ShellPage> onSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selected.index,
      onDestinationSelected: (index) =>
          onSelected(shellDestinations[index].page),
      destinations: [
        for (final destination in shellDestinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: destination.label,
          ),
      ],
    );
  }
}
