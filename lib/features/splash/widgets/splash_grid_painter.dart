import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class SplashGridPainter extends CustomPainter {
  const SplashGridPainter({this.isDark = true});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final lineColor = isDark ? AppColors.darkDivider : AppColors.lightBorder;
    final paint = Paint()
      ..color = lineColor.withValues(alpha: isDark ? 0.45 : 0.35)
      ..strokeWidth = 1;

    const step = 32.0;

    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant SplashGridPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
