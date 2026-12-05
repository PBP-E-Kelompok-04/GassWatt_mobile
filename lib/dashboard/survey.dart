import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/transportation.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';

class SurveyPage extends StatefulWidget {
  const SurveyPage({super.key});

  @override
  State<SurveyPage> createState() => _SurveyPageState();
}

class _SurveyPageState extends State<SurveyPage> {
  static const _green = Color(0xFF168B61);
  static const _darkGreen = Color(0xFF073F31);

  final _searchController = TextEditingController();
  final List<_TransportEntry> _entries = [
    _TransportEntry(transportMode: 'krl_mrt_lrt', dailyDistanceKm: 30),
    _TransportEntry(transportMode: 'motor_ice', dailyDistanceKm: 4),
    _TransportEntry(transportMode: 'walk_bike', dailyDistanceKm: 1),
  ];

  String _searchQuery = '';
  int _selectedCategory = 1;

  List<_TransportEntry> get _filteredEntries {
    if (_searchQuery.isEmpty) return _entries;
    return _entries.where((entry) {
      final label = TransportationSurvey.transportChoices[entry.transportMode]!;
      return label.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Survey Inventaris',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: const LeftDrawer(showFeatures: true),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFB7E8B4), Color(0xFFF2F8F1)],
          ),
        ),
        child: Column(
          children: [
            const _SurveyIdentityHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _SurveySearchField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  const Text(
                    'Halo, Hannah! 👋',
                    style: TextStyle(
                      color: _green,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Mari isi survey kebiasaan sehari-harimu.',
                    style: TextStyle(
                      color: _darkGreen,
                      fontSize: 20,
                      height: 1.08,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pilih dan isi kebiasaan sehari-hari yang biasa kamu lakukan',
                    style: TextStyle(
                      color: Color(0xFF668275),
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SurveyCategoryTabs(
                    selectedIndex: _selectedCategory,
                    onSelected: (index) =>
                        setState(() => _selectedCategory = index),
                  ),
                  const SizedBox(height: 10),
                  if (_selectedCategory == 1)
                    _transportationContent()
                  else
                    _categoryPlaceholder(_selectedCategory),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _transportationContent() {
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
              const Text('🚌', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Transportasi',
                  style: TextStyle(
                    color: _darkGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '${_entries.length} moda transportasi',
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
              onPressed: () => _showEntryDialog(),
              icon: const Icon(Icons.add, size: 17),
              label: const Text(
                'Tambah Transportasi',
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
          if (_filteredEntries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Transportasi tidak ditemukan.',
                  style: TextStyle(color: Color(0xFF668275), fontSize: 12),
                ),
              ),
            )
          else
            ..._filteredEntries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TransportEntryCard(
                  entry: entry,
                  onEdit: () => _showEntryDialog(entry: entry),
                  onDelete: () => _deleteEntry(entry),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _categoryPlaceholder(int index) {
    const categories = ['Perangkat Listrik', 'Transportasi', 'Barang Reusable'];
    const categoryIcons = [
      Icons.electrical_services_outlined,
      Icons.directions_bus,
      Icons.recycling,
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FCF9),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(categoryIcons[index], color: _green, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Daftar ${categories[index]} akan ditampilkan di sini.',
              style: const TextStyle(
                color: Color(0xFF668275),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEntryDialog({_TransportEntry? entry}) async {
    final formKey = GlobalKey<FormState>();
    var selectedMode = entry?.transportMode ?? 'motor_ice';
    final distanceController = TextEditingController(
      text: entry?.dailyDistanceKm.toString() ?? '',
    );

    final result = await showDialog<_TransportEntry>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            entry == null ? 'Tambah Transportasi' : 'Edit Transportasi',
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedMode,
                  decoration: const InputDecoration(
                    labelText: 'Moda transportasi',
                  ),
                  items: TransportationSurvey.transportChoices.entries
                      .map(
                        (choice) => DropdownMenuItem(
                          value: choice.key,
                          child: Text(choice.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedMode = value);
                    }
                  },
                ),
                TextFormField(
                  controller: distanceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Jarak penggunaan (km/hari)',
                  ),
                  validator: (value) {
                    final distance = double.tryParse(
                      value?.replaceAll(',', '.') ?? '',
                    );
                    if (distance == null ||
                        !distance.isFinite ||
                        distance < 0) {
                      return 'Masukkan jarak yang valid.';
                    }
                    return null;
                  },
                ),
              ],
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
                final distance = double.parse(
                  distanceController.text.replaceAll(',', '.'),
                );
                Navigator.pop(
                  context,
                  _TransportEntry(
                    transportMode: selectedMode,
                    dailyDistanceKm: distance,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    distanceController.dispose();
    if (result == null || !mounted) return;

    setState(() {
      if (entry == null) {
        _entries.add(result);
      } else {
        final index = _entries.indexOf(entry);
        if (index != -1) _entries[index] = result;
      }
    });
  }

  Future<void> _deleteEntry(_TransportEntry entry) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus transportasi?'),
        content: Text(
          'Data ${TransportationSurvey.transportChoices[entry.transportMode]} '
          'akan dihapus dari daftar ini.',
        ),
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

    if (shouldDelete == true && mounted) {
      setState(() => _entries.remove(entry));
    }
  }
}

class _SurveyIdentityHeader extends StatelessWidget {
  const _SurveyIdentityHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFD8EFD1),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: const Row(
        children: [
          Icon(Icons.eco, color: Color(0xFF168B61), size: 22),
          SizedBox(width: 5),
          Text(
            'GassWatt',
            style: TextStyle(
              color: Color(0xFF073F31),
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          Spacer(),
          CircleAvatar(
            radius: 13,
            backgroundColor: Color(0xFFB7E9CD),
            child: Icon(Icons.person, color: Color(0xFF168B61), size: 17),
          ),
          SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nama User',
                style: TextStyle(
                  color: Color(0xFF073F31),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'nama@ui.ac.id',
                style: TextStyle(color: Color(0xFF607D6C), fontSize: 8),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SurveySearchField extends StatelessWidget {
  const _SurveySearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8EA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(fontSize: 11),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Search',
          hintStyle: TextStyle(
            color: Color(0xFF668275),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(Icons.search, color: Color(0xFFA8BCA9), size: 17),
          prefixIconConstraints: BoxConstraints(minWidth: 25, minHeight: 36),
          isDense: true,
        ),
      ),
    );
  }
}

class _SurveyCategoryTabs extends StatelessWidget {
  const _SurveyCategoryTabs({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _categories = [
    'Perangkat Listrik',
    'Transportasi',
    'Barang Reusable',
  ];
  static const _categoryIcons = [
    Icons.electrical_services_outlined,
    Icons.directions_bus,
    Icons.recycling,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_categories.length, (index) {
        final selected = index == selectedIndex;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == _categories.length - 1 ? 0 : 5,
            ),
            child: SizedBox(
              height: 34,
              child: FilledButton(
                onPressed: () => onSelected(index),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  backgroundColor: selected
                      ? _SurveyPageState._green
                      : const Color(0xFFDFF1DE),
                  foregroundColor: selected
                      ? Colors.white
                      : const Color(0xFF315D48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_categoryIcons[index], size: 12),
                      const SizedBox(width: 3),
                      Text(
                        _categories[index],
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _TransportEntry {
  const _TransportEntry({
    required this.transportMode,
    required this.dailyDistanceKm,
  });

  final String transportMode;
  final double dailyDistanceKm;

  double get dailyEmission =>
      dailyDistanceKm *
      (TransportationSurvey.emissionFactors[transportMode] ?? 0);
}

class _TransportEntryCard extends StatelessWidget {
  const _TransportEntryCard({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final _TransportEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final label = TransportationSurvey.transportChoices[entry.transportMode]!;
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
            label,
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
                child: _EntryMetric(
                  label: 'Jarak Penggunaan',
                  value: '${_formatDistance(entry.dailyDistanceKm)} Km',
                ),
              ),
              Expanded(
                child: _EntryMetric(
                  label: 'Emisi (kg CO₂e)',
                  value: entry.dailyEmission.toStringAsFixed(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _EntryActionButton(
                  label: 'Edit',
                  color: const Color(0xFFE8F4EC),
                  foreground: const Color(0xFF167B59),
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _EntryActionButton(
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

String _formatDistance(double distance) {
  return distance == distance.roundToDouble()
      ? distance.toInt().toString()
      : distance.toStringAsFixed(2);
}
