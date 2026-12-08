import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/models/transportation.dart';
import 'package:gasswatt_mobile/services/transportation_api_client.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/dashboard/electricity_survey.dart';
import 'package:provider/provider.dart';

class SurveyPage extends StatefulWidget {
  const SurveyPage({super.key, this.apiClient});

  final TransportationApiClient? apiClient;

  @override
  State<SurveyPage> createState() => _SurveyPageState();
}

class _SurveyPageState extends State<SurveyPage> {
  static const _green = Color(0xFF198754);
  static const _darkGreen = Color(0xFF0E4D2D);
  static const _mintCard = Color(0xFFF3F9F4);
  static const _softGreenButton = Color(0xFFE6F3EA);
  static const _orangeDelete = Color(0xFFFA4800);

  late final TransportationApiClient _transportationApiClient;
  late final String _authToken;
  final List<TransportationSurvey> _entries = [];

  String? _selectedTransportMode;
  int _selectedCategory = 1;
  bool _isLoadingTransportations = true;
  bool _isSavingTransportation = false;
  bool _isEntryDialogOpen = false;
  String? _transportationsError;

  @override
  void initState() {
    super.initState();
    _transportationApiClient = widget.apiClient ?? TransportationApiClient();
    final token = context.read<AuthState>().token;
    if (token == null) {
      throw StateError('SurveyPage requires an authenticated session.');
    }
    _authToken = token;
    _loadTransportations();
  }

  Future<void> _loadTransportations() async {
    setState(() {
      _isLoadingTransportations = true;
      _transportationsError = null;
    });

    try {
      final transportations = await _transportationApiClient
          .getTransportations(token: _authToken);
      if (!mounted) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(transportations);
        _isLoadingTransportations = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _transportationsError = error.toString();
        _isLoadingTransportations = false;
      });
    }
  }

  List<TransportationSurvey> get _filteredEntries {
    return _entries
        .where(
          (entry) =>
              _selectedTransportMode == null ||
              entry.transportMode == _selectedTransportMode,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Survey Inventaris',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: const LeftDrawer(showFeatures: true),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 360;
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE4F6E8), Color(0xFFC5EBC9)],
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 14 : 20,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SurveyIdentityHeader(),
                  const SizedBox(height: 20),
                  const Text(
                    'Halo, Hannah! 👋',
                    style: TextStyle(
                      color: _green,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Mari isi survey kebiasaan\nsehari-harimu.',
                    style: TextStyle(
                      color: Color(0xFF1F2D24),
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pilih dan isi kebiasaan sehari-hari yang biasa kamu lakukan',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SurveyCategoryTabs(
                    selectedIndex: _selectedCategory,
                    onSelected: (index) =>
                        setState(() => _selectedCategory = index),
                  ),
                  const SizedBox(height: 18),
                  if (_selectedCategory == 0)
                    ElectricityContent(compact: compact)
                  else if (_selectedCategory == 1)
                    _transportationContent(compact: compact)
                  else
                    _categoryPlaceholder(_selectedCategory, compact: compact),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _transportationContent({required bool compact}) {
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        color: _mintCard,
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
                      '${_entries.length} moda transportasi',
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
              onPressed: _isSavingTransportation || _isEntryDialogOpen
                  ? null
                  : () => _showEntryDialog(),
              icon: _isSavingTransportation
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
                _isSavingTransportation
                    ? 'Menyimpan...'
                    : 'Tambah Transportasi',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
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
            selectedMode: _selectedTransportMode,
            onChanged: (mode) => setState(() => _selectedTransportMode = mode),
          ),
          const SizedBox(height: 18),
          if (_isLoadingTransportations)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_transportationsError != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Text(
                    'Gagal memuat data transportasi: $_transportationsError',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                  TextButton(
                    onPressed: _loadTransportations,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          else if (_filteredEntries.isEmpty)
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
            ..._filteredEntries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _TransportationSurveyCard(
                  entry: entry,
                  onEdit: () => _showEntryDialog(entry: entry),
                  onDelete: () => _deleteEntry(entry),
                  compact: compact,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _categoryPlaceholder(int index, {required bool compact}) {
    const categories = ['Perangkat Listrik', 'Transportasi', 'Barang Reusable'];
    const categoryIcons = [
      Icons.electrical_services_outlined,
      Icons.directions_bus,
      Icons.recycling,
    ];
    return Container(
      padding: EdgeInsets.all(compact ? 16 : 20),
      decoration: BoxDecoration(
        color: _mintCard,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(categoryIcons[index], color: _green, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Daftar ${categories[index]} akan ditampilkan di sini.',
              style: const TextStyle(
                color: Color(0xFF1F2D24),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEntryDialog({TransportationSurvey? entry}) async {
    if (_isEntryDialogOpen || _isSavingTransportation) return;
    setState(() => _isEntryDialogOpen = true);

    final distanceController = TextEditingController(
      text: entry?.dailyDistanceKm.toString() ?? '',
    );
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<TransportationSurvey>(
      context: context,
      builder: (_) => _TransportationSurveyDialog(
        entry: entry,
        distanceController: distanceController,
      ),
    );

    TransportationSurvey? dialogResult;
    try {
      dialogResult = await navigator.push(route);
      await route.completed;
    } finally {
      distanceController.dispose();
      if (mounted) {
        setState(() => _isEntryDialogOpen = false);
      }
    }

    final result = dialogResult;
    if (result == null || !mounted) return;

    await _saveTransportation(result, existingEntry: entry);
  }

  Future<void> _saveTransportation(
    TransportationSurvey formSurvey, {
    TransportationSurvey? existingEntry,
  }) async {
    setState(() => _isSavingTransportation = true);
    try {
      late final TransportationSurvey saved;
      if (existingEntry == null) {
        saved = await _transportationApiClient.createTransportation(
          formSurvey,
          token: _authToken,
        );
      } else {
        final id = existingEntry.id;
        if (id == null) {
          throw StateError('ID transportasi tidak tersedia untuk diperbarui.');
        }
        saved = await _transportationApiClient.updateTransportation(
          id,
          formSurvey,
          token: _authToken,
        );
      }
      if (!mounted) return;

      setState(() {
        if (existingEntry == null) {
          _entries.insert(0, saved);
        } else {
          final index = _entries.indexOf(existingEntry);
          if (index != -1) {
            _entries[index] = saved;
          }
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingEntry == null
                ? 'Data transportasi berhasil ditambahkan.'
                : 'Data transportasi berhasil diperbarui.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal menyimpan data: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingTransportation = false);
      }
    }
  }

  Future<void> _deleteEntry(TransportationSurvey entry) async {
    if (_isSavingTransportation || _isEntryDialogOpen) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Hapus transportasi?',
          style: TextStyle(
            color: _darkGreen,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          'Data ${TransportationSurvey.transportChoices[entry.transportMode]} '
          'akan dihapus dari daftar ini.',
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: _green),
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _orangeDelete,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;

    final id = entry.id;
    if (id == null) {
      setState(() => _entries.remove(entry));
      return;
    }

    setState(() => _isSavingTransportation = true);
    try {
      await _transportationApiClient.deleteTransportation(
        id,
        token: _authToken,
      );
      if (!mounted) return;
      setState(() => _entries.remove(entry));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data transportasi berhasil dihapus.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal menghapus data: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingTransportation = false);
      }
    }
  }
}

class _TransportationSurveyDialog extends StatefulWidget {
  const _TransportationSurveyDialog({
    required this.entry,
    required this.distanceController,
  });

  final TransportationSurvey? entry;
  final TextEditingController distanceController;

  @override
  State<_TransportationSurveyDialog> createState() =>
      _TransportationSurveyDialogState();
}

class _TransportationSurveyDialogState
    extends State<_TransportationSurveyDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedMode;

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.entry?.transportMode ?? 'motor_ice';
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.entry != null;
    return AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        isEditing ? 'Edit Transportasi' : 'Tambah Transportasi',
        style: const TextStyle(
          color: _SurveyPageState._darkGreen,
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
              initialValue: _selectedMode,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Moda transportasi'),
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
                  setState(() => _selectedMode = value);
                }
              },
            ),
            TextFormField(
              controller: widget.distanceController,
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
                if (distance == null || !distance.isFinite || distance < 0) {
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
          style: TextButton.styleFrom(foregroundColor: _SurveyPageState._green),
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _SurveyPageState._green,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final distance = double.parse(
              widget.distanceController.text.replaceAll(',', '.'),
            );
            Navigator.pop(
              context,
              TransportationSurvey(
                id: widget.entry?.id,
                user: widget.entry?.user,
                transportMode: _selectedMode,
                dailyDistanceKm: distance,
                notes: widget.entry?.notes,
              ),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _SurveyIdentityHeader extends StatelessWidget {
  const _SurveyIdentityHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: _SurveyPageState._green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.eco_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'GassWatt',
                    style: TextStyle(
                      color: _SurveyPageState._darkGreen,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0xFFD8E1D9),
                    child: Icon(
                      Icons.person,
                      color: _SurveyPageState._green,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nama User',
                        style: TextStyle(
                          color: _SurveyPageState._darkGreen,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'hannah@ui.ac.id',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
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
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: List.generate(_categories.length, (index) {
          final selected = index == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                constraints: const BoxConstraints(minHeight: 62),
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 5),
                decoration: BoxDecoration(
                  color: selected
                      ? _SurveyPageState._green
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _categoryIcons[index],
                      size: 16,
                      color: selected ? Colors.white : Colors.black54,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _categories[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.1,
                        fontWeight: FontWeight.bold,
                        color: selected ? Colors.white : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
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
                  color: _SurveyPageState._softGreenButton,
                  foreground: _SurveyPageState._green,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _EntryActionButton(
                  label: 'Hapus',
                  color: _SurveyPageState._orangeDelete,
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
