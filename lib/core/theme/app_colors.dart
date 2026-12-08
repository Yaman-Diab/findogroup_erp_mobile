import 'package:flutter/material.dart';

/// Status tones used by pills, dots and callouts (DESIGN_SYSTEM.md §2.7).
///
/// The API never sends colours; a record's stage index is mapped to a tone
/// on the client (DESIGN_SYSTEM.md §4), then to a colour through
/// [AppColors.toneColor].
enum StatusTone { ok, warn, bad, info, violet, gray, ember }

/// Semantic colour tokens extracted from the web client's `app.css`
/// (DESIGN_SYSTEM.md §2–§3). Values are exact. There is no "info" blue and
/// no per-module colour — do not add them.
///
/// Read through `context.colors`; no hex literals outside this file.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.backgroundAlt,
    required this.surface,
    required this.surfaceSoft,
    required this.surfaceSunken,
    required this.surfacePressed,
    required this.glass,
    required this.glassBorder,
    required this.divider,
    required this.dividerStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textHeading,
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.infoSoft,
    required this.onAccent,
    required this.inverseSurface,
    required this.inverseSurfaceAlt,
    required this.onInverseSurface,
    required this.onInverseSurfaceMuted,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.violet,
    required this.violetSoft,
    required this.toneGray,
    required this.attendanceAbsent,
    required this.focusRing,
    required this.scrim,
    required this.primaryButtonStart,
    required this.primaryButtonEnd,
    required this.onPrimaryButton,
    required this.primaryButtonBorder,
    required this.primaryButtonPressed,
    required this.dangerButtonBorder,
    required this.pillBorder,
    required this.pageBlobPeach,
    required this.pageBlobBlue,
    required this.pageBlobSand,
  });

  final Color background;
  final Color backgroundAlt;
  final Color surface;
  final Color surfaceSoft;
  final Color surfaceSunken;
  final Color surfacePressed;
  final Color glass;
  final Color glassBorder;
  final Color divider;
  final Color dividerStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textHeading;
  final Color accent;
  final Color accentStrong;
  final Color accentSoft;
  final Color infoSoft;
  final Color onAccent;
  final Color inverseSurface;
  final Color inverseSurfaceAlt;
  final Color onInverseSurface;
  final Color onInverseSurfaceMuted;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color violet;
  final Color violetSoft;
  final Color toneGray;
  final Color attendanceAbsent;
  final Color focusRing;
  final Color scrim;
  final Color primaryButtonStart;
  final Color primaryButtonEnd;
  final Color onPrimaryButton;
  final Color primaryButtonBorder;
  final Color primaryButtonPressed;
  final Color dangerButtonBorder;
  final Color pillBorder;

  /// Page background glow colours (`--page-bg` radial layers, §2.9). The
  /// base is [background]; blobs sit bottom-start, bottom-end and top-start.
  final Color pageBlobPeach;
  final Color pageBlobBlue;
  final Color pageBlobSand;

  /// Link and "info" colour — identical to [accentStrong] on the web.
  Color get link => accentStrong;
  Color get info => accentStrong;

  /// Foreground colour of a status pill (text + leading dot).
  Color toneColor(StatusTone tone) => switch (tone) {
        StatusTone.ok => success,
        StatusTone.warn => warning,
        StatusTone.bad => danger,
        StatusTone.info => info,
        StatusTone.violet => violet,
        StatusTone.gray => toneGray,
        StatusTone.ember => accentStrong,
      };

  /// Soft tint that matches [toneColor] (for filled uses).
  Color toneSoftColor(StatusTone tone) => switch (tone) {
        StatusTone.ok => successSoft,
        StatusTone.warn => warningSoft,
        StatusTone.bad => dangerSoft,
        StatusTone.info => infoSoft,
        StatusTone.violet => violetSoft,
        StatusTone.gray => surfaceSunken,
        StatusTone.ember => accentSoft,
      };

  /// Primary button fill (145° on the web, top-start → bottom-end).
  LinearGradient get primaryButtonGradient => LinearGradient(
        begin: const Alignment(-0.574, -0.819),
        end: const Alignment(0.574, 0.819),
        colors: [primaryButtonStart, primaryButtonEnd],
      );

  static const AppColors light = AppColors(
    background: Color(0xFFE6E5E4),
    backgroundAlt: Color(0xFFE7E5E3),
    surface: Color(0xFFFAF9F8),
    surfaceSoft: Color(0x5CFFFFFF),
    surfaceSunken: Color(0x1459717C),
    surfacePressed: Color(0x9CFFFFFF),
    glass: Color(0x40FFFFFF),
    glassBorder: Color(0xB8FFFFFF),
    divider: Color(0x208796A3),
    dividerStrong: Color(0x478796A3),
    textPrimary: Color(0xFF25343B),
    textSecondary: Color(0xFF3A4950),
    textMuted: Color(0xFF575C60),
    textHeading: Color(0xFF123B53),
    accent: Color(0xFFED795F),
    accentStrong: Color(0xFFA84731),
    accentSoft: Color(0x1FED795F),
    infoSoft: Color(0x1AA84731),
    onAccent: Color(0xFFFFFFFF),
    inverseSurface: Color(0xFF123B53),
    inverseSurfaceAlt: Color(0xFF1A4A66),
    onInverseSurface: Color(0xFFEEF4F6),
    onInverseSurfaceMuted: Color(0xFFBDCBD1),
    success: Color(0xFF08725C),
    successSoft: Color(0x1708725C),
    warning: Color(0xFF855006),
    warningSoft: Color(0x17855006),
    danger: Color(0xFFA13D39),
    dangerSoft: Color(0x17A13D39),
    violet: Color(0xFF6445A0),
    violetSoft: Color(0x176445A0),
    toneGray: Color(0xFF53667F),
    attendanceAbsent: Color(0xFF1C262B),
    focusRing: Color(0xFFA84731),
    scrim: Color(0x36243E4D),
    primaryButtonStart: Color(0xFFB65B43),
    primaryButtonEnd: Color(0xFF913C29),
    onPrimaryButton: Color(0xFFFFFFFF),
    primaryButtonBorder: Color(0xFFCA8067),
    primaryButtonPressed: Color(0xFF963E2A),
    dangerButtonBorder: Color(0x2EBD5944),
    pillBorder: Color(0x2583939B),
    pageBlobPeach: Color(0x85EE9C7D),
    pageBlobBlue: Color(0x52426883),
    pageBlobSand: Color(0x60E8D2BB),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF152832),
    backgroundAlt: Color(0xFF172C35),
    surface: Color(0xFF213741),
    surfaceSoft: Color(0x0AFFFFFF),
    surfaceSunken: Color(0x12FFFFFF),
    surfacePressed: Color(0x12FFFFFF),
    glass: Color(0x66213B48),
    glassBorder: Color(0x39B1CBD0),
    divider: Color(0x24B1CBD0),
    dividerStrong: Color(0x4DB1CBD0),
    textPrimary: Color(0xFFEEF4F6),
    textSecondary: Color(0xFFD3DEE2),
    textMuted: Color(0xFFBDCBD1),
    textHeading: Color(0xFFE5F0F4),
    accent: Color(0xFFF08A70),
    accentStrong: Color(0xFFFFB19B),
    accentSoft: Color(0x24F08A70),
    infoSoft: Color(0x1FFFB19B),
    onAccent: Color(0xFF152C39),
    inverseSurface: Color(0xFFE5F0F4),
    inverseSurfaceAlt: Color(0xFFCFE0E6),
    onInverseSurface: Color(0xFF152C39),
    onInverseSurfaceMuted: Color(0xFF4B5F68),
    success: Color(0xFF6ADDB6),
    successSoft: Color(0x1F6ADDB6),
    warning: Color(0xFFF8C479),
    warningSoft: Color(0x1FF8C479),
    danger: Color(0xFFFFAAA3),
    dangerSoft: Color(0x1FFFAAA3),
    violet: Color(0xFFC8B2FF),
    violetSoft: Color(0x1FC8B2FF),
    toneGray: Color(0xFFB0BED1),
    attendanceAbsent: Color(0xFF070C0F),
    focusRing: Color(0xFFFFB19B),
    scrim: Color(0x36243E4D),
    primaryButtonStart: Color(0xFFFFC0A9),
    primaryButtonEnd: Color(0xFFEF9274),
    onPrimaryButton: Color(0xFF152C39),
    primaryButtonBorder: Color(0xFFCA8067),
    primaryButtonPressed: Color(0xFFF6A58A),
    dangerButtonBorder: Color(0x2EBD5944),
    pillBorder: Color(0x2583939B),
    pageBlobPeach: Color(0x449C5B3C),
    pageBlobBlue: Color(0x593A7A96),
    pageBlobSand: Color(0x00000000),
  );

  @override
  AppColors copyWith() => this;

  /// Theme switches are instantaneous (no cross-fade between the two fixed
  /// palettes), so interpolation snaps at the midpoint.
  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return t < 0.5 ? this : other;
  }
}
