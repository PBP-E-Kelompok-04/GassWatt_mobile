import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/gradient_background.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'GassWatt',
          style: TextStyle(
            color: Color(0xFF133C2B),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      drawer: const LeftDrawer(),
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Protect our planet, for a Better Tomorrow',
                  style: TextStyle(
                    color: Color(0xFF1A8A5A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Track Your Energy,\nReduce Your Impact',
                  style: TextStyle(
                    color: Color(0xFF0E3D2A),
                    fontSize: 34,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Evaluasi jejak karbon dari kebiasaan sehari-hari, '
                  'dapatkan rekomendasi pintar, dan bentuk kebiasaan '
                  'hemat energi bersama GassWatt.',
                  style: TextStyle(color: Color(0xFF0B6B43), fontSize: 15),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00B300),
                    foregroundColor: const Color(0xFF12361F),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                  ),
                  onPressed: () {},
                  child: const Text('Mulai Sekarang'),
                ),
                const SizedBox(height: 24),
                // Ganti dengan Image.asset('assets/hero.png') kalau sudah punya gambar
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.eco,
                      size: 80, color: Color(0xFF1E9E3A)),
                ),
                const SizedBox(height: 28),
                const Center(
                  child: Text(
                    'Kenapa GassWatt?',
                    style: TextStyle(
                      color: Color(0xFF133C2B),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const _FeatureCard(
                  icon: Icons.cloud_outlined,
                  title: 'Pantau Emisi Karbon',
                  desc: 'Catat aktivitas harianmu dan lihat estimasi emisinya.',
                ),
                const SizedBox(height: 12),
                const _FeatureCard(
                  icon: Icons.lightbulb_outline,
                  title: 'Rekomendasi Berdasarkan Cuaca',
                  desc: 'Dapatkan saran sesuai kondisi lingkunganmu.',
                ),
                const SizedBox(height: 12),
                const _FeatureCard(
                  icon: Icons.bar_chart,
                  title: 'Lacak Progres',
                  desc: 'Lihat perubahan jejak karbonmu dari waktu ke waktu.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFD9F0D4),
            child: Icon(icon, color: const Color(0xFF1E9E3A)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF073F31),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(color: Color(0xFF5E7A6C)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}