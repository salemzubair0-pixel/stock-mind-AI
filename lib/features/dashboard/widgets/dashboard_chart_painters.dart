import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../analysis/models/dashboard_chart_data.dart';

// =========================================================================
// CUSTOM PAINTERS FOR THE 18 DASHBOARD CHARTS (Web & Mobile Shared)
// =========================================================================

/// 01. Line Chart Painter
class LineChartPainter extends CustomPainter {
  final List<double> normPoints;
  final int peakIdx;
  final String peakTooltip;
  final int? hoverIdx;
  final String? hoverTooltip;

  LineChartPainter({
    required this.normPoints,
    required this.peakIdx,
    required this.peakTooltip,
    this.hoverIdx,
    this.hoverTooltip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (double y in [0.2, 0.5, 0.8]) {
      canvas.drawLine(
        Offset(0, size.height * y),
        Offset(size.width, size.height * y),
        gridPaint,
      );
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

    final activeIdx = (hoverIdx != null && hoverIdx! >= 0 && hoverIdx! < points.length)
        ? hoverIdx!
        : peakIdx;
    final activeTooltip = (hoverIdx != null && hoverTooltip != null && hoverTooltip!.isNotEmpty)
        ? hoverTooltip!
        : peakTooltip;

    // Draw vertical guide line when hovered
    if (hoverIdx != null && hoverIdx! >= 0 && hoverIdx! < points.length) {
      final guidePaint = Paint()
        ..color = const Color(0xFF005B41).withValues(alpha: 0.35)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(points[hoverIdx!].dx, 0),
        Offset(points[hoverIdx!].dx, size.height),
        guidePaint,
      );
    }

    for (int i = 0; i < points.length; i++) {
      if (i == activeIdx) continue;
      canvas.drawCircle(points[i], 3.5, fillPaint);
      canvas.drawCircle(points[i], 3.5, strokePaint);
    }

    if (activeIdx >= 0 && activeIdx < points.length) {
      final activePoint = points[activeIdx];
      final haloPaint = Paint()
        ..color = (hoverIdx != null) ? const Color(0xFFA7F3D0) : const Color(0xFFA3FAEF);
      final centerPaint = Paint()
        ..color = const Color(0xFF005C55);
      canvas.drawCircle(activePoint, hoverIdx != null ? 7.5 : 6, haloPaint);
      canvas.drawCircle(activePoint, hoverIdx != null ? 5 : 4, centerPaint);

      final tooltipWidth = (activeTooltip.length * 8.0).clamp(100.0, 160.0);
      final tooltipRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            activePoint.dx.clamp(tooltipWidth / 2 + 8, size.width - (tooltipWidth / 2 + 8)),
            activePoint.dy - 22,
          ),
          width: tooltipWidth,
          height: 22,
        ),
        const Radius.circular(5),
      );
      final tooltipPaint = Paint()..color = const Color(0xFF0B1C30);
      canvas.drawRRect(tooltipRect, tooltipPaint);

      final arrowPath = Path()
        ..moveTo(activePoint.dx - 4, activePoint.dy - 11)
        ..lineTo(activePoint.dx + 4, activePoint.dy - 11)
        ..lineTo(activePoint.dx, activePoint.dy - 7)
        ..close();
      canvas.drawPath(arrowPath, tooltipPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: activeTooltip,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          activePoint.dx.clamp(tooltipWidth / 2 + 8, size.width - (tooltipWidth / 2 + 8)) -
              (textPainter.width / 2),
          activePoint.dy - 31,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant LineChartPainter oldDelegate) => true;
}

/// 02. Area Chart Painter
class AreaChartPainter extends CustomPainter {
  final List<double> normPoints;
  final int? hoverIdx;
  final String? hoverTooltip;

  AreaChartPainter({
    required this.normPoints,
    this.hoverIdx,
    this.hoverTooltip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height * 0.3),
      Offset(size.width, size.height * 0.3),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.7),
      Offset(size.width, size.height * 0.7),
      gridPaint,
    );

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

    // Hover indicator & tooltip
    if (hoverIdx != null && hoverIdx! >= 0 && hoverIdx! < points.length) {
      final activePoint = points[hoverIdx!];
      final guidePaint = Paint()
        ..color = const Color(0xFF005B41).withValues(alpha: 0.35)
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(activePoint.dx, 0),
        Offset(activePoint.dx, size.height),
        guidePaint,
      );

      final haloPaint = Paint()..color = const Color(0xFFA7F3D0);
      final centerPaint = Paint()..color = const Color(0xFF005C55);
      canvas.drawCircle(activePoint, 7.5, haloPaint);
      canvas.drawCircle(activePoint, 5, centerPaint);

      if (hoverTooltip != null && hoverTooltip!.isNotEmpty) {
        final tooltipWidth = (hoverTooltip!.length * 8.0).clamp(100.0, 160.0);
        final tooltipRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(
              activePoint.dx.clamp(tooltipWidth / 2 + 8, size.width - (tooltipWidth / 2 + 8)),
              (activePoint.dy - 22).clamp(12.0, size.height - 22.0),
            ),
            width: tooltipWidth,
            height: 22,
          ),
          const Radius.circular(5),
        );
        final tooltipPaint = Paint()..color = const Color(0xFF0B1C30);
        canvas.drawRRect(tooltipRect, tooltipPaint);

        final textPainter = TextPainter(
          text: TextSpan(
            text: hoverTooltip!,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
        textPainter.paint(
          canvas,
          Offset(
            activePoint.dx.clamp(tooltipWidth / 2 + 8, size.width - (tooltipWidth / 2 + 8)) -
                (textPainter.width / 2),
            (activePoint.dy - 31).clamp(3.0, size.height - 31.0),
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant AreaChartPainter oldDelegate) => true;
}

/// 03. Combined Chart Painter
class CombinedChartPainter extends CustomPainter {
  final List<double> barHeights;
  final List<double> margins;
  final String badge;
  final int? hoverIdx;

  CombinedChartPainter({
    required this.barHeights,
    required this.margins,
    required this.badge,
    this.hoverIdx,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final count = barHeights.length;
    final slotWidth = size.width / count;
    final barWidth = (slotWidth * 0.5).clamp(16.0, 36.0);

    final linePoints = <Offset>[];

    for (int i = 0; i < count; i++) {
      final cx = slotWidth * i + (slotWidth / 2);
      final bHeight = size.height * barHeights[i];
      final top = size.height - bHeight;

      final isHovered = (hoverIdx == i);
      final barPaint = Paint()
        ..color = isHovered
            ? const Color(0xFF005B41)
            : const Color(0xFF0F766E).withValues(alpha: 0.85);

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
      final isHovered = (hoverIdx == i);
      if (isHovered) {
        canvas.drawCircle(linePoints[i], 6.5, Paint()..color = const Color(0xFFA7F3D0));
        canvas.drawCircle(linePoints[i], 4.5, Paint()..color = const Color(0xFF005B41));
      } else {
        canvas.drawCircle(linePoints[i], 3.5, whiteFill);
        canvas.drawCircle(linePoints[i], 3.5, greenStroke);
      }
    }

    if (linePoints.length >= 3) {
      final q3Point = linePoints[2];
      final badgePainter = TextPainter(
        text: TextSpan(
          text: badge,
          style: const TextStyle(
            color: Color(0xFF006C49),
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      badgePainter.paint(
        canvas,
        Offset(q3Point.dx - (badgePainter.width / 2), q3Point.dy - 15),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CombinedChartPainter oldDelegate) => true;
}

/// 09. Donut Chart Painter
class DonutChartPainter extends CustomPainter {
  final List<DonutSegmentData> segments;
  final int? hoveredIdx;

  DonutChartPainter({
    required this.segments,
    this.hoveredIdx,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const defaultStrokeWidth = 14.0;

    final bgPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = defaultStrokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    double startAngle = -math.pi / 2;
    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final isHovered = (hoveredIdx == i);
      final sweepAngle = seg.pct * 2 * math.pi;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHovered ? 19.0 : defaultStrokeWidth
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
  final int? hoveredIdx;

  PieChartPainter({
    required this.segments,
    this.hoveredIdx,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    double startAngle = -math.pi / 2;
    for (int i = 0; i < segments.length; i++) {
      final slice = segments[i];
      final isHovered = (hoveredIdx == i);
      final sweepAngle = slice.pct * 2 * math.pi;

      final midAngle = startAngle + (sweepAngle / 2);
      final sliceCenter = isHovered
          ? Offset(
              center.dx + math.cos(midAngle) * 6,
              center.dy + math.sin(midAngle) * 6,
            )
          : center;

      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: sliceCenter, radius: radius),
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
  final int? hoveredPointIdx;
  final String? hoverTooltip;

  ScatterPlotPainter({
    required this.points,
    this.hoveredPointIdx,
    this.hoverTooltip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1;
    canvas.drawLine(
      const Offset(20, 10),
      Offset(20, size.height - 15),
      axisPaint,
    );
    canvas.drawLine(
      Offset(20, size.height - 15),
      Offset(size.width - 10, size.height - 15),
      axisPaint,
    );

    final trendPaint = Paint()
      ..color = const Color(0xFFBDC9C6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      const Offset(30, 20),
      Offset(size.width - 20, size.height - 20),
      trendPaint,
    );

    final dotPaint = Paint()
      ..color = const Color(0xFF0F766E).withValues(alpha: 0.85);

    Offset? hoveredOffset;

    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final pScaled = Offset(
        (pt.dx / 320) * (size.width - 30) + 20,
        (pt.dy / 120) * (size.height - 30) + 10,
      );
      if (hoveredPointIdx == i) {
        hoveredOffset = pScaled;
      } else {
        canvas.drawCircle(pScaled, 4.5, dotPaint);
      }
    }

    if (hoveredOffset != null) {
      canvas.drawCircle(hoveredOffset, 10.0,
          Paint()..color = const Color(0xFFA7F3D0).withValues(alpha: 0.6));
      canvas.drawCircle(
          hoveredOffset, 6.5, Paint()..color = const Color(0xFF005B41));
      canvas.drawCircle(hoveredOffset, 3.5, Paint()..color = Colors.white);

      if (hoverTooltip != null && hoverTooltip!.isNotEmpty) {
        final tooltipWidth = (hoverTooltip!.length * 7.5).clamp(80.0, 150.0);
        final tooltipRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(
              hoveredOffset.dx.clamp(
                  tooltipWidth / 2 + 5, size.width - (tooltipWidth / 2 + 5)),
              (hoveredOffset.dy - 18).clamp(10.0, size.height - 18.0),
            ),
            width: tooltipWidth,
            height: 20,
          ),
          const Radius.circular(5),
        );
        canvas.drawRRect(
            tooltipRect, Paint()..color = const Color(0xFF0F172A));

        final textPainter = TextPainter(
          text: TextSpan(
            text: hoverTooltip!,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
        textPainter.paint(
          canvas,
          Offset(
            hoveredOffset.dx.clamp(
                    tooltipWidth / 2 + 5, size.width - (tooltipWidth / 2 + 5)) -
                (textPainter.width / 2),
            (hoveredOffset.dy - 26).clamp(2.0, size.height - 26.0),
          ),
        );
      }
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

    canvas.drawLine(
      Offset(whiskerStart * scale, cy),
      Offset(whiskerEnd * scale, cy),
      linePaint,
    );
    canvas.drawLine(
      Offset(whiskerStart * scale, cy - 8),
      Offset(whiskerStart * scale, cy + 8),
      linePaint,
    );
    canvas.drawLine(
      Offset(whiskerEnd * scale, cy - 8),
      Offset(whiskerEnd * scale, cy + 8),
      linePaint,
    );

    final boxRect = Rect.fromLTWH(
      boxStart * scale,
      cy - 12,
      boxWidth * scale,
      24,
    );
    final boxFill = Paint()..color = const Color(0xFFE5EEFF);
    final boxStroke = Paint()
      ..color = boxColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(boxRect, const Radius.circular(2)),
      boxFill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(boxRect, const Radius.circular(2)),
      boxStroke,
    );

    final medianPaint = Paint()
      ..color = boxColor
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(medianPos * scale, cy - 12),
      Offset(medianPos * scale, cy + 12),
      medianPaint,
    );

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
  final int? hoverIdx;
  /// True when each item's pct is already cumulative (as returned by Django).
  final bool valuesAreCumulative;

  ParetoChartPainter({required this.items, this.hoverIdx, this.valuesAreCumulative = false});

  @override
  void paint(Canvas canvas, Size size) {
    final cutoffPaint = Paint()
      ..color = const Color(0xFFBA1A1A)
      ..strokeWidth = 1.2;
    // The cumulative curve maps 100% to 12% from the top, so place the 80%
    // threshold on the same scale rather than at an unrelated fixed height.
    final cutoffY = size.height * (1 - 0.88 * 0.8);
    canvas.drawLine(
      Offset(0, cutoffY),
      Offset(size.width, cutoffY),
      cutoffPaint,
    );

    final labelPainter = TextPainter(
      text: const TextSpan(
        text: 'حد 80%',
        style: TextStyle(
          color: Color(0xFFBA1A1A),
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    labelPainter.paint(
      canvas,
      Offset(size.width - labelPainter.width - 4, cutoffY - 14),
    );

    if (items.isEmpty) return;

    final barCount = items.length;
    final slotWidth = size.width / barCount;
    final bWidth = (slotWidth * 0.6).clamp(16.0, 28.0).toDouble();

    final curvePoints = <Offset>[];
    double cumulative = 0;

    for (int i = 0; i < barCount; i++) {
      final cx = slotWidth * i + (slotWidth / 2);
      final reportedFraction = (items[i].pct / 100.0).clamp(0.0, 1.0).toDouble();
      final previousCumulative = cumulative;
      final double contributionFraction;
      if (valuesAreCumulative) {
        cumulative = reportedFraction;
        contributionFraction = (cumulative - previousCumulative).clamp(0.0, 1.0).toDouble();
      } else {
        contributionFraction = reportedFraction;
        cumulative = (cumulative + reportedFraction).clamp(0.0, 1.0).toDouble();
      }
      final bHeight = size.height * contributionFraction * 1.5;
      final top = size.height - bHeight.clamp(0.0, size.height - 15.0).toDouble();

      final isHovered = (hoverIdx == i);
      final barTop = isHovered ? (top - 3).clamp(4.0, size.height).toDouble() : top;
      final barPaint = Paint()
        ..color = isHovered
            ? const Color(0xFF005B41)
            : const Color(0xFF0F766E).withValues(alpha: 0.85);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            cx - (bWidth / 2),
            barTop,
            bWidth,
            size.height - barTop,
          ),
          const Radius.circular(3),
        ),
        barPaint,
      );

      final cy =
          size.height - (size.height * cumulative.clamp(0.0, 1.0).toDouble() * 0.88);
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
      final isHovered = (hoverIdx == i);
      if (isHovered) {
        canvas.drawCircle(curvePoints[i], 7.5,
            Paint()..color = const Color(0xFFA7F3D0));
        canvas.drawCircle(curvePoints[i], 4.5,
            Paint()..color = const Color(0xFF005B41));
      } else if (i == 2) {
        final redPaint = Paint()..color = const Color(0xFFBA1A1A);
        canvas.drawCircle(curvePoints[i], 4.5, redPaint);
        canvas.drawCircle(
          curvePoints[i],
          4.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      } else {
        canvas.drawCircle(curvePoints[i], 3, whitePaint);
        canvas.drawCircle(curvePoints[i], 3, greenStroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ParetoChartPainter oldDelegate) => true;
}

/// Sales Trend Responsive Spline & Gradient Area Painter
class SalesTrendPainter extends CustomPainter {
  final bool isMonthly;
  final List<double>? values;
  final int? hoverIdx;
  final String? hoverTooltip;

  SalesTrendPainter({
    this.isMonthly = true,
    this.values,
    this.hoverIdx,
    this.hoverTooltip,
  });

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
    canvas.drawLine(
      Offset(10 * scaleX, 120 * scaleY),
      Offset(340 * scaleX, 120 * scaleY),
      guidePaint,
    );

    if (values != null && values!.length < 2) return;
    final rawPoints = values == null
        ? (isMonthly
            ? [
                Offset(25 * scaleX, 108 * scaleY),
                Offset(84 * scaleX, 95 * scaleY),
                Offset(143 * scaleX, 82 * scaleY),
                Offset(202 * scaleX, 72 * scaleY),
                Offset(261 * scaleX, 52 * scaleY),
                Offset(320 * scaleX, 24 * scaleY),
              ]
            : [
                Offset(25 * scaleX, 98 * scaleY),
                Offset(84 * scaleX, 88 * scaleY),
                Offset(143 * scaleX, 90 * scaleY),
                Offset(202 * scaleX, 60 * scaleY),
                Offset(261 * scaleX, 45 * scaleY),
                Offset(320 * scaleX, 30 * scaleY),
              ])
        : _pointsFromValues(values!, scaleX, scaleY);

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

    final activeIdx = (hoverIdx != null && hoverIdx! >= 0 && hoverIdx! < rawPoints.length)
        ? hoverIdx!
        : (rawPoints.length - 1);

    // Hover vertical guide line
    if (hoverIdx != null && hoverIdx! >= 0 && hoverIdx! < rawPoints.length) {
      final vLinePaint = Paint()
        ..color = const Color(0xFF005B41).withValues(alpha: 0.35)
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(rawPoints[hoverIdx!].dx, 0),
        Offset(rawPoints[hoverIdx!].dx, 120 * scaleY),
        vLinePaint,
      );
    }

    for (int i = 0; i < rawPoints.length; i++) {
      if (i == activeIdx) continue;
      canvas.drawCircle(rawPoints[i], 3.5, fillPaint);
      canvas.drawCircle(rawPoints[i], 3.5, strokePaint);
    }

    final peakPt = rawPoints[activeIdx];
    final outerHalo = Paint()
      ..color = hoverIdx != null ? const Color(0xFFA7F3D0) : const Color(0xFF6FFBBE);
    final innerCenter = Paint()..color = const Color(0xFF005C55);
    canvas.drawCircle(peakPt, hoverIdx != null ? 7.5 : 6.0, outerHalo);
    canvas.drawCircle(peakPt, hoverIdx != null ? 5.0 : 3.5, innerCenter);

    if (hoverTooltip != null && hoverTooltip!.isNotEmpty) {
      final tooltipWidth = (hoverTooltip!.length * 8.0).clamp(100.0, 160.0);
      final tooltipRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            peakPt.dx.clamp(tooltipWidth / 2 + 8, size.width - (tooltipWidth / 2 + 8)),
            (peakPt.dy - 22).clamp(12.0, size.height - 22.0),
          ),
          width: tooltipWidth,
          height: 22,
        ),
        const Radius.circular(5),
      );
      final tooltipPaint = Paint()..color = const Color(0xFF0B1C30);
      canvas.drawRRect(tooltipRect, tooltipPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: hoverTooltip!,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          peakPt.dx.clamp(tooltipWidth / 2 + 8, size.width - (tooltipWidth / 2 + 8)) -
              (textPainter.width / 2),
          (peakPt.dy - 31).clamp(3.0, size.height - 31.0),
        ),
      );
    }
  }

  List<Offset> _pointsFromValues(List<double> values, double scaleX, double scaleY) {
    if (values.length < 2) return const <Offset>[];
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final range = maxValue - minValue;
    return List<Offset>.generate(values.length, (index) {
      final x = 25 + (295 * index / (values.length - 1));
      final ratio = range.abs() < 0.0000001 ? 0.5 : (values[index] - minValue) / range;
      final y = 108 - (ratio * 84);
      return Offset(x * scaleX, y * scaleY);
    }, growable: false);
  }

  @override
  bool shouldRepaint(covariant SalesTrendPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.hoverIdx != hoverIdx || oldDelegate.hoverTooltip != hoverTooltip || oldDelegate.isMonthly != isMonthly;
}
