import 'package:flutter/material.dart';

/// 单栏页面的统一滚动容器：内容居中、限制最大宽度、底部留白。
class PageContent extends StatelessWidget {
  const PageContent({
    super.key,
    required this.children,
    this.maxWidth = 720,
    this.spacing = 16,
  });

  final List<Widget> children;
  final double maxWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width <= 600;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 16,
        compact ? 8 : 16,
        compact ? 16 : 24,
        28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: spacing),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
