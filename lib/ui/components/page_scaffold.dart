import 'package:flutter/material.dart';

import '../theme/typography.dart';

/// 页面骨架：标题栏 + 内容区。
///
/// 标题栏不画底色、滚动不加阴影；桌面高 56，移动端高 52。
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions = const <Widget>[],
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width <= 600;
    final hPadding = compact ? 16.0 : 24.0;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: compact ? 52 : 56,
            child: Padding(
              padding: EdgeInsets.only(left: hPadding, right: hPadding - 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyle.pageTitle.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
