import 'package:bank_app/theme/app_colors.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:flutter/material.dart';

Color cardFill(BuildContext context) {
  final c = AppColorsScope.of(context);
  final dark = Theme.of(context).brightness == Brightness.dark;
  return Color.alphaBlend(
    (dark ? Colors.white : Colors.black).withValues(alpha: 0.05),
    c.surface,
  );
}

LinearGradient opaqueProductGradient(AppColors c) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    c.primary,
    Color.alphaBlend(Colors.black.withValues(alpha: 0.28), c.primary),
  ],
);
