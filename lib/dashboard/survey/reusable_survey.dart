import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gasswatt_mobile/models/reusable_item.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/services/survey_api_client/reusable_api_client.dart';
import 'package:gasswatt_mobile/widgets/survey_widgets/reusable_form.dart';

class ReusableSurveySection extends StatefulWidget {
  const ReusableSurveySection({super.key, required this.compact});

  final bool compact;

  @override
  State<ReusableSurveySection> createState() => _ReusableSurveySectionState();
}

class _ReusableSurveySectionState extends State<ReusableSurveySection> {
  static const _green = Color(0xFF14865D);
  static const _ink = Color(0xFF133C2B);

  late final String _token;
  final _api = ReusableApiClient();

  List<ReusableItemSurvey> _items = [];
  bool _loading = true, _busy = false;
  String? _error;
  String? _selectedType;

  List<ReusableItemSurvey> get _filteredItems => _items
      .where((i) => _selectedType == null || i.itemType == _selectedType)
      .toList();

  @override
  void initState() {
    super.initState();
    _token = context.read<AuthState>().token!;
    _load();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _api.getItems(token: _token);
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _edit([ReusableItemSurvey? old]) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await showDialog<ReusableItemSurvey>(
        context: context,
        builder: (_) => ReusableForm(entry: old),
      );
      if (!mounted || result == null) return;

      if (old == null) {
        await _api.create(result, token: _token);
      } else {
        await _api.update(old.id!, result, token: _token);
      }
      if (!mounted) return;
      _showSnack('Barang berhasil disimpan.');
      await _load();
    } catch (e) {
      if (mounted) _showSnack('Gagal menyimpan: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(ReusableItemSurvey item) async {
    if (_busy || item.id == null) return;
    setState(() => _busy = true);
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Hapus barang?'),
          content: Text('Data ${item.label} akan dihapus.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF4800),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus'),
            ),
          ],
        ),
      );
      if (!mounted || ok != true) return;

      await _api.delete(item.id!, token: _token);
      if (!mounted) return;
      _showSnack('Barang berhasil dihapus.');
      await _load();
    } catch (e) {
      if (mounted) _showSnack('Gagal menghapus: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _busy || _loading;
    final total =
        _items.fold<double>(0, (sum, e) => sum + e.dailyEmissionCo2);

    return Container(
      padding: EdgeInsets.all(widget.compact ? 14 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F9F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFD9F0D4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.recycling, color: _green),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Barang Reusable',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      _loading || _error != null
                          ? 'Survey barang guna ulang'
                          : '${_items.length} barang tercatat',
                      style: const TextStyle(fontSize: 12, color: _ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Catat barang guna ulang yang kamu pakai dan seberapa sering '
            'kamu memakainya dalam seminggu.',
            style: TextStyle(fontSize: 12, color: _ink),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: disabled || _error != null ? null : () => _edit(),
              icon: const Icon(Icons.add),
              label: Text(_busy ? 'Memproses...' : 'Tambah Barang Reusable'),
              style: FilledButton.styleFrom(
                backgroundColor: _green,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD5E5D9)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedType,
                hint: const Text(
                  'Semua jenis barang',
                  style: TextStyle(color: _ink),
                ),
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down, color: _ink),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Semua jenis barang'),
                  ),
                  ...ReusableItemSurvey.itemChoices.entries.map(
                    (c) => DropdownMenuItem(value: c.key, child: Text(c.value)),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedType = v),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_error != null)
            Center(
              child: Column(
                children: [
                  Text(
                    'Gagal memuat data: $_error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _load,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          else ...[
            if (_filteredItems.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    _items.isEmpty
                        ? 'Belum ada barang reusable.'
                        : 'Tidak ada barang dalam kategori ini.',
                  ),
                ),
              ),
            for (final item in _filteredItems)
              _ReusableCard(
                item: item,
                onEdit: disabled || item.id == null ? null : () => _edit(item),
                onDelete:
                    disabled || item.id == null ? null : () => _delete(item),
              ),
            _ReusableSummary(count: _items.length, total: total),
          ],
        ],
      ),
    );
  }
}

class _ReusableCard extends StatelessWidget {
  const _ReusableCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final ReusableItemSurvey item;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  static const _ink = Color(0xFF133C2B);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD5E5D9)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label,
            style: const TextStyle(
              color: _ink,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _Metric('Jumlah', '${item.quantity}')),
              Expanded(
                child: _Metric('Pemakaian/minggu', '${item.usesPerWeek}x'),
              ),
              Expanded(
                child: _Metric(
                  'Emisi (kg CO₂e)',
                  item.dailyEmissionCo2.toStringAsFixed(3),
                ),
              ),
            ],
          ),
          if (item.notes != null && item.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.notes!,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onEdit,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE8F4EC),
                    foregroundColor: const Color(0xFF167B59),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.black54, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF133C2B),
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _ReusableSummary extends StatelessWidget {
  const _ReusableSummary({required this.count, required this.total});

  final int count;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFD9F0D4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count barang reusable',
            style: const TextStyle(
              color: Color(0xFF133C2B),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Total emisi: ${total.toStringAsFixed(3)} kg CO₂e',
            style: const TextStyle(
              color: Color(0xFF133C2B),
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}