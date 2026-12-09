import 'package:flutter/material.dart';

class ElectricitySummary extends StatelessWidget {
  const ElectricitySummary({
    super.key,
    required this.count,
    required this.total,
  });

  final int count;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F0E6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total emisi listrik harian',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF133C2B),
                  ),
                ),
                Text(
                  'Dari $count perangkat',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                total.toStringAsFixed(2).replaceAll(',', '.'),
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF116749),
                ),
              ),
              const Text('kg CO₂e/hari', style: TextStyle(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
