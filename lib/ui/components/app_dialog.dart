import 'package:flutter/material.dart';

import '../theme/color.dart';
import '../theme/typography.dart';

/// 确认对话框：胶囊按钮，确认在右；危险操作用 iOS 红。
Future<bool> showConfirmDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  String cancelLabel = '取消',
  String confirmLabel = '确认',
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;
      final palette = AppPalette.of(dialogContext);
      final accent = destructive ? palette.destructive : scheme.primary;
      return AlertDialog(
        icon: Icon(icon, color: accent),
        title: Text(title),
        content: Text(message, style: AppTextStyle.subheadline),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: palette.destructive)
                : null,
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// 信息对话框（关于、错误说明）。
Future<void> showInfoDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        icon: Icon(icon, color: scheme.primary),
        title: Text(title),
        content: Text(message, style: AppTextStyle.subheadline),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('知道了'),
          ),
        ],
      );
    },
  );
}
