import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Lapisan 1: linear-gradient(135deg, #e9f7e4, #f7fcf5, #eef9e6)
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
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
        // Lapisan 2: glow kanan atas (#a3d94c)
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(1.0, -1.0),
                radius: 1.0,
                colors: [Color(0xFFA3D94C), Color(0x00A3D94C)],
              ),
            ),
          ),
        ),
        // Lapisan 3: glow kiri tengah (#a6dba0)
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.76, 0.04),
                radius: 0.9,
                colors: [Color(0xFFA6DBA0), Color(0x00A6DBA0)],
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}