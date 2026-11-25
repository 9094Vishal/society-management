import 'package:flutter/painting.dart';

/// Design tokens from the Foundations board on the design canvas.
/// Change values here, not in individual screens.
abstract final class AanganColors {
  static const brand = Color(0xFF0F5C55);
  static const brandTint = Color(0x1A0F5C55); // brand at 10%
  static const ink = Color(0xFF14211F);
  static const ink2 = Color(0xFF4A5856);
  static const ink3 = Color(0xFF66726F);
  static const background = Color(0xFFF5F7F6);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFDDE3E1);
  static const success = Color(0xFF1E7B46);
  static const warning = Color(0xFF8A5300);
  static const warningSurface = Color(0xFFFFF4E0);
  static const danger = Color(0xFFB3261E);
}

abstract final class AanganSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AanganRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
}

/// Minimum tap target. Guard screens use [guard] (NFR-18: 3 taps or fewer, large targets).
abstract final class AanganTouch {
  static const min = 48.0;
  static const guard = 64.0;
}
