import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppShadows {
  const AppShadows._();

  /// Item cards, image cards elevation
  static const BoxShadow card = BoxShadow(
    color: Color(0x14000000),
    blurRadius: 16,
    offset: Offset(0, 2),
  );

  /// Floating action button glow
  static const BoxShadow floatingBtn = BoxShadow(
    color: Color(0x59FF385C),
    blurRadius: 20,
    offset: Offset(0, 4),
  );

  /// Bottom nav uses top border only — no shadow, defined as border in theme
  static const Border bottomNav = Border(
    top: BorderSide(color: AppColors.border, width: 1),
  );
}
