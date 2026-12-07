import 'package:flutter/material.dart';

/// 页脚提示：使用前提与账号约定。
class FooterNote extends StatelessWidget {
  const FooterNote({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 20, 6, 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: scheme.onSurfaceVariant.withValues(alpha: .7),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '请先连接校园 WiFi（未认证状态）再使用。'
              '本工具仅用于自己已购套餐的账号。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                color: scheme.onSurfaceVariant.withValues(alpha: .8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
