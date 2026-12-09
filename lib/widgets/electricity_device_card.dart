import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/electricity.dart';

class ElectricityDeviceCard extends StatelessWidget {
  const ElectricityDeviceCard({
    super.key,
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final ElectricitySurvey entry;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  static const ink = Color(0xFF133C2B);

  String format(double n) {
    return n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(2);
  }

  Widget stat(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD5E5D9)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: ink),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.label,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),

            const SizedBox(height: 12),
            Row(
              children: [
                stat('Jumlah', '${entry.quantity} unit'),
                stat(
                  'Daya',
                  '${entry.powerWatts.toStringAsFixed(entry.powerWatts % 1 == 0 ? 0 : 2)} W',
                ),
                stat('Durasi', '${entry.dailyUsageHours} jam'),
              ],
            ),

            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5ED),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  stat(
                    'Energi per hari',
                    '${format(entry.dailyConsumptionKwh)} kWh',
                  ),
                  stat(
                    'Emisi per hari',
                    '${format(entry.dailyEmissionCo2)} kg CO₂e',
                  ),
                ],
              ),
            ),

            if (entry.notes?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(entry.notes!),
              ),

            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onEdit,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFE6F3EA),
                      foregroundColor: const Color(0xFF198754),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Edit'),
                  ),
                ),

                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: onDelete,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF4800),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Hapus'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
