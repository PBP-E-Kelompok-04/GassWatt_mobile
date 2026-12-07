import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('About Us'),
      ),
      drawer: const LeftDrawer(),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3F5F3A), Color(0xFF1F3A25)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tentang GassWatt',
                  style: TextStyle(
                    color: Color(0xFFA6E27A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Power Your\nHabits, Not Your\nFootprint',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'GassWatt adalah platform yang membantu pengguna memahami '
                  'dan mengevaluasi jejak karbon dari aktivitas sehari-hari.',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Melalui pencatatan listrik, transportasi, dan penggunaan '
                  'barang guna ulang, GassWatt mendorong gaya hidup yang '
                  'lebih ramah lingkungan.',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 24),
                const _InfoCard(
                  title: 'Visi',
                  body: 'Menjadi platform terdepan yang mendorong gaya hidup '
                      'berkelanjutan melalui teknologi dan edukasi lingkungan.',
                ),
                const SizedBox(height: 12),
                const _InfoCard(
                  title: 'Misi',
                  body: '1. Membantu pengguna memantau jejak karbon.\n'
                      '2. Memberikan rekomendasi berbasis data dan cuaca.\n'
                      '3. Meningkatkan kesadaran gaya hidup rendah emisi.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFA6E27A),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(color: Colors.white, height: 1.4)),
        ],
      ),
    );
  }
}
