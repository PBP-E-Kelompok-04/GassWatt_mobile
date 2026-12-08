import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/services/emission_api_client.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class _EmissionColors {
  static const primaryGreen = Color(0xFF198754);
  static const darkGreen = Color(0xFF0E4D2D);
  static const iconCircle = Color(0xFFC6EBC9);
  static const textDark = Color(0xFF1F2D24);
}

class _EmissionDataNotice extends StatelessWidget {
  const _EmissionDataNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFF9B1C1C), fontSize: 13),
      ),
    );
  }
}

class EmissionPage extends StatefulWidget {
  const EmissionPage({super.key, this.apiClient});

  final EmissionApiClient? apiClient;

  @override
  State<EmissionPage> createState() => _EmissionPageState();
}

class _EmissionPageState extends State<EmissionPage> {
  static const _requiredDashboardFields = [
    'today_emission',
    'co2_saved',
    'eco_score',
    'transport_emission_today',
    'electricity_emission_today',
    'reusable_emission_saved_today',
    'trees_saved',
    'avoided_km',
  ];

  late final EmissionApiClient _apiClient;

  Map<String, dynamic>? emissionData;
  String? emissionError;
  Map<String, dynamic>? emissionChart;
  String? emissionChartError;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? EmissionApiClient();
    final token = context.read<AuthState>().token;
    if (token == null) {
      throw StateError('EmissionPage requires an authenticated session.');
    }
    _loadDashboardAndChart(token);
  }

  Future<void> _loadDashboardAndChart(String token) async {
    await _loadEmissionData(token);
    await _loadEmissionChart(token);
  }

  Future<void> _loadEmissionData(String token) async {
    try {
      final data = await _apiClient.getEmissionDashboard(token: token);
      if (!mounted) return;
      setState(() {
        emissionData = data;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        emissionError = error is ApiException
            ? 'Gagal memuat dashboard (HTTP ${error.statusCode}).'
            : 'Gagal memuat dashboard: $error';
      });
    }
  }

  Future<void> _loadEmissionChart(String token) async {
    try {
      final data = await _apiClient.getEmissionChart(token: token);
      if (!mounted) return;
      setState(() {
        emissionChart = data;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        emissionChartError = error is ApiException
            ? 'Gagal memuat grafik (HTTP ${error.statusCode}).'
            : 'Gagal memuat grafik: $error';
      });
    }
  }

  Map<String, dynamic> get _dashboardData {
    final response = emissionData;
    if (response == null) return const <String, dynamic>{};

    final data = response['data'];
    return data is Map<String, dynamic> ? data : response;
  }

  List<String> get _missingDashboardFields => _requiredDashboardFields
      .where((field) => !_dashboardData.containsKey(field))
      .toList();

  num _numberFromData(String key) {
    final value = _dashboardData[key];
    if (value is num) return value;
    if (value is String) return num.tryParse(value) ?? 0;
    return 0;
  }

  double get todayEmission => _numberFromData('today_emission').toDouble();
  double get total7Days => _numberFromData('total_7days_emission').toDouble();
  double get co2Saved => _numberFromData('co2_saved').toDouble();
  int get ecoScore => _numberFromData('eco_score').toInt();
  int get treesSaved => _numberFromData('trees_saved').toInt();
  double get avoidedKm => _numberFromData('avoided_km').toDouble();
  double get transportToday =>
      _numberFromData('transport_emission_today').toDouble();
  double get electricityToday =>
      _numberFromData('electricity_emission_today').toDouble();
  double get reusableSavedToday =>
      _numberFromData('reusable_emission_saved_today').toDouble();

  Map<String, dynamic> get _chartResponseData {
    final response = emissionChart;
    if (response == null) return const <String, dynamic>{};

    final data = response['data'];
    return data is Map<String, dynamic> ? data : response;
  }

  List<String> get chartLabels {
    final labels = _chartResponseData['labels'];
    if (labels is! List) return const [];
    return labels.map((label) => label.toString()).toList();
  }

  List<double> get chartValues {
    final datasets = _chartResponseData['datasets'];
    if (datasets is! List || datasets.isEmpty) return const [];

    final firstDataset = datasets.first;
    if (firstDataset is! Map<String, dynamic>) return const [];

    final values = firstDataset['data'];
    if (values is! List) return const [];

    return values.map(_chartNumber).toList();
  }

  double _chartNumber(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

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
                  if (emissionData == null && emissionError == null)
                    const Center(child: CircularProgressIndicator())
                  else if (emissionError != null)
                    _EmissionDataNotice(message: emissionError!)
                  else if (_missingDashboardFields.isNotEmpty)
                    _EmissionDataNotice(
                      message:
                          'Field dashboard tidak ditemukan: '
                          '${_missingDashboardFields.join(', ')}. '
                          'Field yang diterima: ${_dashboardData.keys.join(', ')}',
                    )
                  else ...[
                    _TodayEmissionCard(
                      compact: compact,
                      emission: todayEmission,
                    ),
                    SizedBox(height: compact ? 12 : 14),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.eco_outlined,
                            title: 'CO₂ berhasil\ndihemat',
                            value: '${co2Saved.toStringAsFixed(2)} Kg',
                            compact: compact,
                          ),
                        ),
                        SizedBox(width: compact ? 10 : 14),
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.speed_outlined,
                            title: 'Eco Score',
                            value: '$ecoScore/100',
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
                            value:
                                '${transportToday.toStringAsFixed(2)} Kg CO₂e/\nhari',
                            compact: compact,
                          ),
                        ),
                        SizedBox(width: compact ? 10 : 14),
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.bolt_outlined,
                            title: 'Emisi Perangkat\nListrik',
                            value:
                                '${electricityToday.toStringAsFixed(2)} Kg CO₂e/\nhari',
                            compact: compact,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 12 : 14),
                    _AvoidedEmissionCard(
                      compact: compact,
                      emission: reusableSavedToday,
                    ),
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
                            value: '$treesSaved Pohon',
                            compact: compact,
                          ),
                        ),
                        SizedBox(width: compact ? 10 : 14),
                        Expanded(
                          child: _SavingCard(
                            icon: Icons.local_shipping_outlined,
                            title: 'Perjalanan dihindari',
                            value: '${avoidedKm.toStringAsFixed(2)} Km',
                            compact: compact,
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: compact ? 14 : 18),
                  _DailyCarbonChartCard(
                    compact: compact,
                    labels: chartLabels,
                    values: chartValues,
                    isLoading:
                        emissionChart == null && emissionChartError == null,
                    error: emissionChartError,
                  ),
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
  const _TodayEmissionCard({required this.compact, required this.emission});

  final bool compact;
  final double emission;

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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Emisi Hari Ini',
                  style: TextStyle(
                    color: Color(0xFF5D796A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${emission.toStringAsFixed(2)} Kg',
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
  const _AvoidedEmissionCard({required this.compact, required this.emission});

  final bool compact;
  final double emission;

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
                const SizedBox(height: 2),
                Text(
                  '${emission.toStringAsFixed(2)} Kg CO₂e/hari',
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
  const _DailyCarbonChartCard({
    required this.compact,
    required this.labels,
    required this.values,
    required this.isLoading,
    this.error,
  });

  final bool compact;
  final List<String> labels;
  final List<double> values;
  final bool isLoading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final hasData = values.isNotEmpty;
    final chartLabels = List.generate(
      values.length,
      (index) => index < labels.length ? labels[index] : '${index + 1}',
    );
    final spots = List.generate(
      values.length,
      (index) => FlSpot(index.toDouble(), values[index]),
    );
    final highestValue = hasData ? values.reduce(math.max) : 0.0;
    final maxY = !hasData || highestValue <= 1.4
        ? 1.6
        : ((highestValue / 0.2).ceil() * 0.2) + 0.2;
    final maxX = hasData ? (values.length - 1).toDouble() : 0.0;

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
            child: hasData
                ? LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: maxX,
                      minY: 0,
                      maxY: maxY,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: Color(0xFFE7F0E9),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) => _EmissionColors.darkGreen,
                          getTooltipItems: (touchedSpots) => touchedSpots.map((
                            spot,
                          ) {
                            final index = spot.x.round();
                            final label = chartLabels[index];
                            return LineTooltipItem(
                              '$label\n${spot.y.toStringAsFixed(3)} kg CO₂e',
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
                  )
                : Center(
                    child: Text(
                      error ??
                          (isLoading
                              ? 'Memuat data grafik...'
                              : 'Data grafik belum tersedia'),
                      style: const TextStyle(
                        color: Color(0xFF647B6F),
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
