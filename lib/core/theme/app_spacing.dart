import 'package:flutter/material.dart';

/// Apple-inspired spacing system based on 8pt grid
class AppSpacing {
  AppSpacing._();

  // ============================================
  // BASE SPACING UNITS (8pt Grid)
  // ============================================
  static const double xs = 4.0;     // 0.5x
  static const double sm = 8.0;     // 1x
  static const double md = 16.0;    // 2x
  static const double lg = 24.0;    // 3x
  static const double xl = 32.0;    // 4x
  static const double xxl = 48.0;   // 6x
  static const double xxxl = 64.0;  // 8x

  // ============================================
  // SEMANTIC SPACING
  // ============================================
  
  /// Page horizontal padding
  static const double pageHorizontal = 16.0;
  
  /// Page horizontal padding for larger screens
  static const double pageHorizontalLarge = 20.0;
  
  /// Card internal padding
  static const double cardPadding = 16.0;
  
  /// Section spacing (between major sections)
  static const double sectionSpacing = 32.0;
  
  /// Item spacing (between list items)
  static const double itemSpacing = 12.0;
  
  /// Inline spacing (between inline elements)
  static const double inlineSpacing = 8.0;
  
  /// Touch target minimum size (iOS HIG)
  static const double touchTarget = 44.0;

  // ============================================
  // CORNER RADII
  // ============================================
  static const double radiusXs = 8.0;
  static const double radiusSm = 12.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0;

  // ============================================
  // EDGE INSETS PRESETS
  // ============================================
  
  /// Standard page padding
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pageHorizontal,
    vertical: md,
  );
  
  /// Card padding
  static const EdgeInsets cardInsets = EdgeInsets.all(cardPadding);
  
  /// List item padding
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
  
  /// Button padding
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );

  // ============================================
  // BORDER RADIUS PRESETS
  // ============================================
  static final BorderRadius borderRadiusXs = BorderRadius.circular(radiusXs);
  static final BorderRadius borderRadiusSm = BorderRadius.circular(radiusSm);
  static final BorderRadius borderRadiusMd = BorderRadius.circular(radiusMd);
  static final BorderRadius borderRadiusLg = BorderRadius.circular(radiusLg);
  static final BorderRadius borderRadiusXl = BorderRadius.circular(radiusXl);
  static final BorderRadius borderRadiusFull = BorderRadius.circular(radiusFull);

  // ============================================
  // RESPONSIVE HELPERS
  // ============================================
  
  /// Get horizontal padding based on screen width
  static double getHorizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 768) return pageHorizontalLarge;
    return pageHorizontal;
  }

  /// Get responsive spacing multiplier
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) return baseSpacing * 1.5;
    if (width >= 768) return baseSpacing * 1.25;
    return baseSpacing;
  }
}

