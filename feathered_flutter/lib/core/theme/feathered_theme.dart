import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'feathered_colors.dart';
import 'feathered_typography.dart';

class FeatheredTheme {
  FeatheredTheme._();

  static ThemeData build({required bool isLight}) {
    final c = isLight ? FeatheredColors.light : FeatheredColors.dark;
    final brightness = isLight ? Brightness.light : Brightness.dark;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.primaryBlue,
      onPrimary: Colors.white,
      secondary: c.accentBlue,
      onSecondary: Colors.white,
      error: c.likeRed,
      onError: Colors.white,
      surface: c.bgSurface,
      onSurface: c.textPrimary,
      surfaceContainerHighest: c.bgCardElevated,
      outline: c.border,
      outlineVariant: c.borderStrong,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: FeatheredTypography.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.bgScreen,
      canvasColor: c.bgScreen,
      dividerColor: c.border,
      cardColor: c.bgCard,
      splashColor: c.primaryBlue.withValues(alpha: 0.10),
      highlightColor: c.primaryBlue.withValues(alpha: 0.06),
      textTheme: FeatheredTypography.buildTextTheme(c.textPrimary, c.textSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: c.headerBg,
        foregroundColor: c.headerText,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bgSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.bgCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.bgInput,
        hintStyle: TextStyle(
          fontFamily: FeatheredTypography.fontFamily,
          color: c.textMuted,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.primaryBlue, width: 1.5),
        ),
      ),
      extensions: [c],
    );
  }
}
