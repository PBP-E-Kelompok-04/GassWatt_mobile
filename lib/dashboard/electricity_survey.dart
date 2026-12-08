import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:gasswatt_mobile/models/electricity.dart';

import 'package:gasswatt_mobile/services/electricity_api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';

import 'package:gasswatt_mobile/widgets/electricity_widgets/electricity_summary.dart';
import 'package:gasswatt_mobile/widgets/electricity_widgets/electricity_device_card.dart';
import 'package:gasswatt_mobile/widgets/electricity_widgets/electricity_form.dart';

class ElectricityContent extends StatefulWidget {
  const ElectricityContent({super.key, required this.compact});

  final bool compact;

  @override
  State<ElectricityContent> createState() => _ElectricityContentState(); 
}

class _ElectricityContentState extends State<ElectricityContent> {
  late final String token;
  late final ElectricityApiClient api;
  List<ElectricitySurvey> entries = [];
  bool loading = true, busy = false;
  String? error;
  String? selectedType;
  static const green = Color(0xFF14865D);
  static const ink = Color(0xFF133C2B);

  @override
  void initState() { 
    super.initState(); 
    token = context.read<AuthState>().token!;
    api = context.read<ElectricityApiClient>();
    load(); 
  }

  List<ElectricitySurvey> get filteredEntries {
    return entries
        .where(
          (entry) =>
              selectedType == null ||
              entry.deviceType == selectedType,
        )
        .toList();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await api.getElectricity(token: token);

      if (!mounted) return;

      setState(() {
        entries = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return; 
      setState(() {
        error = e.toString(); 
        loading = false; 
      }); 
    }
  }

  Future<void> edit([ElectricitySurvey? entry]) async {
    if (busy) return;
    setState(() => busy = true);
    
    try {
      final result = await showDialog<ElectricitySurvey>(
        context: context, 
        builder: (_) => ElectricityForm(entry: entry)
      );
      if (!mounted || result == null) return;

      if (entry == null) { 
        await api.createElectricity(result, token: token); 
      }
      else { 
        await api.updateElectricity(entry.id!, result, token: token);
      }
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Perangkat berhasil disimpan.')));
      await load();
    } catch (e) { 
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e'))); 
      }
    } finally { 
      if (mounted) setState(() => busy = false); 
    }
  }

  Future<void> delete(ElectricitySurvey entry) async {
    if (busy || entry.id == null) return;
    setState(() => busy = true);

    try {
      final confirmed = await showDialog<bool>(
        context: context, 
        builder: (context) => AlertDialog(
          title: const Text('Hapus perangkat?'), 
          content: Text('Hapus ${entry.label} dari survey?'), 
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false), 
              child: const Text('Batal')
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true), 
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF4800)), child: const Text('Hapus')
            )
          ]
        ));

      if (!mounted || confirmed != true) return;
      await api.deleteElectricity(entry.id!, token: token);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Perangkat berhasil dihapus.')));
      await load();
    } catch (e) { 
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
      }
    } finally { 
      if (mounted) setState(() => busy = false); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = busy || loading;

    final total = entries.fold<double>(0, (sum, e) => sum + e.dailyEmissionCo2);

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
                  color: const Color(0xFFFFEFC9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bolt,
                  color: Color(0xFFA65A10),
                ),
              ),

              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Perangkat Listrik',
                      style: TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      loading || error != null ? 'Survey listrik' : '${entries.length} perangkat tercatat',
                      style: const TextStyle(
                        fontSize: 12,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Text(
            'Masukkan pemakaian perangkat listrik per hari. '
            'Gunakan daya dalam watt jika tersedia.',
            style: TextStyle(
              fontSize: 12,
              color: ink,
            ),
          ),

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: disabled || error != null ? null : () => edit(),
              icon: const Icon(Icons.add),
              label: Text(
                busy ? 'Memproses...' : 'Tambah Perangkat',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: green,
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
              border: Border.all(
                color: const Color(0xFFD5E5D9),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedType,
                hint: const Text(
                  'Semua jenis perangkat',
                  style: TextStyle(color: ink),
                ),
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: ink,
                ),
                style: const TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Semua jenis perangkat'),
                  ),
                  ...ElectricitySurvey.deviceChoices.entries.map(
                    (entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedType = value;
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 12),
          if (loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )

          else if (error != null)
            Column(
              children: [
                Text(
                  'Gagal memuat data: $error',
                  style: const TextStyle(color: Color.fromRGBO(244, 67, 54, 1)),
                ),
                TextButton(
                  onPressed: busy ? null : load,
                  child: const Text('Coba lagi'),
                ),
              ],
            )

          else ...[
            if (filteredEntries.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(entries.isEmpty ? 'Belum ada perangkat listrik.' : 'Tidak ada perangkat dalam kategori ini.'),
                ),
              ),

            for (final entry in filteredEntries)
              ElectricityDeviceCard(
                entry: entry,
                onEdit: disabled || entry.id == null ? null : () => edit(entry),
                onDelete: disabled || entry.id == null ? null : () => delete(entry),
              ),

            ElectricitySummary(count: entries.length, total: total),
          ],
        ],
      ),
    );
  }
}