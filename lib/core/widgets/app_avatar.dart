import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Initials avatar. The tone comes from a stable hash of the name over the
/// fixed sequence harbor/ok/violet/warn (DESIGN_SYSTEM.md §2.7).
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  static const _tones = [
    StatusTone.info,
    StatusTone.ok,
    StatusTone.violet,
    StatusTone.warn,
  ];

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = String.fromCharCode(parts.first.runes.first);
    if (parts.length == 1) return first.toUpperCase();
    final second = String.fromCharCode(parts[1].runes.first);
    return (first + second).toUpperCase();
  }

  static StatusTone toneFor(String name) {
    var hash = 0;
    for (final unit in name.codeUnits) {
      hash = (hash + unit) % 4;
    }
    return _tones[hash];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = toneFor(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.toneSoftColor(tone),
        shape: BoxShape.circle,
        border: Border.all(color: c.glassBorder, width: 1.5),
      ),
      child: Text(
        initials(name),
        style: context.text.label.copyWith(
          color: c.toneColor(tone),
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}
