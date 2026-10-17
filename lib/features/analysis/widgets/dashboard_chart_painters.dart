import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/dashboard_chart_data.dart';

// =========================================================================
// CUSTOM PAINTERS FOR THE 18 DASHBOARD CHARTS (Web & Mobile Shared)
// =========================================================================

/// 01. Line Chart Painter
class LineChartPainter extends CustomPainter {
  final List<double> normPoints;
  final int peakIdx;
  final String peakTooltip;

  LineChartPainter({
    required this.normPoints,
    required this.peakIdx,
    required this.peakTooltip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (double y in [0.2, 0.5, 0.8]) {
      canvas.drawLine(Offset(0, size.height * y), Offset(size.width, size.height * y), gridPaint);
    }

    if (normPoints.isEmpty) return;

    final count = normPoints.length;
    final slotW = size.width / (count > 1 ? (count - 1) : 1);
    final points = <Offset>[];

    for (int i = 0; i < count; i++) {
      final x = (i * slotW).clamp(0.0, size.width);
      final y = (normPoints[i] * size.height).clamp(10.0, size.height - 10.0);
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF0F766E)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final fillPaint = Paint()..color = Colors.white;
    final strokePaint = Paint()
      ..color = const Color(0xFF0F766E)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      if (i == peakIdx) continue;
      canvas.drawCircle(points[i], 3.5, fillPaint);
      canvas.drawCircle(points[i], 3.5, strokePaint);
    }

    if (peakIdx >= 0 && peakIdx < points.length) {
      final peakPoint = points[peakIdx];
      final peakHaloPaint = Paint()..color = const Color(0xFFA3FAEF);
      final peakCenterPaint = Paint()..color = const Color(0xFF005C55);
      canvas.drawCircle(peakPoint, 6, peakHaloPaint);
      canvas.drawCircle(peakPoint, 4, peakCenterPaint);

      final tooltipRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(peakPoint.dx.clamp(55.0, size.width - 55.0), peakPoint.dy - 22), width: 110, height: 20),
        const Radius.circular(4),
      );
      final tooltipPaint = Paint()..color = const Color(0xFF0B1C30);
      canvas.drawRRect(tooltipRect, tooltipPaint);

      final arrowPath = Path()
        ..moveTo(peakPoint.dx - 4, peakPoint.dy - 12)
        ..lineTo(peakPoint.dx + 4, peakPoint.dy - 12)
        ..lineTo(peakPoint.dx, peakPoint.dy - 8)
        ..close();
      canvas.drawPath(arrowPath, tooltipPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: peakTooltip,
          style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      textPainter.paint(canvas, Offset(peakPoint.dx.clamp(55.0, size.width - 55.0) - (textPainter.width / 2), peakPoint.dy - 31));
    }
  }

  @override
  bool shouldRepaint(covariant LineChartPainter oldDelegate) => true;
}

/// 02. Area Chart Painter
class AreaChartPainter extends CustomPainter {
  final List<double> normPoints;

  AreaChartPainter({required this.normPoints});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.3), gridPaint);
    canvas.drawLine(Offset(0, size.height * 0.7), Offset(size.width, size.height * 0.7), gridPaint);

    if (normPoints.isEmpty) return;

    final count = normPoints.length;
    final slotW = size.width / (count > 1 ? (count - 1) : 1);
    final points = <Offset>[];

    for (int i = 0; i < count; i++) {
      final x = (i * slotW).clamp(0.0, size.width);
      final y = (normPoints[i] * size.height).clamp(10.0, size.height - 10.0);
      points.add(Offset(x, y));
    }

    final areaPath = Path()..moveTo(points[0].dx, size.height);
    areaPath.lineTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      areaPath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }
    areaPath.lineTo(points.last.dx, size.height);
    areaPath.close();

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF0F766E).withValues(alpha: 0.4),
          const Color(0xFF0F766E).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(areaPath, gradientPaint);

    final strokePath = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      strokePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final strokePaint = Paint()
      ..color = const Color(0xFF0F766E)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(strokePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant AreaChartPainter oldDelegate) => true;
}

/// 03. Combined Chart Painter
class CombinedChartPainter extends CustomPainter {
  final List<double> barHeights;
  final List<double> margins;
  final String badge;

  CombinedChartPainter({required this.barHeights, required this.margins, required this.badge});

  @override
  void paint(Canvas canvas, Size size) {
    final barPaint = Paint()..color = const Color(0xFF0F766E).withValues(alpha: 0.85);
    final count = barHeights.length;
    final slotWidth = size.width / count;
    final barWidth = (slotWidth * 0.5).clamp(16.0, 36.0);

    final linePoints = <Offset>[];

    for (int i = 0; i < count; i++) {
      final cx = slotWidth * i + (slotWidth / 2);
      final bHeight = size.height * barHeights[i];
      final top = size.height - bHeight;

      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - (barWidth / 2), top, barWidth, bHeight),
        const Radius.circular(3),
      );
      canvas.drawRRect(rrect, barPaint);

      final mVal = i < margins.length ? margins[i] : 0.30;
      final marginY = size.height - (size.height * (mVal * 0.8 + 0.15));
      linePoints.add(Offset(cx, marginY));
    }

    final linePath = Path()..moveTo(linePoints[0].dx, linePoints[0].dy);
    for (int i = 1; i < linePoints.length; i++) {
      linePath.lineTo(linePoints[i].dx, linePoints[i].dy);
    }

    final marginLinePaint = Paint()
      ..color = const Color(0xFF006C49)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, marginLinePaint);

    final whiteFill = Paint()..color = Colors.white;
    final greenStroke = Paint()
      ..color = const Color(0xFF006C49)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < linePoints.length; i++) {
      canvas.drawCircle(linePoints[i], 3.5, whiteFill);
      canvas.drawCircle(linePoints[i], 3.5, greenStroke);
    }

    if (linePoints.length >= 3) {
      final q3Point = linePoints[2];
      final badgePainter = TextPainter(
        text: TextSpan(
          text: badge,
          style: const TextStyle(color: Color(0xFF006C49), fontSize: 9, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      badgePainter.paint(canvas, Offset(q3Point.dx - (badgePainter.width / 2), q3Point.dy - 15));
    }
  }

  @override
  bool shouldRepaint(covariant CombinedChartPainter oldDelegate) => true;
}

/// 09. Donut Chart Painter
class DonutChartPainter extends CustomPainter {
  final List<DonutSegmentData> segments;

  DonutChartPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const strokeWidth = 14.0;

    final bgPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    double startAngle = -math.pi / 2;
    for (final seg in segments) {
      final sweepAngle = seg.pct * 2 * math.pi;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) => true;
}

/// 10. Pie Chart Painter
class PieChartPainter extends CustomPainter {
  final List<PieSegmentData> segments;

  PieChartPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    double startAngle = -math.pi / 2;
    for (final slice in segments) {
      final sweepAngle = slice.pct * 2 * math.pi;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant PieChartPainter oldDelegate) => true;
}

/// 13. Scatter Plot Painter
class ScatterPlotPainter extends CustomPainter {
  final List<Offset> points;

  ScatterPlotPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(20, 10), Offset(20, size.height - 15), axisPaint);
    canvas.drawLine(Offset(20, size.height - 15), Offset(size.width - 10, size.height - 15), axisPaint);

    final trendPaint = Paint()
      ..color = const Color(0xFFBDC9C6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(30, 20), Offset(size.width - 20, size.height - 20), trendPaint);

    final dotPaint = Paint()..color = const Color(0xFF0F766E).withValues(alpha: 0.85);
    for (final pt in points) {
      final pScaled = Offset(
        (pt.dx / 320) * (size.width - 30) + 20,
        (pt.dy / 120) * (size.height - 30) + 10,
      );
      canvas.drawCircle(pScaled, 4.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ScatterPlotPainter oldDelegate) => true;
}

/// 15. Box Plot Painter
class BoxPlotPainter extends CustomPainter {
  final double whiskerStart;
  final double whiskerEnd;
  final double boxStart;
  final double boxWidth;
  final double medianPos;
  final List<double> outliers;
  final Color boxColor;

  BoxPlotPainter({
    required this.whiskerStart,
    required this.whiskerEnd,
    required this.boxStart,
    required this.boxWidth,
    required this.medianPos,
    required this.outliers,
    required this.boxColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 300.0;
    final cy = size.height / 2;

    final linePaint = Paint()
      ..color = boxColor
      ..strokeWidth = 1.5;

    canvas.drawLine(Offset(whiskerStart * scale, cy), Offset(whiskerEnd * scale, cy), linePaint);
    canvas.drawLine(Offset(whiskerStart * scale, cy - 8), Offset(whiskerStart * scale, cy + 8), linePaint);
    canvas.drawLine(Offset(whiskerEnd * scale, cy - 8), Offset(whiskerEnd * scale, cy + 8), linePaint);

    final boxRect = Rect.fromLTWH(boxStart * scale, cy - 12, boxWidth * scale, 24);
    final boxFill = Paint()..color = const Color(0xFFE5EEFF);
    final boxStroke = Paint()
      ..color = boxColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(RRect.fromRectAndRadius(boxRect, const Radius.circular(2)), boxFill);
    canvas.drawRRect(RRect.fromRectAndRadius(boxRect, const Radius.circular(2)), boxStroke);

    final medianPaint = Paint()
      ..color = boxColor
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(medianPos * scale, cy - 12), Offset(medianPos * scale, cy + 12), medianPaint);

    final outlierPaint = Paint()..color = const Color(0xFFBA1A1A);
    for (final outlier in outliers) {
      canvas.drawCircle(Offset(outlier * scale, cy), 3, outlierPaint);
    }
  }

  @override
  bool shouldRepaint(covariant BoxPlotPainter oldDelegate) => true;
}

/// 17. Pareto Chart Painter
class ParetoChartPainter extends CustomPainter {
  final List<ParetoItem> items;

  ParetoChartPainter({required this.items});

  @override
  void paint(Canvas canvas, Size size) {
    final cutoffPaint = Paint()
      ..color = const Color(0xFFBA1A1A)
      ..strokeWidth = 1.2;
    final cutoffY = size.height * 0.35;
    canvas.drawLine(Offset(0, cutoffY), Offset(size.width, cutoffY), cutoffPaint);

    final labelPainter = TextPainter(
      text: const TextSpan(
        text: 'حد 80%',
        style: TextStyle(color: Color(0xFFBA1A1A), fontSize: 9, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    labelPainter.paint(canvas, Offset(size.width - labelPainter.width - 4, cutoffY - 14));

    if (items.isEmpty) return;

    final barCount = items.length;
    final slotWidth = size.width / barCount;
    const bWidth = 24.0;
    final barPaint = Paint()..color = const Color(0xFF0F766E).withValues(alpha: 0.85);

    final curvePoints = <Offset>[];
    double cumulative = 0;

    for (int i = 0; i < barCount; i++) {
      final cx = slotWidth * i + (slotWidth / 2);
      final pctFraction = (items[i].pct / 100.0).clamp(0.05, 0.95);
      final bHeight = size.height * pctFraction * 1.5;
      final top = size.height - bHeight.clamp(10.0, size.height - 15.0);

      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(cx - (bWidth / 2), top, bWidth, size.height - top), const Radius.circular(2)),
        barPaint,
      );

      cumulative += pctFraction;
      final cy = size.height - (size.height * cumulative.clamp(0.1, 1.0) * 0.88);
      curvePoints.add(Offset(cx, cy));
    }

    final curvePath = Path()..moveTo(curvePoints[0].dx, curvePoints[0].dy);
    for (int i = 1; i < curvePoints.length; i++) {
      curvePath.lineTo(curvePoints[i].dx, curvePoints[i].dy);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF006C49)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(curvePath, linePaint);

    final whitePaint = Paint()..color = Colors.white;
    final greenStroke = Paint()
      ..color = const Color(0xFF006C49)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < curvePoints.length; i++) {
      if (i == 2) {
        final redPaint = Paint()..color = const Color(0xFFBA1A1A);
        canvas.drawCircle(curvePoints[i], 4.5, redPaint);
        canvas.drawCircle(curvePoints[i], 4.5, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.5);
      } else {
        canvas.drawCircle(curvePoints[i], 3, whitePaint);
        canvas.drawCircle(curvePoints[i], 3, greenStroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ParetoChartPainter oldDelegate) => true;
}

/// Sales Trend Responsive Spline & Gradient Area Painter (الشكل المرفق)
class SalesTrendPainter extends CustomPainter {
  final bool isMonthly;

  SalesTrendPainter({this.isMonthly = true});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double scaleX = w / 350.0;
    final double scaleY = h / 140.0;

    final guidePaint = Paint()
      ..color = const Color(0xFFE5EEFF)
      ..strokeWidth = 1.0;

    void drawDashedLine(double y) {
      double curX = 10 * scaleX;
      final endX = 340 * scaleX;
      const dashW = 4.0;
      const spaceW = 4.0;
      while (curX < endX) {
        canvas.drawLine(
          Offset(curX, y),
          Offset(math.min(curX + dashW, endX), y),
          guidePaint,
        );
        curX += dashW + spaceW;
      }
    }

    drawDashedLine(30 * scaleY);
    drawDashedLine(75 * scaleY);
    canvas.drawLine(Offset(10 * scaleX, 120 * scaleY), Offset(340 * scaleX, 120 * scaleY), guidePaint);

    final rawPoints = isMonthly
        ? [
            Offset(320 * scaleX, 108 * scaleY),
            Offset(261 * scaleX, 95 * scaleY),
            Offset(202 * scaleX, 82 * scaleY),
            Offset(143 * scaleX, 72 * scaleY),
            Offset(84 * scaleX, 52 * scaleY),
            Offset(25 * scaleX, 24 * scaleY),
          ]
        : [
            Offset(320 * scaleX, 98 * scaleY),
            Offset(261 * scaleX, 88 * scaleY),
            Offset(202 * scaleX, 90 * scaleY),
            Offset(143 * scaleX, 60 * scaleY),
            Offset(84 * scaleX, 45 * scaleY),
            Offset(25 * scaleX, 30 * scaleY),
          ];

    final path = Path()..moveTo(rawPoints[0].dx, rawPoints[0].dy);
    for (int i = 0; i < rawPoints.length - 1; i++) {
      final p0 = rawPoints[i];
      final p1 = rawPoints[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(path);
    areaPath.lineTo(rawPoints.last.dx, 120 * scaleY);
    areaPath.lineTo(rawPoints.first.dx, 120 * scaleY);
    areaPath.close();

    final areaPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x470F766E),
          Color(0x000F766E),
        ],
      ).createShader(Rect.fromLTWH(0, 24 * scaleY, w, (120 - 24) * scaleY));

    canvas.drawPath(areaPath, areaPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF005C55)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    final fillPaint = Paint()..color = Colors.white;
    final strokePaint = Paint()
      ..color = const Color(0xFF005C55)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < rawPoints.length - 1; i++) {
      canvas.drawCircle(rawPoints[i], 3.5, fillPaint);
      canvas.drawCircle(rawPoints[i], 3.5, strokePaint);
    }

    final peakPt = rawPoints.last;
    final outerHalo = Paint()..color = const Color(0xFF6FFBBE);
    final innerCenter = Paint()..color = const Color(0xFF005C55);
    canvas.drawCircle(peakPt, 6.0, outerHalo);
    canvas.drawCircle(peakPt, 3.5, innerCenter);
  }

  @override
  bool shouldRepaint(covariant SalesTrendPainter oldDelegate) => oldDelegate.isMonthly != isMonthly;
}
