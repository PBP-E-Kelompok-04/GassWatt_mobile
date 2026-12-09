import 'dart:math' as math;

import 'package:flutter/material.dart';

class CategoryChartItem {
  final String label;
  final double value;
  final Color color;

  const CategoryChartItem({
    required this.label,
    required this.value,
    required this.color,
  });
}

class TrendChartPoint {
  final String label;
  final double value;

  const TrendChartPoint({required this.label, required this.value});
}

/// 1. DONUT CHART: Proporsi Emisi per Kategori
class AdminDonutChartCard extends StatelessWidget {
  final List<CategoryChartItem> items;

  const AdminDonutChartCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final total = items.fold<double>(0, (sum, item) => sum + item.value);

    return Card(
      color: const Color(0xFFF9FCF9),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.donut_large_outlined,
                  color: Color(0xFF073F31),
                  size: 26,
                ),
                SizedBox(width: 8),
                Text(
                  'Proporsi Emisi Kategori',
                  style: TextStyle(
                    color: Color(0xFF073F31),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Distribusi kontribusi emisi karbon dari seluruh aktivitas pengguna.',
              style: TextStyle(
                color: Color(0xFF7D9689),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            if (total <= 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Belum ada data emisi per kategori.',
                    style: TextStyle(color: Color(0xFF7D9689)),
                  ),
                ),
              )
            else
              Row(
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: CustomPaint(
                      painter: _DonutPainter(items: items, total: total),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF7D9689),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${total.toStringAsFixed(1)} kg',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF133C2B),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: items.map((item) {
                        final pct = total > 0 ? (item.value / total) * 100 : 0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: item.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF133C2B),
                                  ),
                                ),
                              ),
                              Text(
                                '${pct.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF7D9689),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<CategoryChartItem> items;
  final double total;

  _DonutPainter({required this.items, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    const strokeWidth = 22.0;

    double startAngle = -math.pi / 2;

    for (final item in items) {
      if (item.value <= 0) continue;
      final sweepAngle = (item.value / total) * 2 * math.pi;
      final paint = Paint()
        ..color = item.color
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
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.items != items || oldDelegate.total != total;
}

/// 2. TREND CHART: Tren Emisi Keseluruhan (Area Line Chart)
class AdminTrendChartCard extends StatelessWidget {
  final List<TrendChartPoint> points;

  const AdminTrendChartCard({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    final hasData = points.any((p) => p.value > 0);

    return Card(
      color: const Color(0xFFF9FCF9),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.show_chart_rounded,
                  color: Color(0xFF073F31),
                  size: 26,
                ),
                SizedBox(width: 8),
                Text(
                  'Tren Emisi Keseluruhan',
                  style: TextStyle(
                    color: Color(0xFF073F31),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Grafik perkembangan total emisi karbon tercatat (kg CO₂e).',
              style: TextStyle(
                color: Color(0xFF7D9689),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            if (points.isEmpty || !hasData)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'Belum ada riwayat tren emisi untuk ditampilkan.',
                    style: TextStyle(color: Color(0xFF7D9689)),
                  ),
                ),
              )
            else ...[
              SizedBox(
                height: 170,
                width: double.infinity,
                child: CustomPaint(painter: _TrendLinePainter(points: points)),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: points
                    .map(
                      (p) => Expanded(
                        child: Text(
                          p.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7D9689),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  final List<TrendChartPoint> points;

  _TrendLinePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final maxVal = points.map((e) => e.value).reduce(math.max);
    final safeMax = maxVal <= 0 ? 1.0 : maxVal * 1.15;

    final gridPaint = Paint()
      ..color = const Color(0xFFDCE8E0)
      ..strokeWidth = 1;

    for (int i = 0; i <= 3; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final stepX = points.length == 1
        ? size.width / 2
        : size.width / (points.length - 1);

    final offsets = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1 ? size.width / 2 : i * stepX;
      final normalizedY = points[i].value / safeMax;
      final y = size.height - (normalizedY * (size.height - 16)) - 8;
      offsets.add(Offset(x, y));
    }

    final areaPath = Path()..moveTo(offsets.first.dx, size.height);
    for (final pt in offsets) {
      areaPath.lineTo(pt.dx, pt.dy);
    }
    areaPath
      ..lineTo(offsets.last.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF1F7A54).withValues(alpha: 0.28),
          const Color(0xFF1F7A54).withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(areaPath, areaPaint);

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (int i = 1; i < offsets.length; i++) {
      linePath.lineTo(offsets[i].dx, offsets[i].dy);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF133C2B)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    final dotFill = Paint()..color = const Color(0xFF133C2B);
    final dotBorder = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final pt in offsets) {
      canvas.drawCircle(pt, 4.5, dotFill);
      canvas.drawCircle(pt, 4.5, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) =>
      oldDelegate.points != points;
}
