/// 色彩风格：决定 `ColorScheme.fromSeed` 的变体与表面着色。
enum AppColorStyle {
  /// 默认：主色取 seed，表面近灰。
  vivid,

  /// 表面带一层 seed 色相的低彩度着色。
  tinted,

  /// Material 默认的柔化主色。
  soft,

  /// 全灰。
  monochrome,
}
