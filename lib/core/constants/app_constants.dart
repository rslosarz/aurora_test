import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const Duration backgroundTransitionDuration = Duration(milliseconds: 600);
  static const Duration imageFadeInDuration = Duration(milliseconds: 400);
  static const Duration imageFadeOutDuration = Duration(milliseconds: 200);
  static const Duration shimmerAnimationDuration = Duration(milliseconds: 1500);
  static const Duration imageLoadErrorRetryDelay = Duration(milliseconds: 500);
  static const Duration retryFlagResetDelay = Duration(seconds: 2);

  static const int maxSameImageRetries = 5;

  static const double minTouchTargetSize = 48.0;
  static const double imageBorderRadius = 12.0;
  static const double buttonHorizontalPadding = 32.0;
  static const double buttonVerticalPadding = 16.0;
  static const double buttonFontSize = 18.0;
  static const double pagePadding = 24.0;
  static const double spacingBetweenImageAndButton = 32.0;
  static const double errorIconSize = 64.0;
  static const double spacingAfterErrorIcon = 24.0;
  static const double spacingAfterErrorTitle = 8.0;
  static const double spacingAfterErrorMessage = 24.0;

  static const double shadowBlurRadius = 20.0;
  static const double shadowSpreadRadius = 5.0;
  static const double shadowOpacity = 0.2;

  static const double shimmerColorOpacity = 0.4;
  static const double shimmerOverlayOpacity = 0.35;

  static const Color shimmerBaseColorLight = Color(0xFFE0E0E0);
  static const Color shimmerBaseColorDark = Color(0xFF424242);
  static const Color shimmerSweepColor = Colors.white;
  static const Color fallbackColor = Color(0xFFE0E0E0);
}
