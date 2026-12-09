import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/electricity.dart';

class ElectricityForm extends StatefulWidget {
  const ElectricityForm({super.key, this.entry});

  final ElectricitySurvey? entry;

  @override
  State<ElectricityForm> createState() => _ElectricityFormState();
}

class _ElectricityFormState extends State<ElectricityForm> {
  final _formKey = GlobalKey<FormState>();
  final powerController = TextEditingController();

  bool get isEditing => widget.entry != null;

  String deviceType = 'lamp';
  String deviceName = '';
  int quantity = 1;
  int hours = 1;
  String notes = '';

  @override
  void initState() {
    super.initState();
    powerController.text = '10';

    if (isEditing) {
      final entry = widget.entry!;
      deviceType = entry.deviceType;
      deviceName = entry.deviceName ?? '';
      quantity = entry.quantity;
      hours = entry.dailyUsageHours;
      notes = entry.notes ?? '';
      powerController.text = entry.powerWatts.toString();
    }
  }

  @override
  void dispose() {
    powerController.dispose();
    super.dispose();
  }

  void submit() {
    if (!_formKey.currentState!.validate()) return;

    final electricity = ElectricitySurvey(
      deviceType: deviceType,
      deviceName: deviceType == 'other' ? deviceName.trim() : null,
      quantity: quantity,
      powerWatts: double.parse(
        powerController.text.trim().replaceAll(',', '.'),
      ),
      dailyUsageHours: hours,
      notes: notes.trim(),
    );

    Navigator.pop(context, electricity);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(isEditing ? 'Edit Perangkat' : 'Tambah Perangkat'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: deviceType,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Jenis Perangkat',
                  border: OutlineInputBorder(),
                ),
                items: ElectricitySurvey.deviceChoices.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    deviceType = value;
                    powerController.text =
                        ElectricitySurvey.standardPower[value]?.toString() ??
                        '';
                  });
                },
              ),

              if (deviceType == 'other') ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('device_name'),
                  initialValue: deviceName,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Nama Perangkat',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => deviceName = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Masukkan nama perangkat';
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('quantity'),
                initialValue: quantity.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Perangkat',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) =>
                    quantity = int.tryParse(value.trim()) ?? 0,
                validator: (value) {
                  final quantity = int.tryParse(value?.trim() ?? '');

                  if (quantity == null || quantity < 1) {
                    return 'Jumlah perangkat tidak valid';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('power'),
                controller: powerController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Daya (watt)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final input = value?.trim() ?? '';
                  final power = double.tryParse(input.replaceAll(',', '.'));

                  if (power == null || power < 0.01 || power > 9999.99) {
                    return 'Daya harus 0.01–9999.99 W';
                  }
                  if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(input)) {
                    return 'Maksimal 2 angka desimal';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('hours'),
                initialValue: hours.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Durasi (jam/hari)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => hours = int.tryParse(value.trim()) ?? 0,
                validator: (value) {
                  final hours = int.tryParse(value?.trim() ?? '');
                  if (hours == null || hours < 1 || hours > 24) {
                    return 'Durasi harus 1–24 jam';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('notes'),
                initialValue: notes,
                maxLength: 255,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => notes = value,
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
          onPressed: submit,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF198754),
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
