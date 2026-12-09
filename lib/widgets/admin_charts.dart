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

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBF7),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFB4E8CD), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF073F31).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
                              width: 10,
                              height: 10,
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

/// 2. TREND CHART: Statistik Tren Pengguna & Aktivitas (Interactive Smooth Curve)
class AdminTrendChartCard extends StatefulWidget {
  final List<TrendChartPoint> dailyPoints;
  final List<TrendChartPoint> monthlyPoints;
  final int year;

  const AdminTrendChartCard({
    super.key,
    required this.dailyPoints,
    required this.monthlyPoints,
    this.year = 2026,
  });

  @override
  State<AdminTrendChartCard> createState() => _AdminTrendChartCardState();
}

class _AdminTrendChartCardState extends State<AdminTrendChartCard> {
  String _selectedMode = 'daily';
  int? _touchedIndex;

  List<TrendChartPoint> get _activePoints =>
      _selectedMode == 'daily' ? widget.dailyPoints : widget.monthlyPoints;

  @override
  Widget build(BuildContext context) {
    final points = _activePoints;
    final rawMax = points.isEmpty
        ? 0.0
        : points.map((e) => e.value).reduce(math.max);
    final int yMax = rawMax <= 0 ? 4 : rawMax.ceil();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBF7),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFB4E8CD), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF073F31).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Statistik Tren Pengguna & Aktivitas',
                      style: TextStyle(
                        color: Color(0xFF073F31),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pertumbuhan pengguna aktif dan pencatatan emisi',
                      style: TextStyle(
                        color: Color(0xFF7D9689),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD0DDD6)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedMode,
                    isDense: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF073F31),
                      size: 18,
                    ),
                    style: const TextStyle(
                      color: Color(0xFF073F31),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: 'daily',
                        child: Text('7 Hari Terakhir'),
                      ),
                      DropdownMenuItem(
                        value: 'monthly',
                        child: Text('Tahun ${widget.year} (Bulanan)'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedMode = val;
                          _touchedIndex = null;
                        });
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          if (_touchedIndex != null &&
              _touchedIndex! >= 0 &&
              _touchedIndex! < points.length) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F8EA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${points[_touchedIndex!].label}: '
                '${points[_touchedIndex!].value.toInt()} '
                '${_selectedMode == 'daily' ? 'aktivitas' : 'pengguna'}',
                style: const TextStyle(
                  color: Color(0xFF1F7D47),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (points.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'Belum ada riwayat tren untuk ditampilkan.',
                  style: TextStyle(color: Color(0xFF7D9689)),
                ),
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 170,
                  width: 24,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(5, (i) {
                      final val = (yMax * (4 - i) / 4).round();
                      return Text(
                        '$val',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7D9689),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          void updateTouch(Offset localPos) {
                            if (points.length <= 1) return;
                            final step =
                                constraints.maxWidth / (points.length - 1);
                            final idx = (localPos.dx / step).round().clamp(
                              0,
                              points.length - 1,
                            );
                            setState(() => _touchedIndex = idx);
                          }

                          return GestureDetector(
                            onTapDown: (d) => updateTouch(d.localPosition),
                            onHorizontalDragUpdate: (d) =>
                                updateTouch(d.localPosition),
                            child: SizedBox(
                              height: 170,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _SmoothTrendPainter(
                                  points: points,
                                  yMax: yMax.toDouble(),
                                  touchedIndex: _touchedIndex,
                                ),
                              ),
                            ),
                          );
                        },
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
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF7D9689),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SmoothTrendPainter extends CustomPainter {
  final List<TrendChartPoint> points;
  final double yMax;
  final int? touchedIndex;

  _SmoothTrendPainter({
    required this.points,
    required this.yMax,
    this.touchedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final gridPaint = Paint()
      ..color = const Color(0xFFE3ECE6)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final stepX = points.length == 1
        ? size.width / 2
        : size.width / (points.length - 1);

    final offsets = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1 ? size.width / 2 : i * stepX;
      final ratio = (points[i].value / yMax).clamp(0.0, 1.0);
      final y = size.height - (ratio * (size.height - 12)) - 6;
      offsets.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (int i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF10A828).withValues(alpha: 0.22),
          const Color(0xFF10A828).withValues(alpha: 0.01),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(areaPath, areaPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF10A828)
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, linePaint);

    final dotFill = Paint()..color = const Color(0xFF10A828);
    final dotBorder = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < offsets.length; i++) {
      final radius = touchedIndex == i ? 6.0 : 4.0;
      canvas.drawCircle(offsets[i], radius, dotFill);
      canvas.drawCircle(offsets[i], radius, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _SmoothTrendPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.yMax != yMax ||
      oldDelegate.touchedIndex != touchedIndex;
}
