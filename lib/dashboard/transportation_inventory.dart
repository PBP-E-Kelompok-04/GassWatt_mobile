import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/transportation.dart';

const _transportGreen = Color(0xFF198754);
const _transportSoftGreen = Color(0xFFE6F3EA);
const _transportOrangeDelete = Color(0xFFFA4800);

class TransportationInventory extends StatelessWidget {
  const TransportationInventory({
    super.key,
    required this.compact,
    required this.entries,
    required this.filteredEntries,
    required this.selectedMode,
    required this.isSaving,
    required this.isEntryDialogOpen,
    required this.isLoading,
    required this.error,
    required this.onAdd,
    required this.onModeChanged,
    required this.onRetry,
    required this.onEdit,
    required this.onDelete,
  });

  final bool compact;
  final List<TransportationSurvey> entries;
  final List<TransportationSurvey> filteredEntries;
  final String? selectedMode;
  final bool isSaving;
  final bool isEntryDialogOpen;
  final bool isLoading;
  final String? error;
  final VoidCallback onAdd;
  final ValueChanged<String?> onModeChanged;
  final VoidCallback onRetry;
  final ValueChanged<TransportationSurvey> onEdit;
  final ValueChanged<TransportationSurvey> onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F9F4),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🚃', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Transportasi',
                      style: TextStyle(
                        color: Color(0xFF1F2D24),
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${entries.length} moda transportasi',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSaving || isEntryDialogOpen ? null : onAdd,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add, color: Colors.white, size: 18),
              label: Text(
                isSaving ? 'Menyimpan...' : 'Tambah Transportasi',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _transportGreen,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _TransportModeFilter(
            selectedMode: selectedMode,
            onChanged: onModeChanged,
          ),
          const SizedBox(height: 18),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Text(
                    'Gagal memuat data transportasi: $error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                  TextButton(
                    onPressed: onRetry,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          else if (filteredEntries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Transportasi tidak ditemukan.',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ),
            )
          else
            ...filteredEntries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _TransportationSurveyCard(
                  entry: entry,
                  onEdit: () => onEdit(entry),
                  onDelete: () => onDelete(entry),
                  compact: compact,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TransportModeFilter extends StatelessWidget {
  const _TransportModeFilter({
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

class _TransportationSurveyCard extends StatelessWidget {
  const _TransportationSurveyCard({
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
                child: _EntryMetric(
                  label: 'Jarak Penggunaan',
                  value: '${_formatDistance(entry.dailyDistanceKm)} Km',
                ),
              ),
              Expanded(
                child: _EntryMetric(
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
                child: _EntryActionButton(
                  label: 'Edit',
                  color: _transportSoftGreen,
                  foreground: _transportGreen,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _EntryActionButton(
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

class _EntryMetric extends StatelessWidget {
  const _EntryMetric({required this.label, required this.value});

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

class _EntryActionButton extends StatelessWidget {
  const _EntryActionButton({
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
