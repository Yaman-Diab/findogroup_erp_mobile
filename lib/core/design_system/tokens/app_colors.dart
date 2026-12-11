import 'package:flutter/material.dart';

@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    this.ink = inkValue,
    this.heading = navy,
    this.muted = mutedValue,
    this.accent = ember,
    this.accentStrong = emberStrong,
    this.canvasColor = canvas,
  });

  static const paper = Color(0xFFE6E5E4);
  static const canvas = Color(0xFFE7E5E3);
  static const surface = Color(0xFFFAF9F8);
  static const inkValue = Color(0xFF25343B);
  static const ink2 = Color(0xFF3A4950);
  static const mutedValue = Color(0xFF575C60);
  static const navy = Color(0xFF123B53);
  static const navy2 = Color(0xFF1A4A66);
  static const navyInk = Color(0xFFEEF4F6);
  static const navyMuted = Color(0xFFBDCBD1);
  static const slate = Color(0xFF53667F);
  static const ember = Color(0xFFED795F);
  static const emberStrong = Color(0xFFA84731);
  static const emberSoft = Color(0x1FED795F);
  static const harborSoft = Color(0x1AA84731);
  static const ok = Color(0xFF08725C);
  static const okSoft = Color(0x1708725C);
  static const warn = Color(0xFF855006);
  static const warnSoft = Color(0x17855006);
  static const bad = Color(0xFFA13D39);
  static const badSoft = Color(0x17A13D39);
  static const violet = Color(0xFF6445A0);
  static const violetSoft = Color(0x176445A0);
  static const ptBlack = Color(0xFF1C262B);
  static const surface2 = Color(0x5CFFFFFF);
  static const surface3 = Color(0x1459717C);
  static const hover = Color(0x9CFFFFFF);
  static const chip = Color(0xCFFFFFFF);
  static const glass = Color(0x40FFFFFF);
  static const rim = Color(0xB8FFFFFF);
  static const line = Color(0x208796A3);
  static const lineStrong = Color(0x478796A3);
  static const backdrop = Color(0x36243E4D);
  static const highlight = Color(0x99FFFFFF);
  static const transparent = Color(0x00000000);

  static const sheet = surface;
  static const graySoft = surface2;
  static const harbor = emberStrong;
  static const ring = emberStrong;
  static const onAccent = Color(0xFFFFFFFF);
  static const tileBlue = Color(0xFFDCE6EB);
  static const tilePink = Color(0xFFF8DBD3);
  static const tileOlive = Color(0xFFE4E5DB);

  // On the navy hero surface.
  static const heroChip = Color(0x26FFFFFF);
  static const heroOutline = Color(0x66FFFFFF);
  static const heroStripe = Color(0x0DFFFFFF);

  final Color ink;
  final Color heading;
  final Color muted;
  final Color accent;
  final Color accentStrong;
  final Color canvasColor;

  @override
  AppColors copyWith({
    Color? ink,
    Color? heading,
    Color? muted,
    Color? accent,
    Color? accentStrong,
    Color? canvasColor,
  }) {
    return AppColors(
      ink: ink ?? this.ink,
      heading: heading ?? this.heading,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentStrong: accentStrong ?? this.accentStrong,
      canvasColor: canvasColor ?? this.canvasColor,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      ink: Color.lerp(ink, other.ink, t)!,
      heading: Color.lerp(heading, other.heading, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t)!,
      canvasColor: Color.lerp(canvasColor, other.canvasColor, t)!,
    );
  }
}
