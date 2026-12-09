import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/widgets/gradient_background.dart';
import 'package:gasswatt_mobile/widgets/header.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/footer.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar('Home'),
      drawer: const LeftDrawer(),
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeader(),
                const SizedBox(height: 8),
                const Text(
                  'Protect our planet, for a Better Tomorrow',
                  style: TextStyle(
                    color: Color(0xFF1A8A5A),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Track Your Energy,\nReduce Your Impact',
                  style: TextStyle(
                    color: Color(0xFF0E3D2A),
                    fontSize: 36,
                    height: 1.1,
                    letterSpacing: -0.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Evaluasi jejak karbon dari kebiasaan sehari-hari, '
                  'dapatkan rekomendasi pintar, dan bentuk kebiasaan '
                  'hemat energi bersama GassWatt.',
                  style: TextStyle(
                    color: Color(0xFF0B6B43),
                    fontSize: 15,
                    height: 1.55,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MiniChip(icon: Icons.bolt, label: 'Listrik'),
                    _MiniChip(
                      icon: Icons.directions_bus,
                      label: 'Transportasi',
                    ),
                    _MiniChip(
                      icon: Icons.recycling,
                      label: 'Barang Guna Ulang',
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () {
                    final auth = context.read<AuthState>();
                    final destination = !auth.isLoggedIn
                        ? '/login'
                        : auth.isAdmin
                        ? '/admin-dashboard'
                        : '/dashboard';
                    Navigator.pushNamed(context, destination);
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Mulai Sekarang'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00B300),
                    foregroundColor: const Color(0xFF12361F),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const _HeroIllustration(),
                const SizedBox(height: 32),
                const Center(
                  child: Text.rich(
                    TextSpan(
                      text: 'Kenapa ',
                      children: [
                        TextSpan(
                          text: 'GassWatt',
                          style: TextStyle(
                            color: Color(0xFF1A8A5A),
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF1A8A5A),
                            decorationThickness: 2,
                          ),
                        ),
                        TextSpan(text: '?'),
                      ],
                    ),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(36),
                  ),
                  child: const Column(
                    children: [
                      _FeatureItem(
                        icon: Icons.co2,
                        title: 'Pantau Emisi Karbon',
                        desc: 'Catat aktivitas harianmu dan lihat estimasi emisinya.',
                      ),
                      SizedBox(height: 28),
                      _FeatureItem(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Rekomendasi Berdasarkan Cuaca',
                        desc: 'Dapatkan saran sesuai kondisi lingkunganmu.',
                      ),
                      SizedBox(height: 28),
                      _FeatureItem(
                        icon: Icons.trending_up,
                        title: 'Lacak Progres',
                        desc: 'Lihat perubahan jejak karbonmu dari waktu ke waktu.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const SiteFooter(),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ilustrasi hero dari kumpulan ikon (pengganti kolase gambar di web).
class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final s = constraints.maxWidth.clamp(0, 420).toDouble();
        return Center(
          child: SizedBox(
            width: s,
            height: s * 0.9,
            child: Stack(
              children: [
                Center(
                  child: Container(
                    width: s * 0.8,
                    height: s * 0.8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: s * 0.58,
                    height: s * 0.58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: s * 0.38,
                    height: s * 0.38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1A8A5A), Color(0xFF7BC62D)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0E3D2A)
                              .withValues(alpha: 0.25),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.public,
                      size: s * 0.2,
                      color: Colors.white,
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(-0.85, -0.55),
                  child: _Bubble(
                    icon: Icons.solar_power_outlined,
                    size: s * 0.17,
                  ),
                ),
                Align(
                  alignment: const Alignment(0.85, -0.6),
                  child: _Bubble(
                    icon: Icons.wind_power_outlined,
                    size: s * 0.17,
                  ),
                ),
                Align(
                  alignment: const Alignment(-0.92, 0.35),
                  child: _Bubble(icon: Icons.electric_bolt, size: s * 0.15),
                ),
                Align(
                  alignment: const Alignment(0.92, 0.4),
                  child: _Bubble(icon: Icons.directions_bike, size: s * 0.15),
                ),
                Align(
                  alignment: const Alignment(-0.25, 0.98),
                  child: _Bubble(icon: Icons.recycling, size: s * 0.14),
                ),
                Align(
                  alignment: const Alignment(0.3, -1.0),
                  child: _Bubble(
                    icon: Icons.water_drop_outlined,
                    size: s * 0.13,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E3D2A).withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.52, color: const Color(0xFF1A8A5A)),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF1A8A5A)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0E3D2A),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: Color(0xFFD9F0D4),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 26, color: const Color(0xFF1A8A5A)),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          desc,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF111111),
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
