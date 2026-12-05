import 'package:flutter/material.dart';

/// The whole visual system: one dark surface, one ink, one accent.
abstract final class Palette {
  static const background = Color(0xFF050505);
  static const surface = Color(0xFF0A0A09);
  static const ink = Color(0xFFEDEDE3);
  static const muted = Color(0xFF8C8C83);
  static const faint = Color(0xFF4C4C47);
  static const line = Color(0xFF1E1E1B);
  static const accent = Color(0xFFC8FF3D);
  static const accentDim = Color(0xFF5A7318);

  static const sceneBackground = 0x050505;
  static const sceneInk = 0xEDEDE3;
  static const sceneAccent = 0xC8FF3D;
  static const sceneLine = 0x25251F;
}

abstract final class Type {
  /// Locally bundled arrow glyphs. Keeping this in the fallback chain stops
  /// CanvasKit from requesting a symbols font from Google Fonts at runtime.
  static const _fallback = <String>['PortfolioSymbols'];

  static TextStyle display({
    double size = 64,
    FontWeight weight = FontWeight.w700,
    Color color = Palette.ink,
    double height = 0.98,
    double tracking = -0.035,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: _fallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: size * tracking,
    );
  }

  static TextStyle body({
    double size = 15,
    Color color = Palette.muted,
    double height = 1.55,
    FontWeight weight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: _fallback,
      fontSize: size,
      color: color,
      height: height,
      fontWeight: weight,
      letterSpacing: 0.1,
    );
  }

  static TextStyle label({
    double size = 10,
    Color color = Palette.muted,
    FontWeight weight = FontWeight.w600,
    double tracking = 2.2,
  }) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontFamilyFallback: _fallback,
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: tracking,
      height: 1.2,
    );
  }

  static TextStyle mono({
    double size = 11,
    Color color = Palette.muted,
    FontWeight weight = FontWeight.w500,
    double tracking = 1.4,
  }) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontFamilyFallback: _fallback,
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: tracking,
      height: 1.3,
    );
  }
}

abstract final class Metrics {
  static const maxContentWidth = 1180.0;
  static const navHeight = 68.0;
  static const gutter = 32.0;
}
