import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Vector illustration for the empty customers ledger state.
///
/// Mirrors the original `empty_icon.svg` (`204x194`) geometry and palette
/// identically across light/dark themes and RTL/LTR locales without needing
/// `flutter_svg`.
class CustomersEmptyIllustration extends StatelessWidget {
  const CustomersEmptyIllustration({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: const CustomPaint(painter: _CustomersEmptyIllustrationPainter()),
      ),
    );
  }
}

class _CustomersEmptyIllustrationPainter extends CustomPainter {
  const _CustomersEmptyIllustrationPainter();

  static const double _viewBoxWidth = 204.0;
  static const double _viewBoxHeight = 194.0;

  static const List<(double, double)> _dashSegments = [
    (63.6001, 64.3917),
    (138.8, 138.009),
    (66.7664, 68.3496),
    (70.7243, 72.3075),
    (74.6822, 76.2654),
    (78.6401, 80.2233),
    (82.598, 84.1812),
    (86.5559, 88.139),
    (90.5138, 92.0969),
    (94.4717, 96.0548),
    (98.4296, 100.013),
    (102.387, 103.971),
    (106.345, 107.929),
    (110.303, 111.886),
    (114.261, 115.844),
    (118.219, 119.802),
    (122.177, 123.76),
    (126.135, 127.718),
    (130.093, 131.676),
    (134.051, 135.634),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / _viewBoxWidth,
      size.height / _viewBoxHeight,
    );
    final dx = (size.width - _viewBoxWidth * scale) / 2;
    final dy = (size.height - _viewBoxHeight * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    final fill = Paint()..style = PaintingStyle.fill;

    // Background circle.
    fill.color = const Color(0xFFE6EEFF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(22.8, 16.8, 158.4, 158.4),
        const Radius.circular(79.2),
      ),
      fill,
    );

    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(6, 8, 192, 176));

    // Decorative dots.
    fill.color = const Color(0xFF80D5CB);
    canvas.drawCircle(const Offset(28.4001, 48.8), 2.8, fill);

    fill.color = const Color(0xFF79DB8D);
    canvas.drawCircle(const Offset(177.2, 58.4), 3.6, fill);

    fill.color = const Color(0xFF0F766E);
    canvas.drawCircle(const Offset(164.4, 135.2), 2.4, fill);

    fill.color = const Color(0xFFBDC9C6);
    canvas.drawCircle(const Offset(41.2, 140.0), 2.0, fill);

    // 4-point sparkle.
    fill.color = const Color(0xFF0F766E).withValues(alpha: 0.8);
    final sparkle = Path()
      ..moveTo(159.6, 39.2)
      ..lineTo(162.0, 44.0)
      ..lineTo(166.8, 46.4)
      ..lineTo(162.0, 48.8)
      ..lineTo(159.6, 53.6)
      ..lineTo(157.2, 48.8)
      ..lineTo(152.4, 46.4)
      ..lineTo(157.2, 44.0)
      ..close();
    canvas.drawPath(sparkle, fill);

    // Notebook back & front cover and page.
    fill.color = const Color(0xFF00504A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(47.6001, 37.6, 158.0, 159.2),
        const Radius.circular(12.8),
      ),
      fill,
    );

    fill.color = const Color(0xFF0F766E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(44.3999, 34.4, 156.4, 156.0),
        const Radius.circular(12.8),
      ),
      fill,
    );

    fill.color = const Color(0xFFF8F9FF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(49.2, 39.2, 151.6, 152.8),
        const Radius.circular(9.6),
      ),
      fill,
    );

    // Spiral bindings.
    fill.color = const Color(0xFF9CF2E8);
    for (final y in const [52.0, 68.0, 84.0, 100.0, 116.0, 132.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(46.0, y, 55.6, y + 4.0),
          const Radius.circular(2.0),
        ),
        fill,
      );
    }

    // Header bar and accent dot.
    fill.color = const Color(0xFF005C55).withValues(alpha: 0.85);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(94.0, 58.4, 138.8, 64.0),
        const Radius.circular(2.8),
      ),
      fill,
    );

    fill.color = const Color(0xFF006D30).withValues(alpha: 0.7);
    canvas.drawCircle(const Offset(84.4, 61.2), 3.2, fill);

    // Dashed ledger dividers.
    final dashPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFD9E3F6);
    for (final y in const [77.6, 96.8, 116.0]) {
      for (final (x1, x2) in _dashSegments) {
        canvas.drawLine(Offset(x1, y), Offset(x2, y), dashPaint);
      }
    }

    // Ledger row 1.
    fill.color = const Color(0xFF3E4947).withValues(alpha: 0.4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(110.0, 71.2, 138.8, 74.4),
        const Radius.circular(1.6),
      ),
      fill,
    );
    fill.color = const Color(0xFFBA1A1A).withValues(alpha: 0.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(70.0, 71.2, 89.2, 74.4),
        const Radius.circular(1.6),
      ),
      fill,
    );

    // Ledger row 2.
    fill.color = const Color(0xFF3E4947).withValues(alpha: 0.4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(103.6, 90.4, 138.8, 93.6),
        const Radius.circular(1.6),
      ),
      fill,
    );
    fill.color = const Color(0xFF006D30).withValues(alpha: 0.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(70.0, 90.4, 92.4, 93.6),
        const Radius.circular(1.6),
      ),
      fill,
    );

    // Ledger row 3.
    fill.color = const Color(0xFF3E4947).withValues(alpha: 0.3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(113.2, 109.6, 138.8, 112.8),
        const Radius.circular(1.6),
      ),
      fill,
    );
    fill.color = const Color(0xFFBA1A1A).withValues(alpha: 0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(73.2, 109.6, 89.2, 112.8),
        const Radius.circular(1.6),
      ),
      fill,
    );

    // Bottom summary pill.
    fill.color = const Color(0xFFEFF4FF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(65.2, 128.8, 138.8, 143.2),
        const Radius.circular(7.2),
      ),
      fill,
    );
    fill.color = const Color(0xFF0F766E);
    canvas.drawCircle(const Offset(127.6, 136.0), 2.4, fill);
    fill.color = const Color(0xFF0F766E).withValues(alpha: 0.8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(82.8, 134.0, 121.2, 138.0),
        const Radius.circular(2.0),
      ),
      fill,
    );

    // Tilted pencil shadow.
    fill.color = const Color(0xFF121C2A).withValues(alpha: 0.12);
    final pencilShadow = Path()
      ..moveTo(157.769, 70.6866)
      ..cubicTo(160.016, 72.0904, 160.7, 75.0542, 159.296, 77.3008)
      ..lineTo(133.012, 119.364)
      ..cubicTo(131.607, 121.612, 128.646, 122.296, 126.398, 120.891)
      ..cubicTo(124.15, 119.486, 123.466, 116.525, 124.871, 114.277)
      ..lineTo(151.155, 72.2136)
      ..cubicTo(152.559, 69.967, 155.522, 69.2827, 157.769, 70.6866)
      ..close();
    canvas.drawPath(pencilShadow, fill);

    // Tilted pencil body.
    fill.color = const Color(0xFF005C55);
    final pencilBody = Path()
      ..moveTo(157.43, 66.701)
      ..lineTo(158.786, 67.5489)
      ..cubicTo(160.659, 68.7188, 161.229, 71.1886, 160.059, 73.0608)
      ..lineTo(136.319, 111.053)
      ..cubicTo(135.148, 112.927, 132.68, 113.497, 130.807, 112.326)
      ..lineTo(129.45, 111.478)
      ..cubicTo(127.576, 110.307, 127.007, 107.84, 128.177, 105.966)
      ..lineTo(151.918, 67.9736)
      ..cubicTo(153.088, 66.1014, 155.557, 65.5312, 157.43, 66.701)
      ..close();
    canvas.drawPath(pencilBody, fill);

    // Pencil ferrule band.
    fill.color = const Color(0xFF9CF2E8);
    final ferrule = Path()
      ..moveTo(148.102, 74.0795)
      ..lineTo(156.244, 79.1667)
      ..lineTo(154.124, 82.5589)
      ..lineTo(145.983, 77.4717)
      ..close();
    canvas.drawPath(ferrule, fill);

    // Pencil tip wood & graphite.
    fill.color = const Color(0xFF3E4947);
    final tipWood = Path()
      ..moveTo(126.058, 109.358)
      ..lineTo(125.041, 120.043)
      ..lineTo(134.199, 114.446)
      ..close();
    canvas.drawPath(tipWood, fill);

    fill.color = const Color(0xFF121C2A);
    final tipGraphite = Path()
      ..moveTo(125.38, 116.482)
      ..lineTo(125.041, 120.043)
      ..lineTo(128.094, 118.177)
      ..close();
    canvas.drawPath(tipGraphite, fill);

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _CustomersEmptyIllustrationPainter oldDelegate,
  ) => false;
}
