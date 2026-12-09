import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/transportation.dart';

const _transportGreen = Color(0xFF198754);
const _transportSoftGreen = Color(0xFFE6F3EA);
const _transportOrangeDelete = Color(0xFFFA4800);

class TransportModeFilter extends StatelessWidget {
  const TransportModeFilter({
    super.key,
    required this.selectedMode,
    required this.onChanged,
  });

  final String? selectedMode;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xB2CFE1D4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: selectedMode,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Color(0xFF133C2B),
            size: 18,
          ),
          style: const TextStyle(
            color: Color(0xFF133C2B),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('Semua jenis moda'),
            ),
            ...TransportationSurvey.transportChoices.entries.map(
              (choice) => DropdownMenuItem<String?>(
                value: choice.key,
                child: Text(choice.value),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class TransportationSurveyCard extends StatelessWidget {
  const TransportationSurveyCard({
    super.key,
    required this.entry,
    required this.onEdit,
    required this.onDelete,
    required this.compact,
  });

  final TransportationSurvey entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = TransportationSurvey.transportChoices[entry.transportMode]!;
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1F2D24),
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SurveyEntryMetric(
                  label: 'Jarak Penggunaan',
                  value: '${_formatDistance(entry.dailyDistanceKm)} Km',
                ),
              ),
              Expanded(
                child: SurveyEntryMetric(
                  label: 'Emisi (kg CO₂/Km)',
                  value: entry.dailyEmissionCo2.toStringAsFixed(2),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: Colors.black12),
          ),
          Row(
            children: [
              Expanded(
                child: SurveyEntryActionButton(
                  label: 'Edit',
                  color: _transportSoftGreen,
                  foreground: _transportGreen,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SurveyEntryActionButton(
                  label: 'Hapus',
                  color: _transportOrangeDelete,
                  foreground: Colors.white,
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SurveyEntryMetric extends StatelessWidget {
  const SurveyEntryMetric({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.black54, fontSize: 10.5),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF1F2D24),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class SurveyEntryActionButton extends StatelessWidget {
  const SurveyEntryActionButton({
    super.key,
    required this.label,
    required this.color,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 11),
          backgroundColor: color,
          foregroundColor: foreground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

String _formatDistance(double distance) {
  return distance == distance.roundToDouble()
      ? distance.toInt().toString()
      : distance.toStringAsFixed(2);
}
