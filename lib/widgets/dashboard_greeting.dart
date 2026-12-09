import 'package:flutter/material.dart';

class DashboardGreeting extends StatelessWidget {
  const DashboardGreeting({
    super.key,
    required this.username,
    required this.text,
  });
  final String text;
  final String username;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, $username! 👋',
          style: TextStyle(
            color: Color(0xFF198754),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 6),
        Text(
          text,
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
