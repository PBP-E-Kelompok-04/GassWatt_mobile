import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';

class _EmissionColors {
  static const primaryGreen = Color(0xFF198754);
  static const darkGreen = Color(0xFF0E4D2D);
  static const iconCircle = Color(0xFFC6EBC9);
  static const textDark = Color(0xFF1F2D24);
}

class EmissionPage extends StatelessWidget {
  const EmissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Total Emisi',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _EmissionColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: const LeftDrawer(showFeatures: true),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 360;
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE4F6E8), Color(0xFFC5EBC9)],
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 14 : 20,
                vertical: compact ? 14 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _EmissionHeader(compact: compact),
                  SizedBox(height: compact ? 18 : 22),
                  Text(
                    'Mari Kita Lihat Ringkasan\nDampak Kamu.',
                    style: TextStyle(
                      color: _EmissionColors.textDark,
                      fontSize: compact ? 20 : 23,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: compact ? 14 : 18),
                  _TodayEmissionCard(compact: compact),
                  SizedBox(height: compact ? 12 : 14),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.eco_outlined,
                          title: 'CO₂ berhasil\ndihemat',
                          value: '48.6 Kg',
                          compact: compact,
                        ),
                      ),
                      SizedBox(width: compact ? 10 : 14),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.speed_outlined,
                          title: 'Eco Score',
                          value: '82/100',
                          compact: compact,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 12 : 14),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.local_shipping_outlined,
                          title: 'Emisi Transportasi',
                          value: '48.6 Kg CO₂e/\nhari',
                          compact: compact,
                        ),
                      ),
                      SizedBox(width: compact ? 10 : 14),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.bolt_outlined,
                          title: 'Emisi Perangkat\nListrik',
                          value: '48.6 Kg CO₂e/\nhari',
                          compact: compact,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 12 : 14),
                  _AvoidedEmissionCard(compact: compact),
                  SizedBox(height: compact ? 20 : 24),
                  Text(
                    'Kamu telah Berhemat Setara\ndengan...',
                    style: TextStyle(
                      color: _EmissionColors.textDark,
                      fontSize: compact ? 17 : 19,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 14),
                  Row(
                    children: [
                      Expanded(
                        child: _SavingCard(
                          icon: Icons.park_outlined,
                          title: 'Diserap setara',
                          value: '12 Pohon',
                          compact: compact,
                        ),
                      ),
                      SizedBox(width: compact ? 10 : 14),
                      Expanded(
                        child: _SavingCard(
                          icon: Icons.local_shipping_outlined,
                          title: 'Perjalanan dihindari',
                          value: '84 Km',
                          compact: compact,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 14 : 18),
                  _DailyCarbonChartCard(compact: compact),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmissionHeader extends StatelessWidget {
  const _EmissionHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(compact ? 6 : 8),
                    decoration: const BoxDecoration(
                      color: _EmissionColors.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.eco_outlined,
                      color: Colors.white,
                      size: compact ? 20 : 22,
                    ),
                  ),
                  SizedBox(width: compact ? 7 : 10),
                  Text(
                    'GassWatt',
                    style: TextStyle(
                      color: _EmissionColors.darkGreen,
                      fontSize: compact ? 16 : 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: compact ? 16 : 20,
                    backgroundColor: const Color(0xFFD8E1D9),
                    child: Icon(
                      Icons.person,
                      color: _EmissionColors.primaryGreen,
                      size: compact ? 20 : 24,
                    ),
                  ),
                  SizedBox(width: compact ? 6 : 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nama User',
                        style: TextStyle(
                          color: _EmissionColors.darkGreen,
                          fontSize: compact ? 11 : 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'hannah@ui.ac.id',
                        style: TextStyle(
                          color: const Color(0xFF638071),
                          fontSize: compact ? 9 : 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayEmissionCard extends StatelessWidget {
  const _TodayEmissionCard({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 18,
        vertical: compact ? 14 : 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C0E4D2D),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          _IconBubble(icon: Icons.cloud_outlined, size: compact ? 52 : 60),
          SizedBox(width: compact ? 12 : 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emisi Hari Ini',
                  style: TextStyle(
                    color: Color(0xFF5D796A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '48.6 Kg',
                  style: TextStyle(
                    color: _EmissionColors.darkGreen,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.compact,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 116 : 126,
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0E4D2D),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBubble(icon: icon, size: compact ? 32 : 40),
              SizedBox(width: compact ? 5 : 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF5D796A),
                    fontSize: compact ? 10 : 12,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: _EmissionColors.darkGreen,
                fontSize: compact ? 16 : 20,
                height: 1.1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvoidedEmissionCard extends StatelessWidget {
  const _AvoidedEmissionCard({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 12 : 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0E4D2D),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _IconBubble(icon: Icons.recycling_outlined, size: compact ? 42 : 52),
          SizedBox(width: compact ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emisi Berhasil dihindari dari Barang Reusable',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF5D796A),
                    fontSize: compact ? 11 : 13,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '0.01 Kg CO₂e/hari',
                  style: TextStyle(
                    color: _EmissionColors.darkGreen,
                    fontSize: compact ? 15 : 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SavingCard extends StatelessWidget {
  const _SavingCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.compact,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 126 : 144),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 12 : 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0E4D2D),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _IconBubble(icon: icon, size: compact ? 42 : 52),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF5D796A),
              fontSize: compact ? 10 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: _EmissionColors.darkGreen,
                fontSize: compact ? 16 : 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: _EmissionColors.iconCircle,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.58, color: _EmissionColors.primaryGreen),
    );
  }
}

class _DailyCarbonChartCard extends StatelessWidget {
  const _DailyCarbonChartCard({required this.compact});

  final bool compact;

  static const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const values = [0.2, 0.18, 0.35, 0.8, 1.15, 1.05, 1.4];

  @override
  Widget build(BuildContext context) {
    final spots = List.generate(
      values.length,
      (index) => FlSpot(index.toDouble(), values[index]),
    );
    final highestValue = values.reduce(math.max);
    final maxY = highestValue <= 1.4
        ? 1.6
        : ((highestValue / 0.2).ceil() * 0.2) + 0.2;
    final maxX = (values.length - 1).toDouble();

    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 18,
        compact ? 14 : 18,
        compact ? 14 : 18,
        compact ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0E4D2D),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jejak Karbon Harian',
            style: TextStyle(
              color: _EmissionColors.textDark,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'kg CO₂e selama 7 hari terakhir',
            style: TextStyle(
              color: Color(0xFF647B6F),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: compact ? 120 : 150,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: maxX,
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: Color(0xFFE7F0E9), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => _EmissionColors.darkGreen,
                    getTooltipItems: (touchedSpots) => touchedSpots.map((spot) {
                      final index = spot.x.round();
                      final label = labels[index];
                      return LineTooltipItem(
                        '$label\n${spot.y.toStringAsFixed(2)} kg CO₂e',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.25,
                    color: _EmissionColors.primaryGreen,
                    barWidth: 1.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 2.5,
                          color: _EmissionColors.primaryGreen,
                          strokeWidth: 0,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
