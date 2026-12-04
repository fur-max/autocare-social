import 'package:flutter/animation.dart';

/// Spacing scale (4-pt grid). Every padding/gap in the app uses one of these.
abstract final class Space {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  /// Horizontal page gutter.
  static const double gutter = 20;
}

/// Only three corner radii exist in the design language.
abstract final class Radii {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
}

/// Motion tokens. Animations are short and decelerating; see [Motion.of] for reduced motion.
abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration medium = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration count = Duration(milliseconds: 700);
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
}
