import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/dashboard_api_client.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.apiClient});

  final DashboardApiClient? apiClient;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const _primaryGreen = Color(0xFF198754);
  late final DashboardApiClient _apiClient;
  late final Future<Map<String, dynamic>> _weeklyTargetFuture;
  late final Future<List<String>> _recommendationsFuture;
  late final Map<String, dynamic> chartData;
  static const String token = String.fromEnvironment('ELECTRICITY_TEST_TOKEN');

  String? error;
  bool isLoading = false;
  double todaykWh = 0.0;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? DashboardApiClient();
    final token = context.read<AuthState>().token;
    if (token == null) {
      throw StateError('DashboardPage requires an authenticated session.');
    }
    _weeklyTargetFuture = _apiClient.getWeeklyTarget(token: token);
    _recommendationsFuture = _weeklyTargetFuture.then(
      (_) => _apiClient.getRecommendations(token: token),
      onError: (Object error, StackTrace stackTrace) =>
          _apiClient.getRecommendations(token: token),
    );
    loadElectricityChart();
  }

  Future<void> loadElectricityChart() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final result = await _apiClient.getElectricityChart(token: token);
      if (!mounted) return;
      setState(() {
        chartData = result;
        final values = chartData['datasets'][0]['data'] as List;
        if (values.isNotEmpty) todaykWh = (values.last as num).toDouble();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      drawer: const LeftDrawer(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 320;
          final horizontalPadding = compact ? 14.0 : 20.0;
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
                horizontal: horizontalPadding,
                vertical: compact ? 14 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _DashboardHeader(),
                  const SizedBox(height: 22),
                  const _DashboardGreeting(),
                  const SizedBox(height: 20),
                  FutureBuilder<Map<String, dynamic>>(
                    future: _weeklyTargetFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const _DashboardRequestMessage(
                          message: 'Memuat target mingguan...',
                        );
                      }
                      if (snapshot.hasError) {
                        return _DashboardRequestMessage(
                          message: 'Gagal memuat target: ${snapshot.error}',
                        );
                      }
                      return _WeeklyTargetCard(
                        compact: compact,
                        target: snapshot.data ?? const <String, dynamic>{},
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _TodayUsageCard(compact: compact, todaykWh: todaykWh),

                  const SizedBox(height: 16),
                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (error != null)
                    Column(
                      children: [
                        Text('Gagal memuat grafik: $error'),
                        TextButton(
                          onPressed: loadElectricityChart,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    )
                  else
                    _DailyEnergyChartCard(
                      compact: compact,
                      chartData: chartData,
                    ),

                  const SizedBox(height: 16),
                  FutureBuilder<List<String>>(
                    future: _recommendationsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const _DashboardRequestMessage(
                          message: 'Memuat rekomendasi...',
                        );
                      }
                      if (snapshot.hasError) {
                        return _DashboardRequestMessage(
                          message:
                              'Gagal memuat rekomendasi: ${snapshot.error}',
                        );
                      }
                      return _RecommendationCard(
                        recommendations: snapshot.data ?? const [],
                      );
                    },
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

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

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
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: _DashboardColors.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.eco_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'GassWatt',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: _DashboardColors.darkGreen,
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
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0xFFD8E1D9),
                    child: Icon(
                      Icons.person,
                      color: _DashboardColors.primaryGreen,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nama User',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: _DashboardColors.darkGreen,
                        ),
                      ),
                      Text(
                        'hannah@ui.ac.id',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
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

class _DashboardGreeting extends StatelessWidget {
  const _DashboardGreeting();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, Hannah! 👋',
          style: TextStyle(
            color: _DashboardColors.primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Mari lihat dampak baikmu\nhari ini.',
          style: TextStyle(
            color: Color(0xFF1F2D24),
            fontWeight: FontWeight.w900,
            fontSize: 22,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _DashboardRequestMessage extends StatelessWidget {
  const _DashboardRequestMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: _DashboardColors.cardShadow,
      ),
      child: Text(
        message,
        style: const TextStyle(color: _DashboardColors.darkGreen, fontSize: 13),
      ),
    );
  }
}

class _TodayUsageCard extends StatelessWidget {
  const _TodayUsageCard({required this.compact, required this.todaykWh});

  final bool compact;
  final double todaykWh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        color: _DashboardColors.mintCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: _DashboardColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 50 : 58,
            height: compact ? 50 : 58,
            decoration: const BoxDecoration(
              color: Color(0xFFC6EBC9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.bolt_outlined,
              color: _DashboardColors.primaryGreen,
              size: compact ? 30 : 34,
            ),
          ),
          SizedBox(width: compact ? 12 : 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pemakaian hari ini',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${todaykWh.toStringAsFixed(2)} kWh',
                    style: TextStyle(
                      color: _DashboardColors.darkGreen,
                      fontSize: compact ? 24 : 28,
                      fontWeight: FontWeight.w900,
                    ),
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

class _WeeklyTargetCard extends StatelessWidget {
  const _WeeklyTargetCard({required this.compact, required this.target});

  final bool compact;
  final Map<String, dynamic> target;

  @override
  Widget build(BuildContext context) {
    final co2ReducedKg = _numberValue(target['co2_reduced_kg']);
    final targetGoalPct = _numberValue(target['target_goal_pct'], fallback: 10);
    final actualReductionPct = _numberValue(target['actual_reduction_pct']);
    final isAchieved = target['is_achieved'] == true;
    final hasBaseline = target['has_baseline'] == true;
    final status = !hasBaseline
        ? 'Belum ada baseline'
        : isAchieved
        ? 'Tercapai'
        : 'On Progress';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 14 : 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: _DashboardColors.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                Container(
                  width: compact ? 34 : 42,
                  height: compact ? 34 : 42,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF3CD),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.track_changes,
                    color: Colors.orangeAccent,
                    size: compact ? 19 : 22,
                  ),
                ),
                SizedBox(width: compact ? 6 : 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Target Pengurangan\nMinggu Ini',
                        style: TextStyle(
                          fontSize: compact ? 9 : 10.5,
                          color: Colors.black54,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              co2ReducedKg.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'kg CO₂e',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 58,
            margin: EdgeInsets.symmetric(horizontal: compact ? 8 : 10),
            color: Colors.black12,
          ),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Progress',
                  style: TextStyle(
                    fontSize: compact ? 9 : 11,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${actualReductionPct.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'dari ${targetGoalPct.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F4E7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _DashboardColors.primaryGreen,
                      ),
                    ),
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

class _DailyEnergyChartCard extends StatelessWidget {
  const _DailyEnergyChartCard({required this.compact, required this.chartData});

  final bool compact;
  final Map<String, dynamic> chartData;

  @override
  Widget build(BuildContext context) {
    final days = List<String>.from(chartData['labels']);
    final values = (chartData['datasets'][0]['data'] as List)
        .map((value) => (value as num).toDouble())
        .toList();
    double maxValue = 0;

    for (final value in values) {
      if (value > maxValue) {
        maxValue = value;
      }
    }
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        color: _DashboardColors.mintCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: _DashboardColors.cardShadow,
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Daily Energy Use',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2D24),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 8),
              Text(
                'This week',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _DashboardColors.primaryGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 16 : 24),
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(days.length, (index) {
                final highlight = index == days.length - 1;
                final barHeights = maxValue == 0
                    ? 0.0
                    : values[index] / maxValue * 100;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Tooltip(
                        message:
                            '${days[index]}\n${values[index].toStringAsFixed(2)} kWh',
                        triggerMode: TooltipTriggerMode.tap,
                        preferBelow: false,
                        child: Container(
                          width: compact ? 17 : 24,
                          height: barHeights,
                          decoration: BoxDecoration(
                            color: highlight
                                ? _DashboardColors.limeBar
                                : _DashboardColors.primaryGreen,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        days[index],
                        style: TextStyle(
                          fontSize: compact ? 9 : 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.recommendations});

  final List<String> recommendations;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFCDE5D2).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.lightbulb_outline,
                  color: Colors.orange,
                  size: 26,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Rekomendasi\nHari Ini',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1F2D24),
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (recommendations.isEmpty)
            const _RecommendationItem('Belum ada rekomendasi.')
          else
            for (var index = 0; index < recommendations.length; index++) ...[
              _RecommendationItem(recommendations[index]),
              if (index < recommendations.length - 1)
                const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _RecommendationItem extends StatelessWidget {
  const _RecommendationItem(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF136840),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          height: 1.3,
        ),
      ),
    );
  }
}

class _DashboardColors {
  static const primaryGreen = Color(0xFF198754);
  static const darkGreen = Color(0xFF0E4D2D);
  static const mintCard = Color(0xFFF3F9F4);
  static const limeBar = Color(0xFF9CD365);

  static const cardShadow = [
    BoxShadow(color: Color(0x0D000000), blurRadius: 10, offset: Offset(0, 4)),
  ];
}

double _numberValue(Object? value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}
