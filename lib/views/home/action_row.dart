import 'package:flutter/material.dart';

import '../../theme.dart';

/// 主操作行：一键认证 / 停止认证 + 检查状态。
class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    required this.busy,
    required this.checking,
    required this.onPrimary,
    required this.onCheck,
  });

  final bool busy;
  final bool checking;
  final VoidCallback onPrimary;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            flex: 11,
            child: _PrimaryButton(
                busy: busy, checking: checking, onPressed: onPrimary)),
        const SizedBox(width: 12),
        Expanded(
          flex: 8,
          child: OutlinedButton.icon(
            onPressed: busy || checking ? null : onCheck,
            icon: checking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.wifi_tethering_rounded, size: 20),
            label: Text(checking ? '检测中…' : '检查状态'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.busy,
    required this.checking,
    required this.onPressed,
  });

  final bool busy;
  final bool checking;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: checking
              ? LinearGradient(
                  colors: [
                    scheme.surfaceContainerHighest,
                    scheme.surfaceContainerHighest,
                  ],
                )
              : kBrandGradient,
        ),
        child: FilledButton(
          onPressed: checking ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: kBrandInk,
            disabledForegroundColor:
                checking ? scheme.onSurfaceVariant : kBrandInk,
            elevation: 0,
            minimumSize: const Size.fromHeight(56),
            shape: const RoundedRectangleBorder(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: kBrandInk,
                  ),
                )
              else
                const Icon(Icons.login_rounded, size: 20),
              const SizedBox(width: 8),
              Text(busy ? '停止认证' : '一键认证'),
            ],
          ),
        ),
      ),
    );
  }
}
