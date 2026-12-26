import 'package:flutter/material.dart';

/// Exact Feathered palette faithfully migrated from Kotlin `Color.kt` and `Theme.kt`.
/// Supports both DarkFeatheredColors (default) and LightFeatheredColors.
@immutable
class FeatheredColors extends ThemeExtension<FeatheredColors> {
  final bool isLight;

  // Header
  final Color headerBg;
  final Color headerBgEnd;
  final Color headerText;
  final Color headerSubtext;
  final Color headerIconBg;
  final Color headerIconBgActive;
  final Color headerIconBorder;
  final Color headerIconTint;
  final Color headerDivider;
  final Color headerBadgeBorder;

  // Surfaces
  final Color bgScreen;
  final Color bgSurface;
  final Color bgCard;
  final Color bgCardElevated;
  final Color bgCardDeep;
  final Color bgInput;
  final Color bgChip;
  final Color bgBlueTint;

  // Borders
  final Color border;
  final Color borderStrong;
  final Color sectionDivider;

  // Typography colors
  final Color textPrimary;
  final Color textBody;
  final Color textSecondary;
  final Color textMuted;

  // Accents & semantic
  final Color primaryBlue;
  final Color primaryBlueHover;
  final Color accentBlue;
  final Color verifiedBlue;
  final Color brandOrange;
  final Color brandAmber;
  final Color likeRed;
  final Color shareGreen;
  final Color successText;
  final Color dangerBg;
  final Color dangerText;
  final Color scrim;

  // Navigation & avatar
  final Color navBg;
  final Color navBorder;
  final Color navActive;
  final Color navInactive;
  final Color navPostBorder;
  final Color avatarBorder;

  const FeatheredColors({
    required this.isLight,
    required this.headerBg,
    required this.headerBgEnd,
    required this.headerText,
    required this.headerSubtext,
    required this.headerIconBg,
    required this.headerIconBgActive,
    required this.headerIconBorder,
    required this.headerIconTint,
    required this.headerDivider,
    required this.headerBadgeBorder,
    required this.bgScreen,
    required this.bgSurface,
    required this.bgCard,
    required this.bgCardElevated,
    required this.bgCardDeep,
    required this.bgInput,
    required this.bgChip,
    required this.bgBlueTint,
    required this.border,
    required this.borderStrong,
    required this.sectionDivider,
    required this.textPrimary,
    required this.textBody,
    required this.textSecondary,
    required this.textMuted,
    required this.primaryBlue,
    required this.primaryBlueHover,
    required this.accentBlue,
    required this.verifiedBlue,
    required this.brandOrange,
    required this.brandAmber,
    required this.likeRed,
    required this.shareGreen,
    required this.successText,
    required this.dangerBg,
    required this.dangerText,
    required this.scrim,
    required this.navBg,
    required this.navBorder,
    required this.navActive,
    required this.navInactive,
    required this.navPostBorder,
    required this.avatarBorder,
  });

  static const FeatheredColors dark = FeatheredColors(
    isLight: false,
    headerBg: Color(0xFF0B1120),
    headerBgEnd: Color(0xFF0B1120),
    headerText: Color(0xFFFFFFFF),
    headerSubtext: Color(0xFF94A3B8),
    headerIconBg: Color(0xFF131D33),
    headerIconBgActive: Color(0xFF1E2D4A),
    headerIconBorder: Color(0xFF1E293B),
    headerIconTint: Color(0xFFE2E8F0),
    headerDivider: Color(0xFF1E293B),
    headerBadgeBorder: Color(0xFF0B1120),
    bgScreen: Color(0xFF050B18),
    bgSurface: Color(0xFF0B1120),
    bgCard: Color(0xFF0F172A),
    bgCardElevated: Color(0xFF162137),
    bgCardDeep: Color(0xFF131D33),
    bgInput: Color(0xFF1E293B),
    bgChip: Color(0xFF1E293B),
    bgBlueTint: Color(0x291877F2),
    border: Color(0xFF1E293B),
    borderStrong: Color(0xFF334155),
    sectionDivider: Color(0xFF1E293B),
    textPrimary: Color(0xFFF8FAFC),
    textBody: Color(0xFFE4E6EB),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
    primaryBlue: Color(0xFF1877F2),
    primaryBlueHover: Color(0xFF166FE5),
    accentBlue: Color(0xFF38BDF8),
    verifiedBlue: Color(0xFF38BDF8),
    brandOrange: Color(0xFFF97316),
    brandAmber: Color(0xFFF59E0B),
    likeRed: Color(0xFFEF4444),
    shareGreen: Color(0xFF10B981),
    successText: Color(0xFF10B981),
    dangerBg: Color(0x4D7F1D1D),
    dangerText: Color(0xFFF87171),
    scrim: Color(0x73000000),
    navBg: Color(0xFF0B1120),
    navBorder: Color(0xFF1E293B),
    navActive: Color(0xFF1877F2),
    navInactive: Color(0xFF94A3B8),
    navPostBorder: Color(0xFF050B18),
    avatarBorder: Color(0xFF334155),
  );

  static const FeatheredColors light = FeatheredColors(
    isLight: true,
    headerBg: Color(0xFF1877F2),
    headerBgEnd: Color(0xFF1464D0),
    headerText: Color(0xFFFFFFFF),
    headerSubtext: Color(0xFFE7F3FF),
    headerIconBg: Color(0x2EFFFFFF),
    headerIconBgActive: Color(0x4DFFFFFF),
    headerIconBorder: Color(0x3DFFFFFF),
    headerIconTint: Color(0xFFFFFFFF),
    headerDivider: Color(0xFF135EC4),
    headerBadgeBorder: Color(0xFF1877F2),
    bgScreen: Color(0xFFF0F2F5),
    bgSurface: Color(0xFFFFFFFF),
    bgCard: Color(0xFFFFFFFF),
    bgCardElevated: Color(0xFFF4F7FB),
    bgCardDeep: Color(0xFFEAF1FA),
    bgInput: Color(0xFFF0F2F5),
    bgChip: Color(0xFFE4E8EF),
    bgBlueTint: Color(0xFFE7F3FF),
    border: Color(0xFFE4E6EB),
    borderStrong: Color(0xFFCBD5E1),
    sectionDivider: Color(0xFFDFE3EA),
    textPrimary: Color(0xFF050505),
    textBody: Color(0xFF1C1E21),
    textSecondary: Color(0xFF5F6672),
    textMuted: Color(0xFF8A8D91),
    primaryBlue: Color(0xFF1877F2),
    primaryBlueHover: Color(0xFF166FE5),
    accentBlue: Color(0xFF38BDF8),
    verifiedBlue: Color(0xFF1877F2),
    brandOrange: Color(0xFFF97316),
    brandAmber: Color(0xFFF59E0B),
    likeRed: Color(0xFFEF4444),
    shareGreen: Color(0xFF10B981),
    successText: Color(0xFF059669),
    dangerBg: Color(0xFFFEE2E2),
    dangerText: Color(0xFFDC2626),
    scrim: Color(0x55000000),
    navBg: Color(0xFFFFFFFF),
    navBorder: Color(0xFFE4E6EB),
    navActive: Color(0xFF1877F2),
    navInactive: Color(0xFF65676B),
    navPostBorder: Color(0xFFFFFFFF),
    avatarBorder: Color(0xFFD0D7E2),
  );

  // Signature Your Space menu overlay palette from Kotlin MenuOverlay.kt
  static const Color spaceBgTop = Color(0xFF060B18);
  static const Color spaceBgMid = Color(0xFF081022);
  static const Color spaceBgBottom = Color(0xFF050A15);
  static const Color spaceAmbientGlow = Color(0xFF1945A8);
  static const Color spaceAccentBlue = Color(0xFF1B74F5);
  static const Color spaceAccentBlueBright = Color(0xFF2B86FF);
  static const Color spaceAccentBlueDeep = Color(0xFF1252C8);
  static const Color spaceProfileStart = Color(0xFF0A1734);
  static const Color spaceProfileMid = Color(0xFF0F2D6B);
  static const Color spaceProfileEnd = Color(0xFF174DB8);
  static const Color spaceProfileBorder = Color(0xFF2B60C2);
  static const Color spaceLogoutStart = Color(0xFF2F121B);
  static const Color spaceLogoutMid = Color(0xFF3F1622);
  static const Color spaceLogoutBorder = Color(0xFF8F2436);
  static const Color spaceLogoutText = Color(0xFFF87171);

  static const Color badgeRed = Color(0xFFE41E3F);

  Color get postActionPillBg =>
      isLight ? const Color(0xFFF0F2F5) : const Color(0xB81E293B);

  @override
  FeatheredColors copyWith({bool? isLight}) => this;

  @override
  FeatheredColors lerp(ThemeExtension<FeatheredColors>? other, double t) {
    if (other is! FeatheredColors) return this;
    return t < 0.5 ? this : other;
  }
}

extension FeatheredThemeContext on BuildContext {
  FeatheredColors get appColors =>
      Theme.of(this).extension<FeatheredColors>() ?? FeatheredColors.dark;
}
