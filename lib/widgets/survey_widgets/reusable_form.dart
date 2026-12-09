import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/reusable_item.dart';

class ReusableForm extends StatefulWidget {
  const ReusableForm({super.key, this.entry});

  final ReusableItemSurvey? entry;

  @override
  State<ReusableForm> createState() => _ReusableFormState();
}

class _ReusableFormState extends State<ReusableForm> {
  static const _green = Color(0xFF14865D);
  static const _ink = Color(0xFF133C2B);

  final _formKey = GlobalKey<FormState>();
  late String _type;
  late final TextEditingController _qty;
  late final TextEditingController _uses;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _type = e?.itemType ?? 'botol_minum';
    _qty = TextEditingController(text: '${e?.quantity ?? 1}');
    _uses = TextEditingController(text: '${e?.usesPerWeek ?? 7}');
    _notes = TextEditingController(text: e?.notes ?? '');
  }

  @override
  void dispose() {
    _qty.dispose();
    _uses.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _validatePositiveInt(String? value) {
    final n = int.tryParse(value ?? '');
    if (n == null || n < 1) return 'Masukkan angka minimal 1.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.entry != null;
    return AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        editing ? 'Edit Barang Reusable' : 'Tambah Barang Reusable',
        style: const TextStyle(
          color: _ink,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Jenis barang'),
              items: ReusableItemSurvey.itemChoices.entries
                  .map((c) => DropdownMenuItem(
                        value: c.key,
                        child: Text(c.value),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _type = v);
              },
            ),
            TextFormField(
              controller: _qty,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah'),
              validator: _validatePositiveInt,
            ),
            TextFormField(
              controller: _uses,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Pemakaian per minggu'),
              validator: _validatePositiveInt,
            ),
            TextFormField(
              controller: _notes,
              maxLength: 255,
              decoration:
                  const InputDecoration(labelText: 'Catatan (opsional)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: _green),
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _green,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              ReusableItemSurvey(
                itemType: _type,
                quantity: int.parse(_qty.text),
                usesPerWeek: int.parse(_uses.text),
                notes: _notes.text.trim(),
              ),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}