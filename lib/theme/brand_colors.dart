import 'package:flutter/material.dart';

/// Shared VANDERY tokens. [AppTheme] and map chrome both read these.
///
/// 60–30–10 test palette: main [cream] `#F3E9D5`, secondary [forest]
/// `#1E3B2F`, accent [accent] `#FF3EA5`. Sage, shell fill, neutral, beige,
/// bark and error stay as they were.
///
/// Forbidden in UI: gold `#D4A017`, moss `#2D6A4F`, old forest `#1B4332`,
/// old bark `#3D2914`, old cream `#F7F3E9`.
abstract final class BrandColors {
  static const forest = Color(0xFF1E3B2F);
  static const sage = Color(0xFF9C9A7B);
  static const cream = Color(0xFFF3E9D5);

  /// 10% hot pink. Primary filled CTAs, the marked word in a hero H1,
  /// small badges and counters. Map ink stays [forest]; see
  /// `MapOverlayColors.accent`.
  static const accent = Color(0xFFFF3EA5);

  /// Fill for the floating bottom nav and inset catalog welcome header.
  /// Greeting, search, and filter chips share this bar with the nav.
  static const shellFill = Color(0xFF7D8B6A);

  /// Cream at 22% — selected nav pill, header round-button fill, and
  /// unselected chips on [shellFill].
  static Color get creamPill => cream.withValues(alpha: 0.22);

  /// Nav elevation tint (forest at 13%, within the 12–14% spec).
  static Color get shellShadow => forest.withValues(alpha: 0.13);
  static const neutral = Color(0xFFFAF8F2);
  static const beige = Color(0xFFD8CDB8);
  static const bark = Color(0xFF756653);

  static const onPrimary = cream;
  static const ink = forest;
  static const onCream = forest;
  static const muted = bark;
  static const success = forest;
  static const warning = sage;

  /// Material 3 system error. Never outdoor orange.
  static const error = Color(0xFFBA1A1A);

  /// Cream at ~94% opacity for catalog search on [shellFill], overlay
  /// chrome, and unverified POI disks.
  static const creamFill = Color(0xF0F3E9D5);
  static const creamRgba94 = 'rgba(243, 233, 213, 0.94)';

  static const forestHex = '#1E3B2F';
  static const sageHex = '#9C9A7B';
  static const shellFillHex = '#7D8B6A';
  static const barkHex = '#756653';
  static const creamHex = '#F3E9D5';
  static const accentHex = '#FF3EA5';

  /// Verified map-pin disk. Sage, with the category bevel on top.
  static const verifiedFill = sage;
  static const verifiedDiskHex = sageHex;
  static const verified = verifiedFill;
}

/// Historical name used by map widgets. Same object as [BrandColors].
typedef MapPalette = BrandColors;
