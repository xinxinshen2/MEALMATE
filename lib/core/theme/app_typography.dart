import 'package:flutter/material.dart';

/// Apple-inspired Typography System
/// Based on iOS Human Interface Guidelines (SF Pro specifications)
class AppTypography {
  AppTypography._();

  // ============================================
  // FONT FAMILY
  // ============================================
  static const String fontFamily = 'SF Pro Display';
  static const String fontFamilyText = 'SF Pro Text';
  
  // Use system font as fallback (which is SF Pro on iOS, Roboto on Android)
  static const List<String> fontFallback = ['-apple-system', 'BlinkMacSystemFont', 'Segoe UI', 'Roboto', 'sans-serif'];

  // ============================================
  // TYPE SCALE (Following iOS HIG)
  // ============================================
  
  /// Large Title - 34pt Bold
  /// Use for: Top-level screen titles
  static const TextStyle largeTitle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.37,
    height: 1.21,
  );

  /// Title 1 - 28pt Bold
  /// Use for: Section headers, important headings
  static const TextStyle title1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.36,
    height: 1.21,
  );

  /// Title 2 - 22pt Bold  
  /// Use for: Secondary headings
  static const TextStyle title2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.26,
    height: 1.27,
  );

  /// Title 3 - 20pt Semibold
  /// Use for: Card titles, list headers
  static const TextStyle title3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.45,
    height: 1.25,
  );

  /// Headline - 17pt Semibold
  /// Use for: Emphasized body text, labels
  static const TextStyle headline = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.43,
    height: 1.29,
  );

  /// Body - 17pt Regular
  /// Use for: Main content text
  static const TextStyle body = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.43,
    height: 1.29,
  );

  /// Callout - 16pt Regular
  /// Use for: Secondary content
  static const TextStyle callout = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.31,
    height: 1.31,
  );

  /// Subhead - 15pt Regular
  /// Use for: Subtitles, descriptions
  static const TextStyle subhead = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.23,
    height: 1.33,
  );

  /// Footnote - 13pt Regular
  /// Use for: Supporting text
  static const TextStyle footnote = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.08,
    height: 1.38,
  );

  /// Caption 1 - 12pt Regular
  /// Use for: Timestamps, metadata
  static const TextStyle caption1 = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.33,
  );

  /// Caption 2 - 11pt Regular
  /// Use for: Smallest text labels
  static const TextStyle caption2 = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.07,
    height: 1.18,
  );

  // ============================================
  // NUMERIC DISPLAY STYLES
  // ============================================
  
  /// Stats Large - For primary numbers (calories remaining, etc)
  static const TextStyle statsLarge = TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    height: 1.0,
  );

  /// Stats Medium - For secondary numbers
  static const TextStyle statsMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.14,
  );

  /// Stats Small - For compact numeric displays
  static const TextStyle statsSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.2,
  );

  // ============================================
  // LEGACY ALIASES (For backward compatibility)
  // ============================================
  static const TextStyle headline1 = largeTitle;
  static const TextStyle headline2 = title1;
  static const TextStyle headline3 = title2;
  static const TextStyle headline4 = title3;
  static const TextStyle subtitle1 = headline;
  static const TextStyle subtitle2 = callout;
  static const TextStyle body1 = body;
  static const TextStyle body2 = subhead;
  static const TextStyle caption = caption1;
  static const TextStyle overline = caption2;
  static const TextStyle button = headline;

  // ============================================
  // HELPER METHODS
  // ============================================
  
  /// Apply a color to a text style
  static TextStyle withColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }

  /// Make a text style bold
  static TextStyle bold(TextStyle style) {
    return style.copyWith(fontWeight: FontWeight.w700);
  }

  /// Make a text style semibold
  static TextStyle semibold(TextStyle style) {
    return style.copyWith(fontWeight: FontWeight.w600);
  }

  /// Make a text style medium
  static TextStyle medium(TextStyle style) {
    return style.copyWith(fontWeight: FontWeight.w500);
  }
}
