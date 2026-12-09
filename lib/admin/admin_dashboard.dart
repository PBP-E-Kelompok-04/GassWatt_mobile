import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/admin_service.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/widgets/admin_charts.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class AdminDashboardPage extends StatefulWidget {
  final String? authToken;
  final AdminService? adminService;

  const AdminDashboardPage({super.key, this.authToken, this.adminService});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late AdminService _adminService;

  bool _isLoading = true;
  String? _errorMessage;
  int? _errorStatusCode;

  // Data Ringkasan Dashboard
  int _totalUsers = 0;
  int _activeUsers = 0;
  int _totalActiveFaq = 0;
  int _todayActivities = 0;
  int _userLocations = 0;
  double _totalEmissionKg = 0.0;

  // Data Chart
  List<CategoryChartItem> _categoryItems = [];
  List<TrendChartPoint> _dailyTrendPoints = [];
  List<TrendChartPoint> _monthlyTrendPoints = [];

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthState>();
    final token = widget.authToken ?? authState.token;
    _adminService = widget.adminService ?? AdminService(token: token);
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _errorStatusCode = null;
    });

    try {
      final dashboardRes = await _adminService.getDashboardSummary();
      if (!mounted) return;

      // parse daily_trend dan monthly_trend
      List<TrendChartPoint> parseTrendList(dynamic rawList) {
        final result = <TrendChartPoint>[];
        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map) {
              result.add(
                TrendChartPoint(
                  label: (item['label'] ?? '').toString(),
                  value: ((item['value'] ?? item['emission'] ?? 0) as num)
                      .toDouble(),
                ),
              );
            }
          }
        }
        return result;
      }

      final parsedDailyTrend = parseTrendList(
        dashboardRes['daily_trend'] ?? dashboardRes['trend'],
      );
      final parsedMonthlyTrend = parseTrendList(dashboardRes['monthly_trend']);

      // 1. Parse Donut Chart dari metrics['breakdown']
      final breakdown = dashboardRes['breakdown'];
      final List<CategoryChartItem> parsedCategories = [];
      if (breakdown is Map) {
        final trans = ((breakdown['transportation'] ?? 0) as num).toDouble();
        final elec = ((breakdown['electricity'] ?? 0) as num).toDouble();
        final reuse = ((breakdown['reusable'] ?? 0) as num).toDouble();

        parsedCategories.addAll([
          CategoryChartItem(
            label: 'Transportasi',
            value: trans,
            color: const Color(0xFF133C2B),
          ),
          CategoryChartItem(
            label: 'Listrik',
            value: elec,
            color: const Color(0xFF2E8B57),
          ),
          CategoryChartItem(
            label: 'Barang Sekali Pakai',
            value: reuse,
            color: const Color(0xFF7D9689),
          ),
        ]);
      }

      // 2. Parse Trend Chart dari metrics['trend']
      final rawTrend = dashboardRes['trend'];
      final List<TrendChartPoint> parsedTrend = [];
      if (rawTrend is List) {
        for (final item in rawTrend) {
          if (item is Map) {
            parsedTrend.add(
              TrendChartPoint(
                label: (item['label'] ?? '').toString(),
                value: ((item['emission'] ?? 0) as num).toDouble(),
              ),
            );
          }
        }
      }

      setState(() {
        _totalUsers = dashboardRes['total_users'] ?? 0;
        _activeUsers = dashboardRes['active_users'] ?? 0;
        _totalActiveFaq =
            dashboardRes['total_faqs'] ?? dashboardRes['total_active_faq'] ?? 0;
        _todayActivities =
            dashboardRes['today_activities'] ??
            dashboardRes['total_aktivitas_today'] ??
            0;
        _userLocations =
            dashboardRes['user_locations'] ?? dashboardRes['total_lokasi'] ?? 0;
        _totalEmissionKg =
            ((dashboardRes['total_emission_co2'] ??
                        dashboardRes['total_emission_kg'] ??
                        0)
                    as num)
                .toDouble();
        _categoryItems = parsedCategories;
        _dailyTrendPoints = parsedDailyTrend;
        _monthlyTrendPoints = parsedMonthlyTrend;
        _isLoading = false;
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _errorStatusCode = e.statusCode;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal terhubung ke server: $e';
        _isLoading = false;
      });
    }
  }

  Widget _buildUnifiedMetricCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBF7),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF073F31).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFC8EBC9),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF1F7D47), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF5D7568),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF0E452B),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F5E4),
      appBar: AppBar(
        title: const Text(
          'Dashboard Admin',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF1F7D47),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang Data',
            onPressed: _fetchSummary,
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8F8EA), Color(0xFFC8EBC9)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF1F7D47)),
                )
              : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _fetchSummary,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1F7D47),
                              foregroundColor: Colors.white,
                            ),
                          ),
                          if (_errorStatusCode == 401)
                            OutlinedButton.icon(
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/login'),
                              icon: const Icon(Icons.login),
                              label: const Text('Login Admin'),
                            ),
                        ],
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF1F7D47),
                  onRefresh: _fetchSummary,
                  child: ListView(
                    children: [
                      const Text(
                        'Admin Portal GassWatt',
                        style: TextStyle(
                          color: Color(0xFF133C2B),
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Ringkasan aktivitas pengguna, total emisi, dan FAQ.',
                        style: TextStyle(
                          color: Color(0xFF5D7568),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildUnifiedMetricCard(
                        icon: Icons.people_outline,
                        title: 'Total Pengguna Terdaftar',
                        value: '$_totalUsers Pengguna ($_activeUsers Aktif)',
                      ),
                      const SizedBox(height: 12),
                      _buildUnifiedMetricCard(
                        icon: Icons.eco_outlined,
                        title: 'Total Emisi Keseluruhan',
                        value: '${_totalEmissionKg.toStringAsFixed(2)} kg CO₂e',
                      ),
                      const SizedBox(height: 12),
                      _buildUnifiedMetricCard(
                        icon: Icons.bolt_outlined,
                        title: 'Aktivitas Hari Ini',
                        value: '$_todayActivities Aktivitas',
                      ),
                      const SizedBox(height: 12),
                      _buildUnifiedMetricCard(
                        icon: Icons.location_on_outlined,
                        title: 'Lokasi Pengguna',
                        value: '$_userLocations Kota',
                      ),
                      const SizedBox(height: 12),
                      _buildUnifiedMetricCard(
                        icon: Icons.help_outline,
                        title: 'Total FAQ Aktif',
                        value: '$_totalActiveFaq Pertanyaan',
                      ),
                      const SizedBox(height: 16),
                      AdminDonutChartCard(items: _categoryItems),
                      const SizedBox(height: 24),
                      AdminTrendChartCard(
                        dailyPoints: _dailyTrendPoints,
                        monthlyPoints: _monthlyTrendPoints,
                        year: DateTime.now().year,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Menu Pengelolaan',
                        style: TextStyle(
                          color: Color(0xFF133C2B),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FBF7),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(28),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 6,
                                ),
                                leading: const Icon(
                                  Icons.manage_accounts_outlined,
                                  color: Color(0xFF1F7D47),
                                ),
                                title: const Text(
                                  'Kelola Pengguna',
                                  style: TextStyle(
                                    color: Color(0xFF0E452B),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Pantau dan hapus akun pengguna terdaftar',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.pushReplacementNamed(
                                  context,
                                  '/admin-users',
                                ),
                              ),
                              const Divider(
                                height: 1,
                                indent: 20,
                                endIndent: 20,
                              ),
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 6,
                                ),
                                leading: const Icon(
                                  Icons.question_answer_outlined,
                                  color: Color(0xFF1F7D47),
                                ),
                                title: const Text(
                                  'Kelola FAQ',
                                  style: TextStyle(
                                    color: Color(0xFF0E452B),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Tambah, ubah, dan hapus pertanyaan umum',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.pushReplacementNamed(
                                  context,
                                  '/admin-faq',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
