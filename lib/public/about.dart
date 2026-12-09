import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/header.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/footer.dart';

const _highlight = TextStyle(
  color: Color(0xFF7BE05A),
  fontWeight: FontWeight.w800,
);

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar('About Us'),
      drawer: const LeftDrawer(),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF3F5F3A), Color(0xFF1F3A25)],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              'img/about_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.5)),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PageHeader(onDark: true),
                  const SizedBox(height: 8),
                  const Text(
                    'Tentang GassWatt',
                    style: TextStyle(
                      color: Color(0xFF7BE05A),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Power Your\nHabits, Not Your\nFootprint',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      height: 1.1,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: 'GassWatt', style: _highlight),
                        TextSpan(
                          text:
                              ' adalah platform yang membantu pengguna '
                              'memahami dan mengevaluasi jejak karbon dari '
                              'aktivitas sehari-hari.',
                        ),
                      ],
                    ),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text:
                              'Melalui pencatatan listrik, transportasi, dan '
                              'barang guna ulang, ',
                        ),
                        TextSpan(text: 'GassWatt', style: _highlight),
                        TextSpan(text: ' mendorong gaya hidup yang '),
                        TextSpan(
                          text: 'lebih ramah lingkungan',
                          style: _highlight,
                        ),
                        TextSpan(text: '.'),
                      ],
                    ),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Row(
                    children: [
                      Expanded(
                        child: _Pillar(icon: Icons.bolt, label: 'Listrik'),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _Pillar(
                          icon: Icons.directions_bus,
                          label: 'Transportasi',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _Pillar(
                          icon: Icons.recycling,
                          label: 'Reusable',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _InfoCard(
                    icon: Icons.visibility_outlined,
                    title: 'Visi',
                    child: Text(
                      'Menjadi platform berbasis teknologi yang mendorong gaya '
                      'hidup berkelanjutan melalui edukasi dan kebiasaan ramah '
                      'lingkungan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _InfoCard(
                    icon: Icons.flag_outlined,
                    title: 'Misi',
                    child: Column(
                      children: [
                        _MissionItem(
                          number: 1,
                          text: 'Membantu pengguna memantau jejak karbon.',
                        ),
                        _MissionItem(
                          number: 2,
                          text:
                              'Memberikan rekomendasi berbasis data dan cuaca.',
                        ),
                        _MissionItem(
                          number: 3,
                          text:
                              'Meningkatkan kesadaran gaya hidup rendah emisi.',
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
        ],
      ),
    );
  }
}

class _Pillar extends StatelessWidget {
  const _Pillar({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF168B61),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF283C2D).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF19C37D), size: 22),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 22),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _MissionItem extends StatelessWidget {
  const _MissionItem({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFF168B61),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
