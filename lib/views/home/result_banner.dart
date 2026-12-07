import 'package:flutter/material.dart';

/// 横幅语义：成功、失败、进行中。
enum ResultTone { success, failure, progress }

/// 认证结果横幅：成功与失败两套配色，进行中用中性色，切换时淡入并展开。
class ResultBanner extends StatelessWidget {
  const ResultBanner({super.key, required this.message, required this.tone});

  final String? message;
  final ResultTone tone;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ok = tone == ResultTone.success;
    final pending = tone == ResultTone.progress;
    final bg = pending
        ? scheme.surfaceContainerHighest
        : (isDark
            ? (ok ? const Color(0xFF14331F) : const Color(0xFF3A1B1E))
            : (ok ? const Color(0xFFE8F8EF) : const Color(0xFFFDECEC)));
    final fg = pending
        ? scheme.onSurfaceVariant
        : (isDark
            ? (ok ? const Color(0xFF7BE3AB) : const Color(0xFFFFA6A0))
            : (ok ? const Color(0xFF14794A) : const Color(0xFFB3261E)));
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SizeTransition(sizeFactor: animation, child: child),
      ),
      child: Container(
        key: ValueKey<String>('${tone.name}:$message'),
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: fg.withValues(alpha: .35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              switch (tone) {
                ResultTone.success => Icons.check_circle_rounded,
                ResultTone.failure => Icons.error_outline_rounded,
                ResultTone.progress => Icons.hourglass_top_rounded,
              },
              color: fg,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: fg,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
