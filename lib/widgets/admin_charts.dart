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

/// 1. DONUT CHART: Kategori Emisi Terbesar (Complete Interactive Prototype)
class AdminDonutChartCard extends StatefulWidget {
  final List<CategoryChartItem> items;

  const AdminDonutChartCard({super.key, required this.items});

  @override
  State<AdminDonutChartCard> createState() => _AdminDonutChartCardState();
}

class _AdminDonutChartCardState extends State<AdminDonutChartCard> {
  int? _hoveredIndex;
  Offset? _pointerPos;

  List<CategoryChartItem> get _normalizedItems {
    double listrik = 0;
    double transport = 0;
    double reusable = 0;

    for (final item in widget.items) {
      final lower = item.label.toLowerCase();
      if (lower.contains('listrik') || lower.contains('electric')) {
        listrik += item.value;
      } else if (lower.contains('transport') || lower.contains('kendaraan')) {
        transport += item.value;
      } else {
        reusable += item.value;
      }
    }

    return [
      CategoryChartItem(
        label: 'Perangkat Listrik',
        value: listrik,
        color: const Color(0xFF00991F), // Hijau
      ),
      CategoryChartItem(
        label: 'Transportasi',
        value: transport,
        color: const Color(0xFF0284C7), // Biru
      ),
      CategoryChartItem(
        label: 'Barang Reusable',
        value: reusable,
        color: const Color(0xFFF59E0B), // Oranye
      ),
    ];
  }

  void _updateHover(Offset localPos, Size size, double total) {
    if (total <= 0) return;

    final items = _normalizedItems;
    final center = Offset(size.width / 2, size.height / 2);
    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;
    final dist = math.sqrt(dx * dx + dy * dy);

    final outerRadius = math.min(size.width, size.height) / 2 - 6;
    const strokeWidth = 28.0;
    final innerRadius = outerRadius - strokeWidth;

    if (dist < innerRadius - 6 || dist > outerRadius + 6) {
      if (_hoveredIndex != null) {
        setState(() {
          _hoveredIndex = null;
          _pointerPos = null;
        });
      }
      return;
    }

    double angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    double currentStart = 0;
    int? foundIndex;
    for (int i = 0; i < items.length; i++) {
      final val = items[i].value;
      if (val <= 0) continue;
      final sweep = (val / total) * 2 * math.pi;
      if (angle >= currentStart && angle <= currentStart + sweep) {
        foundIndex = i;
        break;
      }
      currentStart += sweep;
    }

    if (_hoveredIndex != foundIndex || _pointerPos != localPos) {
      setState(() {
        _hoveredIndex = foundIndex;
        _pointerPos = foundIndex != null ? localPos : null;
      });
    }
  }

  void _focusSliceFromLegend(int index, double total) {
    final items = _normalizedItems;
    if (total <= 0 || items[index].value <= 0) return;

    double startAngle = -math.pi / 2;
    for (int i = 0; i < index; i++) {
      startAngle += (items[i].value / total) * 2 * math.pi;
    }
    final sweep = (items[index].value / total) * 2 * math.pi;
    final midAngle = startAngle + sweep / 2;

    const size = 216.0;
    const radius = size / 2 - 20;
    final anchor = Offset(
      size / 2 + radius * math.cos(midAngle),
      size / 2 + radius * math.sin(midAngle),
    );

    setState(() {
      _hoveredIndex = index;
      _pointerPos = anchor;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _normalizedItems;
    final total = items.fold<double>(0, (sum, item) => sum + item.value);

    return Container(
      padding: const EdgeInsets.all(22),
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
          const Text(
            'Kategori Emisi Terbesar',
            style: TextStyle(
              color: Color(0xFF073F31),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          if (total <= 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'Belum ada data emisi per kategori.',
                  style: TextStyle(color: Color(0xFF7D9689)),
                ),
              ),
            )
          else ...[
            Center(
              child: SizedBox(
                width: 216,
                height: 216,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onHover: (e) => _updateHover(
                    e.localPosition,
                    const Size(216, 216),
                    total,
                  ),
                  onExit: (_) => setState(() {
                    _hoveredIndex = null;
                    _pointerPos = null;
                  }),
                  child: GestureDetector(
                    onTapDown: (d) => _updateHover(
                      d.localPosition,
                      const Size(216, 216),
                      total,
                    ),
                    onPanUpdate: (d) => _updateHover(
                      d.localPosition,
                      const Size(216, 216),
                      total,
                    ),
                    child: CustomPaint(
                      painter: _DonutPainter(
                        items: items,
                        total: total,
                        hoveredIndex: _hoveredIndex,
                        pointerPos: _pointerPos,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final pct = total > 0 ? (item.value / total * 100) : 0.0;
                  final isSelected = _hoveredIndex == index;

                  return MouseRegion(
                    cursor: item.value > 0
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                    onEnter: (_) => _focusSliceFromLegend(index, total),
                    onExit: (_) => setState(() {
                      _hoveredIndex = null;
                      _pointerPos = null;
                    }),
                    child: GestureDetector(
                      onTap: () => _focusSliceFromLegend(index, total),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? item.color.withValues(alpha: 0.12)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? item.color
                                : const Color(0xFFDCE8E1),
                            width: isSelected ? 1.4 : 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 11,
                              height: 11,
                              decoration: BoxDecoration(
                                color: item.color,
                                borderRadius: BorderRadius.circular(3.5),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              item.label,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F382D),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '(${pct.toStringAsFixed(0)}%)',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6B8578),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<CategoryChartItem> items;
  final double total;
  final int? hoveredIndex;
  final Offset? pointerPos;

  _DonutPainter({
    required this.items,
    required this.total,
    this.hoveredIndex,
    this.pointerPos,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 28.0;
    final radius =
        math.min(size.width, size.height) / 2 - (strokeWidth / 2) - 6;

    double startAngle = -math.pi / 2;
    final activeItemsCount = items.where((e) => e.value > 0).length;

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.value <= 0) continue;

      final sweepAngle = (item.value / total) * 2 * math.pi;
      final isHovered = hoveredIndex == i;
      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHovered ? strokeWidth + 5 : strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      if (activeItemsCount > 1) {
        final sepStart = Offset(
          center.dx + (radius - strokeWidth / 2) * math.cos(startAngle),
          center.dy + (radius - strokeWidth / 2) * math.sin(startAngle),
        );
        final sepEnd = Offset(
          center.dx + (radius + strokeWidth / 2) * math.cos(startAngle),
          center.dy + (radius + strokeWidth / 2) * math.sin(startAngle),
        );
        canvas.drawLine(
          sepStart,
          sepEnd,
          Paint()
            ..color = Colors.white
            ..strokeWidth = 2.0,
        );
      }

      startAngle += sweepAngle;
    }

    final captionPainter = TextPainter(
      text: const TextSpan(
        text: 'Total Emisi',
        style: TextStyle(
          color: Color(0xFF7D9689),
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final totalPainter = TextPainter(
      text: TextSpan(
        text: '${total.toStringAsFixed(2)} kg',
        style: const TextStyle(
          color: Color(0xFF073F31),
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final unitPainter = TextPainter(
      text: const TextSpan(
        text: 'CO₂e',
        style: TextStyle(
          color: Color(0xFF5D7268),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final totalTextHeight =
        captionPainter.height +
        2 +
        totalPainter.height +
        1 +
        unitPainter.height;
    final topY = center.dy - totalTextHeight / 2;

    captionPainter.paint(
      canvas,
      Offset(center.dx - captionPainter.width / 2, topY),
    );
    totalPainter.paint(
      canvas,
      Offset(
        center.dx - totalPainter.width / 2,
        topY + captionPainter.height + 2,
      ),
    );
    unitPainter.paint(
      canvas,
      Offset(
        center.dx - unitPainter.width / 2,
        topY + captionPainter.height + 2 + totalPainter.height + 1,
      ),
    );

    if (hoveredIndex != null &&
        hoveredIndex! >= 0 &&
        hoveredIndex! < items.length &&
        pointerPos != null) {
      _drawDonutTooltip(canvas, size, pointerPos!, items[hoveredIndex!]);
    }
  }

  void _drawDonutTooltip(
    Canvas canvas,
    Size size,
    Offset anchor,
    CategoryChartItem item,
  ) {
    final titlePainter = TextPainter(
      text: TextSpan(
        text: item.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final valuePainter = TextPainter(
      text: TextSpan(
        text: '${item.label}: ${item.value.toStringAsFixed(2)} kg CO₂e',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const padH = 12.0;
    const padV = 9.0;
    const swatchSize = 11.0;
    const swatchGap = 7.0;
    const rowGap = 5.0;
    const arrowSize = 6.0;

    final secondRowWidth = swatchSize + swatchGap + valuePainter.width;
    final boxWidth = math.max(titlePainter.width, secondRowWidth) + (padH * 2);
    final boxHeight =
        titlePainter.height + rowGap + valuePainter.height + (padV * 2);

    final bool placeBelow = anchor.dy < boxHeight + 16;

    const minLeft = -24.0;
    final maxLeft = math.max(minLeft, size.width - boxWidth + 24.0);
    final boxLeft = (anchor.dx - boxWidth / 2).clamp(minLeft, maxLeft);

    final maxTop = math.max(0.0, size.height - boxHeight);
    final boxTop = placeBelow
        ? (anchor.dy + 12).clamp(0.0, maxTop)
        : (anchor.dy - boxHeight - 12).clamp(0.0, maxTop);

    final boxRect = Rect.fromLTWH(boxLeft, boxTop, boxWidth, boxHeight);
    final rrect = RRect.fromRectAndRadius(boxRect, const Radius.circular(8));

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.24)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(rrect.shift(const Offset(0, 2)), shadowPaint);

    final bgPaint = Paint()..color = const Color(0xFF2B2B2B);
    canvas.drawRRect(rrect, bgPaint);

    final tipX = anchor.dx.clamp(boxLeft + 12, boxLeft + boxWidth - 12);
    final arrowPath = Path();
    if (placeBelow) {
      arrowPath
        ..moveTo(tipX, boxTop - arrowSize)
        ..lineTo(tipX - arrowSize, boxTop)
        ..lineTo(tipX + arrowSize, boxTop)
        ..close();
    } else {
      arrowPath
        ..moveTo(tipX, boxTop + boxHeight + arrowSize)
        ..lineTo(tipX - arrowSize, boxTop + boxHeight)
        ..lineTo(tipX + arrowSize, boxTop + boxHeight)
        ..close();
    }
    canvas.drawPath(arrowPath, bgPaint);

    final titleOffset = Offset(boxLeft + padH, boxTop + padV);
    titlePainter.paint(canvas, titleOffset);

    final secondRowTop = titleOffset.dy + titlePainter.height + rowGap;
    final swatchTop = secondRowTop + (valuePainter.height - swatchSize) / 2;
    final swatchRect = Rect.fromLTWH(
      boxLeft + padH,
      swatchTop,
      swatchSize,
      swatchSize,
    );

    canvas.drawRect(swatchRect, Paint()..color = item.color);
    canvas.drawRect(
      swatchRect,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    valuePainter.paint(
      canvas,
      Offset(swatchRect.right + swatchGap, secondRowTop),
    );
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.items != items ||
      oldDelegate.total != total ||
      oldDelegate.hoveredIndex != hoveredIndex ||
      oldDelegate.pointerPos != pointerPos;
}

/// 2. TREND CHART: Statistik Tren Pengguna & Aktivitas (Interactive Smooth Curve + Floating Tooltip)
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
          const SizedBox(height: 22),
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
                  height: 180,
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
                          void updateIndex(Offset localPos) {
                            if (points.isEmpty) return;
                            if (points.length == 1) {
                              if (_touchedIndex != 0) {
                                setState(() => _touchedIndex = 0);
                              }
                              return;
                            }
                            final step =
                                constraints.maxWidth / (points.length - 1);
                            final idx = (localPos.dx / step).round().clamp(
                              0,
                              points.length - 1,
                            );
                            if (_touchedIndex != idx) {
                              setState(() => _touchedIndex = idx);
                            }
                          }

                          return MouseRegion(
                            cursor: SystemMouseCursors.click,
                            onHover: (event) =>
                                updateIndex(event.localPosition),
                            onExit: (_) => setState(() => _touchedIndex = null),
                            child: GestureDetector(
                              onTapDown: (d) => updateIndex(d.localPosition),
                              onHorizontalDragUpdate: (d) =>
                                  updateIndex(d.localPosition),
                              child: SizedBox(
                                height: 180,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _SmoothTrendPainter(
                                    points: points,
                                    yMax: yMax.toDouble(),
                                    touchedIndex: _touchedIndex,
                                    metricPrefix: _selectedMode == 'daily'
                                        ? 'Aktivitas Harian'
                                        : 'Pengguna Aktif',
                                  ),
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
  final String metricPrefix;

  _SmoothTrendPainter({
    required this.points,
    required this.yMax,
    required this.metricPrefix,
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

    if (touchedIndex != null &&
        touchedIndex! >= 0 &&
        touchedIndex! < points.length) {
      _drawFloatingTooltip(
        canvas,
        size,
        offsets[touchedIndex!],
        points[touchedIndex!],
      );
    }
  }

  void _drawFloatingTooltip(
    Canvas canvas,
    Size size,
    Offset anchor,
    TrendChartPoint point,
  ) {
    final titlePainter = TextPainter(
      text: TextSpan(
        text: point.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final valuePainter = TextPainter(
      text: TextSpan(
        text: '$metricPrefix: ${point.value.toInt()}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const padH = 12.0;
    const padV = 9.0;
    const swatchSize = 11.0;
    const swatchGap = 7.0;
    const rowGap = 5.0;
    const arrowSize = 6.0;

    final secondRowWidth = swatchSize + swatchGap + valuePainter.width;
    final boxWidth = math.max(titlePainter.width, secondRowWidth) + (padH * 2);
    final boxHeight =
        titlePainter.height + rowGap + valuePainter.height + (padV * 2);

    final bool placeBelow =
        anchor.dy < boxHeight + 14 && anchor.dx > size.width * 0.55;

    double boxLeft;
    double boxTop;

    if (placeBelow) {
      boxLeft = (anchor.dx - boxWidth + 14).clamp(0.0, size.width - boxWidth);
      boxTop = (anchor.dy + 12).clamp(0.0, size.height - boxHeight);
    } else if (anchor.dx > boxWidth + 20) {
      boxLeft = anchor.dx - boxWidth - 12;
      boxTop = (anchor.dy - boxHeight / 2).clamp(0.0, size.height - boxHeight);
    } else {
      boxLeft = (anchor.dx + 12).clamp(0.0, size.width - boxWidth);
      boxTop = (anchor.dy - boxHeight / 2).clamp(0.0, size.height - boxHeight);
    }

    final boxRect = Rect.fromLTWH(boxLeft, boxTop, boxWidth, boxHeight);
    final rrect = RRect.fromRectAndRadius(boxRect, const Radius.circular(8));

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(rrect.shift(const Offset(0, 2)), shadowPaint);

    final bgPaint = Paint()..color = const Color(0xFF2B2B2B);
    canvas.drawRRect(rrect, bgPaint);

    final arrowPath = Path();
    if (placeBelow) {
      final tipX = anchor.dx.clamp(boxLeft + 10, boxLeft + boxWidth - 10);
      arrowPath
        ..moveTo(tipX, boxTop - arrowSize)
        ..lineTo(tipX - arrowSize, boxTop)
        ..lineTo(tipX + arrowSize, boxTop)
        ..close();
    } else if (boxLeft < anchor.dx) {
      final tipY = anchor.dy.clamp(boxTop + 10, boxTop + boxHeight - 10);
      arrowPath
        ..moveTo(boxLeft + boxWidth + arrowSize, tipY)
        ..lineTo(boxLeft + boxWidth, tipY - arrowSize)
        ..lineTo(boxLeft + boxWidth, tipY + arrowSize)
        ..close();
    } else {
      final tipY = anchor.dy.clamp(boxTop + 10, boxTop + boxHeight - 10);
      arrowPath
        ..moveTo(boxLeft - arrowSize, tipY)
        ..lineTo(boxLeft, tipY - arrowSize)
        ..lineTo(boxLeft, tipY + arrowSize)
        ..close();
    }
    canvas.drawPath(arrowPath, bgPaint);

    final titleOffset = Offset(boxLeft + padH, boxTop + padV);
    titlePainter.paint(canvas, titleOffset);

    final secondRowTop = titleOffset.dy + titlePainter.height + rowGap;
    final swatchTop = secondRowTop + (valuePainter.height - swatchSize) / 2;
    final swatchRect = Rect.fromLTWH(
      boxLeft + padH,
      swatchTop,
      swatchSize,
      swatchSize,
    );

    canvas.drawRect(swatchRect, Paint()..color = const Color(0xFF10A828));
    canvas.drawRect(
      swatchRect,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    valuePainter.paint(
      canvas,
      Offset(swatchRect.right + swatchGap, secondRowTop),
    );
  }

  @override
  bool shouldRepaint(covariant _SmoothTrendPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.yMax != yMax ||
      oldDelegate.touchedIndex != touchedIndex ||
      oldDelegate.metricPrefix != metricPrefix;
}
