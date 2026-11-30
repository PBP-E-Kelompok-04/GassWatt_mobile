import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';

class EmissionPage extends StatelessWidget {
  const EmissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Total Emisi',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFF168B61),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: const LeftDrawer(showFeatures: true),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFB7E8B4), Color(0xFFF2F8F1)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Column(
            children: [
              const _EmissionHeader(),
              const SizedBox(height: 12),
              const _EmissionSearchField(),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    const Text(
                      'Mari Kita Lihat Ringkasan Dampak Kamu.',
                      style: TextStyle(
                        color: Color(0xFF133C2B),
                        fontSize: 20,
                        height: 1.08,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _TodayEmissionCard(),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.eco_outlined,
                            title: 'CO₂ berhasil dihemat',
                            value: '48.6 Kg',
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.speed_outlined,
                            title: 'Eco Score',
                            value: '82/100',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.directions_car_outlined,
                            title: 'Emisi Transportasi',
                            value: '48.6 Kg CO₂e/hari',
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.bolt_outlined,
                            title: 'Emisi Perangkat Listrik',
                            value: '48.6 Kg CO₂e/hari',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const _AvoidedEmissionCard(),
                    const SizedBox(height: 14),
                    const Text(
                      'Kamu telah Berhemat Setara dengan...',
                      style: TextStyle(
                        color: Color(0xFF133C2B),
                        fontSize: 16,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Expanded(
                          child: _SavingCard(
                            icon: Icons.park_outlined,
                            title: 'Diserap setara',
                            value: '12 Pohon',
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _SavingCard(
                            icon: Icons.directions_car_outlined,
                            title: 'Perjalanan dihindari',
                            value: '84 Km',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _DailyCarbonChartCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmissionHeader extends StatelessWidget {
  const _EmissionHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.eco, color: Color(0xFF168B61), size: 30),
        SizedBox(width: 6),
        Text(
          'GassWatt',
          style: TextStyle(
            color: Color(0xFF073F31),
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        Spacer(),
        CircleAvatar(
          radius: 16,
          backgroundColor: Color(0xFFCCE6D1),
          child: Icon(Icons.person, color: Color(0xFF168B61), size: 20),
        ),
        SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nama User',
              style: TextStyle(
                color: Color(0xFF073F31),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'nama@ui.ac.id',
              style: TextStyle(color: Color(0xFF607D6C), fontSize: 9),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmissionSearchField extends StatelessWidget {
  const _EmissionSearchField();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8EA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        textAlignVertical: TextAlignVertical.center,
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Search',
          hintStyle: TextStyle(
            color: Color(0xFF52705F),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(Icons.search, color: Color(0xFFA8BCA9), size: 19),
          prefixIconConstraints: BoxConstraints(minWidth: 28, minHeight: 40),
          isDense: true,
        ),
      ),
    );
  }
}

class _TodayEmissionCard extends StatelessWidget {
  const _TodayEmissionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8EF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        children: [
          _IconBubble(icon: Icons.cloud_outlined, size: 44),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Emisi Hari Ini',
                style: TextStyle(
                  color: Color(0xFF668275),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '48.6 Kg',
                style: TextStyle(
                  color: Color(0xFF073F31),
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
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
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8EF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBubble(icon: icon, size: 36),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF668275),
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF073F31),
              fontSize: 17,
              height: 1.1,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvoidedEmissionCard extends StatelessWidget {
  const _AvoidedEmissionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8EF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          _IconBubble(icon: Icons.recycling_outlined, size: 34),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emisi Berhasil dihindari dari Barang Reusable',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF668275),
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '0.01 Kg CO₂e/hari',
                  style: TextStyle(
                    color: Color(0xFF073F31),
                    fontSize: 16,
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
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBF6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _IconBubble(icon: icon, size: 34),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF668275),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF073F31),
                fontSize: 16,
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
        color: Color(0xFFB7E9CD),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.58, color: const Color(0xFF178E69)),
    );
  }
}

class _DailyCarbonChartCard extends StatelessWidget {
  const _DailyCarbonChartCard();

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
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FCF9),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jejak Karbon Harian',
            style: TextStyle(
              color: Color(0xFF0F2922),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'kg CO₂e selama 7 hari terakhir',
            style: TextStyle(
              color: Color(0xFF647B6F),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 120,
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
                    getTooltipColor: (_) => const Color(0xFF073F31),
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
                    color: const Color(0xFF15966A),
                    barWidth: 1.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 2.5,
                          color: const Color(0xFF078B5D),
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
