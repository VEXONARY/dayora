/// Spacing and touch-target tokens for consistent layout.
/// Touch targets follow Material guidance (minimum 48dp).
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Minimum interactive touch target size (dp).
  static const double minTouchTarget = 48;

  /// Default page horizontal padding.
  static const double pagePadding = 16;

  /// Max content width for wide layouts (keeps mobile-first readable).
  static const double maxContentWidth = 720;
}
