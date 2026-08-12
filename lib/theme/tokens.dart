import 'package:flutter/material.dart';

/// Placeholder palette (DESIGN.md, Nightfall) as flat constants.
///
/// Deliberately minimal: the interface is expected to change completely, so
/// this exists only to keep colour choices out of widget code. When the real
/// design lands, this file is the only thing that has to change.
abstract final class Tokens {
  static const bg = Color(0xFF1E1B3E);
  static const surface = Color(0xFF332E64);
  static const border = Color(0xFF333056);

  static const locked = Color(0xFF6D6A8E);
  static const active = Color(0xFFF5C24E);
  static const reward = Color(0xFF5FD0A0);

  static const textHi = Color(0xFFECECF2);
  static const textLo = Color(0xFFAAA7C3);
  static const onActive = Color(0xFF181530);

  static ThemeData theme() {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.dark);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: base.colorScheme.copyWith(
        surface: bg,
        primary: active,
        onPrimary: onActive,
        secondary: reward,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        foregroundColor: textHi,
        elevation: 0,
      ),
    );
  }
}
