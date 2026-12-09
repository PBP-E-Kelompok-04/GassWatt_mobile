import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/transportation.dart';
import 'package:gasswatt_mobile/widgets/survey_widgets/transportation_inventory_widgets.dart';

const _transportGreen = Color(0xFF198754);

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
    final totalEmission = entries.fold<double>(
      0,
      (total, entry) => total + entry.dailyEmissionCo2,
    );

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
          TransportModeFilter(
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
                child: TransportationSurveyCard(
                  entry: entry,
                  onEdit: () => onEdit(entry),
                  onDelete: () => onDelete(entry),
                  compact: compact,
                ),
              ),
            ),
          if (!isLoading && error == null) ...[
            const SizedBox(height: 4),
            _TransportationSummary(
              count: entries.length,
              totalEmission: totalEmission,
            ),
          ],
        ],
      ),
    );
  }
}

class _TransportationSummary extends StatelessWidget {
  const _TransportationSummary({
    required this.count,
    required this.totalEmission,
  });

  final int count;
  final double totalEmission;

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
                  'Total emisi transportasi harian',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF133C2B),
                  ),
                ),
                Text(
                  'Dari $count moda transportasi',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                totalEmission.toStringAsFixed(2),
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
