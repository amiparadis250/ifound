import 'package:flutter/material.dart';

class AppRadius {
  const AppRadius._();

  /// Item cards, image cards
  static const double card = 12;

  /// Buttons, inputs
  static const double button = 8;

  /// Text fields
  static const double input = 8;

  /// Bottom sheet top corners
  static const double bottomSheet = 24;

  /// Status chips (LOST, FOUND, etc.)
  static const double chip = 20;

  /// Circular avatars
  static const double avatar = 100;

  // Pre-built BorderRadius for convenience

  /// Card border radius
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(card));

  /// Button border radius
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(button));

  /// Input border radius
  static const BorderRadius inputRadius = BorderRadius.all(Radius.circular(input));

  /// Bottom sheet border radius (top only)
  static const BorderRadius bottomSheetRadius = BorderRadius.vertical(top: Radius.circular(bottomSheet));

  /// Chip border radius
  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(chip));
}
