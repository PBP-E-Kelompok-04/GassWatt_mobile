import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE9F7E4),
                  Color(0xFFF7FCF5),
                  Color(0xFFEEF9E6),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),
        // glow kanan atas
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(1.0, -1.0),
                radius: 1.0,
                colors: [Color(0xFFA3D94C), Color(0x00A3D94C)],
              ),
            ),
          ),
        ),
        // glow kiri tengah
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.76, 0.04),
                radius: 0.9,
                colors: [Color(0xFFA6DBA0), Color(0x00A6DBA0)],
              ),
            ),
          ),
        ),
        const _Decor(
          icon: Icons.eco,
          size: 120,
          alignment: Alignment(1.05, -0.8),
          angle: 0.5,
        ),
        const _Decor(
          icon: Icons.bolt,
          size: 70,
          alignment: Alignment(-0.95, -0.35),
          angle: -0.3,
        ),
        const _Decor(
          icon: Icons.recycling,
          size: 90,
          alignment: Alignment(0.95, 0.35),
          angle: 0.2,
        ),
        const _Decor(
          icon: Icons.water_drop_outlined,
          size: 60,
          alignment: Alignment(-0.8, 0.7),
          angle: 0,
        ),
        const _Decor(
          icon: Icons.eco_outlined,
          size: 140,
          alignment: Alignment(-1.1, 1.0),
          angle: -0.6,
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Decor extends StatelessWidget {
  const _Decor({
    required this.icon,
    required this.size,
    required this.alignment,
    required this.angle,
  });

  final IconData icon;
  final double size;
  final Alignment alignment;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: alignment,
          child: Transform.rotate(
            angle: angle,
            child: Icon(
              icon,
              size: size,
              color: const Color(0xFF1A8A5A).withValues(alpha: 0.10),
            ),
          ),
        ),
      ),
    );
  }
}
