import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// StockMind AI Logo / Trend Chart Icon converted from SVG:
/// ```xml
/// <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" fill="none">
///   <rect width="64" height="64" rx="16" fill="url(#teal_grad)" />
///   <path d="M18 44L26 34L34 38L44 20" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
///   <circle cx="44" cy="20" r="4" fill="#10B981" stroke="#FFFFFF" stroke-width="2"/>
///   <circle cx="34" cy="38" r="3" fill="#FFFFFF"/>
///   <circle cx="26" cy="34" r="3" fill="#FFFFFF"/>
///   <circle cx="18" cy="44" r="3" fill="#FFFFFF"/>
///   <path d="M40 16L46 20L42 24" stroke="#10B981" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
///   <defs>
///     <linearGradient id="teal_grad" x1="0" y1="0" x2="64" y2="64" gradientUnits="userSpaceOnUse">
///       <stop stop-color="#0F766E"/>
///       <stop offset="1" stop-color="#0F172A"/>
///     </linearGradient>
///   </defs>
/// </svg>
/// ```
class StockMindLogoIcon extends StatelessWidget {
  final double size;
  final double? borderRadius;
  final List<BoxShadow>? shadows;

  const StockMindLogoIcon({
    super.key,
    this.size = 64.0,
    this.borderRadius,
    this.shadows,
  });

  /// Renders the StockMind AI logo to PNG bytes for PDF reports and exports.
  static Future<Uint8List?> renderPngBytes({int size = 192}) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final painter = _StockMindLogoPainter();
      painter.paint(canvas, Size(size.toDouble(), size.toDouble()));
      final picture = recorder.endRecording();
      final image = await picture.toImage(size, size);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        boxShadow: shadows,
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _StockMindLogoPainter(
          customBorderRadius: borderRadius,
        ),
      ),
    );
  }
}

class _StockMindLogoPainter extends CustomPainter {
  final double? customBorderRadius;

  _StockMindLogoPainter({this.customBorderRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 64.0;
    final r = customBorderRadius ?? (16.0 * scale);

    // 1. Background Rounded Rect with Linear Gradient (0F766E -> 0F172A)
    final bgRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final bgRRect = RRect.fromRectAndRadius(bgRect, Radius.circular(r));

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0F766E), // #0F766E
          Color(0xFF0F172A), // #0F172A
        ],
      ).createShader(bgRect);

    canvas.drawRRect(bgRRect, bgPaint);

    // 2. White Trend Line: M18 44 L26 34 L34 38 L44 20
    final linePaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 4.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final linePath = Path()
      ..moveTo(18.0 * scale, 44.0 * scale)
      ..lineTo(26.0 * scale, 34.0 * scale)
      ..lineTo(34.0 * scale, 38.0 * scale)
      ..lineTo(44.0 * scale, 20.0 * scale);

    canvas.drawPath(linePath, linePaint);

    // 3. Base White Circles at (18, 44), (26, 34), (34, 38) with r=3
    final whiteCirclePaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(18.0 * scale, 44.0 * scale),
      3.0 * scale,
      whiteCirclePaint,
    );
    canvas.drawCircle(
      Offset(26.0 * scale, 34.0 * scale),
      3.0 * scale,
      whiteCirclePaint,
    );
    canvas.drawCircle(
      Offset(34.0 * scale, 38.0 * scale),
      3.0 * scale,
      whiteCirclePaint,
    );

    // 4. Peak Circle at (44, 20) with r=4, fill #10B981, stroke #FFFFFF width 2
    final peakFillPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.fill;

    final peakStrokePaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 2.0 * scale
      ..style = PaintingStyle.stroke;

    final peakCenter = Offset(44.0 * scale, 20.0 * scale);
    final peakRadius = 4.0 * scale;

    canvas.drawCircle(peakCenter, peakRadius, peakFillPaint);
    canvas.drawCircle(peakCenter, peakRadius, peakStrokePaint);

    // 5. Emerald Pointer Accent: M40 16 L46 20 L42 24
    final accentPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 2.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentPath = Path()
      ..moveTo(40.0 * scale, 16.0 * scale)
      ..lineTo(46.0 * scale, 20.0 * scale)
      ..lineTo(42.0 * scale, 24.0 * scale);

    canvas.drawPath(accentPath, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _StockMindLogoPainter oldDelegate) {
    return oldDelegate.customBorderRadius != customBorderRadius;
  }
}
