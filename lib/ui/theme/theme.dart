import 'package:flutter/material.dart';

import '../../enum/app_color_style.dart';
import '../surface.dart';
import 'color.dart';
import 'shape.dart';
import 'typography.dart';

/// 组装浅色 / 深色主题。
///
/// 视觉规则见 `docs/ui.md`：四档表面、超椭圆、`AppTextStyle`，结构色为中性，
/// 只有主色与状态色带彩度。
ThemeData buildTheme({
  required Brightness brightness,
  Color seed = kSeedBlue,
  AppColorStyle colorStyle = AppColorStyle.vivid,
  bool pureBlack = false,
}) {
  final scheme = buildColorScheme(
    brightness: brightness,
    seed: seed,
    style: colorStyle,
    pureBlack: pureBlack,
  );
  final outline = scheme.outlineVariant;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: <ThemeExtension<dynamic>>[
      AppPalette.forBrightness(brightness),
    ],
    scaffoldBackgroundColor: scheme.surfaceOf(SurfaceLevel.page),
    splashFactory: InkRipple.splashFactory,
    textTheme: buildTextTheme(),
    dividerColor: scheme.divider,
    cardTheme: CardThemeData(
      color: scheme.surfaceOf(SurfaceLevel.card),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: AppShape.radius(CardCorner.desktop),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceOf(SurfaceLevel.card),
      surfaceTintColor: Colors.transparent,
      shape: AppShape.radius(AppCorner.alert),
      titleTextStyle: AppTextStyle.headline.copyWith(color: scheme.onSurface),
      contentTextStyle:
          AppTextStyle.subheadline.copyWith(color: scheme.onSurfaceVariant),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: AppTextStyle.subheadline.copyWith(
        color: scheme.onSurfaceVariant.withValues(alpha: .55),
      ),
      labelStyle:
          AppTextStyle.subheadline.copyWith(color: scheme.onSurfaceVariant),
      border: AppShape.input(color: outline),
      enabledBorder: AppShape.input(color: outline),
      disabledBorder: AppShape.input(color: outline.withValues(alpha: .5)),
      focusedBorder: AppShape.input(color: scheme.primary, width: 2),
      errorBorder: AppShape.input(color: scheme.error),
      focusedErrorBorder: AppShape.input(color: scheme.error, width: 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: AppShape.pill,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        textStyle: AppTextStyle.subheadline.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: AppShape.pill,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        side: BorderSide(color: scheme.divider),
        textStyle: AppTextStyle.subheadline.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: AppShape.pill,
        textStyle: AppTextStyle.subheadline.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? scheme.onPrimary
            : scheme.onSurfaceVariant,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? scheme.primary
            : scheme.surfaceContainerHighest,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.surfaceOf(SurfaceLevel.block),
      contentTextStyle:
          AppTextStyle.subheadline.copyWith(color: scheme.onSurface),
      shape: AppShape.radius(AppCorner.md),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      backgroundColor: scheme.chromeSurface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.surfaceOf(SurfaceLevel.inset),
      labelTextStyle: WidgetStatePropertyAll<TextStyle>(
        AppTextStyle.caption1.copyWith(fontWeight: FontWeight.w500),
      ),
    ),
  );
}
