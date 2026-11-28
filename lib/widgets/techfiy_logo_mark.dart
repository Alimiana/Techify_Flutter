import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

enum BrandLogoSize { sm, md, lg }

class BrandLogo extends StatelessWidget {
  final BrandLogoSize size;
  final bool inverted;
  final bool showText;

  const BrandLogo({
    super.key,
    this.size = BrandLogoSize.md,
    this.inverted = false,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    final double boxSize = size == BrandLogoSize.lg
        ? 56
        : size == BrandLogoSize.sm
        ? 36
        : 40;
    final double borderRadius = size == BrandLogoSize.lg ? 16 : 12;
    final double iconSize = size == BrandLogoSize.lg ? 32 : 20;
    final double fontSize = size == BrandLogoSize.lg
        ? 24
        : size == BrandLogoSize.sm
        ? 18
        : 20;

    final Color bgColor = inverted ? Colors.white : AppColors.primary;
    final Color fgColor = inverted ? AppColors.primary : Colors.white;
    final Color labelColor = inverted
        ? Colors.white
        : (Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkTextPrimary
              : AppColors.textPrimary);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: boxSize,
          height: boxSize,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF134E4A).withValues(alpha: 0.10),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: SizedBox(
              width: iconSize,
              height: iconSize,
              child: CustomPaint(painter: _TechifyMarkPainter(color: fgColor)),
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Text(
            'Techify',
            style: GoogleFonts.plusJakartaSans(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: labelColor,
            ),
          ),
        ],
      ],
    );
  }
}

class _TechifyMarkPainter extends CustomPainter {
  final Color color;

  _TechifyMarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / 32.0;
    final double scaleY = size.height / 32.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final paintMain = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Architectural T silhouette sesuai SVG asli BrandLogo.tsx
    final pathMain = Path()
      ..moveTo(5, 6.5)
      ..cubicTo(5, 5.67157, 5.67157, 5, 6.5, 5)
      ..lineTo(27, 5)
      ..lineTo(24.2, 10.2)
      ..lineTo(18.75, 10.2)
      ..lineTo(18.75, 25.2)
      ..cubicTo(18.75, 26.1941, 17.9441, 27, 16.95, 27)
      ..lineTo(13.5, 27)
      ..lineTo(13.5, 10.2)
      ..lineTo(5, 10.2)
      ..close();

    canvas.drawPath(pathMain, paintMain);

    final paintAccent = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    final pathAccent = Path()
      ..moveTo(19.8, 11.4)
      ..lineTo(24.4, 11.4)
      ..lineTo(20.8, 17.2)
      ..lineTo(19.8, 17.2)
      ..close();

    canvas.drawPath(pathAccent, paintAccent);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TechifyMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
