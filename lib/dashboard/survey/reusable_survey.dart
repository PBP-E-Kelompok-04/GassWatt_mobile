import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/reusable_item.dart';
import 'package:gasswatt_mobile/services/survey_api_client/reusable_api_client.dart';

// TODO: ganti dengan token dari proses login kalau fitur login sudah ada.
// Untuk testing, tempel token hasil `drf_create_token` di sini.
const String _devToken = 'ISI_TOKEN_DI_SINI';

class ReusableSurveySection extends StatefulWidget {
  const ReusableSurveySection({super.key});

  @override
  State<ReusableSurveySection> createState() => _ReusableSurveySectionState();
}

class _ReusableSurveySectionState extends State<ReusableSurveySection> {
  static const _green = Color(0xFF168B61);
  static const _darkGreen = Color(0xFF073F31);

  final _api = ReusableApiClient();
  List<ReusableItemSurvey> _items = [];
  bool _loading = true;
  String? _error;
  String _selectedType = 'all';
  List<ReusableItemSurvey> get _filteredItems {
    if (_selectedType == 'all') return _items;
    return _items.where((item) => item.itemType == _selectedType).toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _api.getItems(token: _devToken);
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

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save(ReusableItemSurvey item, {ReusableItemSurvey? old}) async {
    try {
      if (old == null) {
        await _api.create(item, token: _devToken);
      } else {
        await _api.update(old.id!, item, token: _devToken);
      }
      await _load();
    } catch (e) {
      if (mounted) _showSnack('Gagal menyimpan: $e');
    }
  }

  Future<void> _delete(ReusableItemSurvey item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus barang?'),
        content: Text('Data ${item.label} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.deepOrange),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _api.delete(item.id!, token: _devToken);
      await _load();
    } catch (e) {
      if (mounted) _showSnack('Gagal menghapus: $e');
    }
  }

  Future<void> _showForm({ReusableItemSurvey? old}) async {
    final formKey = GlobalKey<FormState>();
    var selectedType = old?.itemType ?? 'botol_minum';
    final qtyController = TextEditingController(text: '${old?.quantity ?? 1}');
    final usesController = TextEditingController(
      text: '${old?.usesPerWeek ?? 7}',
    );
    final notesController = TextEditingController(text: old?.notes ?? '');

    final result = await showDialog<ReusableItemSurvey>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(old == null ? 'Tambah Barang Reusable' : 'Edit Barang'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Jenis barang',
                    ),
                    items: ReusableItemSurvey.itemChoices.entries
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.key,
                            child: Text(c.value),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedType = v);
                    },
                  ),
                  TextFormField(
                    controller: qtyController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Jumlah'),
                    validator: _validatePositiveInt,
                  ),
                  TextFormField(
                    controller: usesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Pemakaian per minggu',
                    ),
                    validator: _validatePositiveInt,
                  ),
                  TextFormField(
                    controller: notesController,
                    maxLength: 255,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  context,
                  ReusableItemSurvey(
                    itemType: selectedType,
                    quantity: int.parse(qtyController.text),
                    usesPerWeek: int.parse(usesController.text),
                    notes: notesController.text.trim(),
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    qtyController.dispose();
    usesController.dispose();
    notesController.dispose();

    if (result == null || !mounted) return;
    await _save(result, old: old);
  }

  String? _validatePositiveInt(String? value) {
    final n = int.tryParse(value ?? '');
    if (n == null || n < 1) return 'Masukkan angka minimal 1.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FCF9),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('♻️', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Barang Reusable',
                  style: TextStyle(
                    color: _darkGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '${_items.length} barang',
                style: const TextStyle(
                  color: Color(0xFF668275),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: FilledButton.icon(
              onPressed: () => _showForm(),
              icon: const Icon(Icons.add, size: 17),
              label: const Text(
                'Tambah Barang Reusable',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _typeFilter(),
          const SizedBox(height: 10),
          _body(),
        ],
      ),
    );
  }

  Widget _typeFilter() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedType,
      isDense: true,
      decoration: InputDecoration(
        labelText: 'Filter jenis barang',
        filled: true,
        fillColor: const Color(0xFFF1F8EA),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: [
        const DropdownMenuItem(value: 'all', child: Text('Semua jenis')),
        ...ReusableItemSurvey.itemChoices.entries.map(
          (c) => DropdownMenuItem(value: c.key, child: Text(c.value)),
        ),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _selectedType = value);
      },
    );
  }

  Widget _body() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              'Gagal memuat data.\n$_error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF668275), fontSize: 12),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _load, child: const Text('Coba lagi')),
          ],
        ),
      );
    }
    if (_filteredItems.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            _items.isEmpty
                ? 'Belum ada barang reusable.'
                : 'Barang tidak ditemukan.',
            style: TextStyle(color: Color(0xFF668275), fontSize: 12),
          ),
        ),
      );
    }
    return Column(
      children: _filteredItems
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ReusableCard(
                item: item,
                onEdit: () => _showForm(old: item),
                onDelete: () => _delete(item),
              ),
            ),
          )
          .toList(),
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
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5EEE7)),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label,
            style: const TextStyle(
              color: Color(0xFF153C2E),
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: _Metric(label: 'Jumlah', value: '${item.quantity}'),
              ),
              Expanded(
                child: _Metric(
                  label: 'Pemakaian/minggu',
                  value: '${item.usesPerWeek}x',
                ),
              ),
              Expanded(
                child: _Metric(
                  label: 'Emisi (kg CO₂e)',
                  value: item.dailyEmissionCo2.toStringAsFixed(3),
                ),
              ),
            ],
          ),
          if (item.notes != null && item.notes!.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              item.notes!,
              style: const TextStyle(color: Color(0xFF668275), fontSize: 10),
            ),
          ],
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'Edit',
                  color: const Color(0xFFE8F4EC),
                  foreground: const Color(0xFF167B59),
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ActionButton(
                  label: 'Hapus',
                  color: Colors.deepOrange,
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

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF668275),
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF153C2E),
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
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
      height: 30,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: color,
          foregroundColor: foreground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
