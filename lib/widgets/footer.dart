import 'package:flutter/material.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.eco, color: Color(0xFFF4A261), size: 24),
          SizedBox(width: 12),
          Flexible(
            child: Text(
              'Mulai dari kebiasaan kecil untuk dampak besar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFFF4A261),
              ),
            ),
          ),
          SizedBox(width: 12),
          Icon(Icons.eco, color: Color(0xFFF4A261), size: 24),
        ],
      ),
    );
  }
}
