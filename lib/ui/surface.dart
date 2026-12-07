import 'package:flutter/material.dart';

/// 四档表面层级：靠明度差区分，不靠边框。
enum SurfaceLevel {
  /// 页面背景、sheet。
  page,

  /// 卡片、分组行、浅色浮动层。
  card,

  /// 卡片内的分段、tile、well。
  block,

  /// block 内的小标记、badge、track。
  inset,
}

extension SurfaceColors on ColorScheme {
  /// 当前亮度下某一层级的实际填充色。
  Color surfaceOf(SurfaceLevel level) {
    final dark = brightness == Brightness.dark;
    return switch (level) {
      SurfaceLevel.page => dark ? surface : surfaceContainer,
      SurfaceLevel.card => dark ? surfaceContainer : surfaceBright,
      SurfaceLevel.block => dark ? surfaceContainerHigh : surfaceContainer,
      SurfaceLevel.inset => surfaceContainerHighest,
    };
  }

  /// 侧栏 / 底部导航的填充色。
  Color get chromeSurface => brightness == Brightness.dark
      ? surfaceContainerLow
      : surfaceContainerHighest;

  /// 分隔线：`onSurface` 14%。
  Color get divider => onSurface.withValues(alpha: .14);
}
