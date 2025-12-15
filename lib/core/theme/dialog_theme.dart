import 'package:flutter/material.dart';
import 'package:mealmate/core/theme/app_spacing.dart';

/// Standardized dialog configuration
/// Based on meal reminder dialog as the reference
class AppDialogTheme {
  AppDialogTheme._();

  /// Standard dialog width (85% of screen width)
  static double getDialogWidth(BuildContext context) {
    return MediaQuery.of(context).size.width * 0.85;
  }

  /// Standard title padding
  static const EdgeInsets titlePadding = EdgeInsets.fromLTRB(24, 24, 24, 16);

  /// Standard content padding
  static const EdgeInsets contentPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 8);

  /// Standard actions padding
  static const EdgeInsets actionsPadding = EdgeInsets.fromLTRB(16, 8, 16, 16);

  /// Standard dialog shape
  static ShapeBorder get shape => RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusLg,
      );

  /// Helper method to create a standardized AlertDialog configuration
  static AlertDialog createStandardDialog({
    required BuildContext context,
    required Widget title,
    required Widget content,
    required List<Widget> actions,
    required Color backgroundColor,
    bool insetPadding = true,
  }) {
    return AlertDialog(
      backgroundColor: backgroundColor,
      shape: AppDialogTheme.shape,
      titlePadding: AppDialogTheme.titlePadding,
      contentPadding: AppDialogTheme.contentPadding,
      actionsPadding: AppDialogTheme.actionsPadding,
      insetPadding: insetPadding 
          ? const EdgeInsets.symmetric(horizontal: 40, vertical: 24)
          : EdgeInsets.zero,
      title: title,
      content: SizedBox(
        width: AppDialogTheme.getDialogWidth(context),
        child: content,
      ),
      actions: actions,
    );
  }
}

