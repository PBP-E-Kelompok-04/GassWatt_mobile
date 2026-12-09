import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/admin_service.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class AdminUsersPage extends StatefulWidget {
  final String? authToken;
  final AdminService? adminService;

  const AdminUsersPage({super.key, this.authToken, this.adminService});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  late AdminService _adminService;

  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'active', 'inactive'
  String _sortBy = 'newest';
  List<JsonMap> _users = [];

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthState>();
    final token = widget.authToken ?? authState.token;
    _adminService = widget.adminService ?? AdminService(token: token);
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final usersRes = await _adminService.getUsers();
      if (!mounted) return;
      setState(() {
        _users = usersRes;
        _isLoading = false;
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data pengguna: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteUser(int userId, String username) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFF7FBF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Hapus Pengguna',
          style: TextStyle(
            color: Color(0xFF0E452B),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text('Yakin ingin menghapus akun pengguna "$username"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF5D7568)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _adminService.deleteUser(userId);
      await _fetchUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pengguna "$username" berhasil dihapus')),
        );
      }
    } on AdminApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menghapus pengguna: $e')));
      }
    }
  }

  List<JsonMap> get _filteredUsers {
    final result = _users.where((u) {
      final username = (u['username'] ?? '').toString().toLowerCase();
      final fullName = (u['full_name'] ?? '').toString().toLowerCase();
      final email = (u['email'] ?? '').toString().toLowerCase();
      final isActive = u['is_active'] ?? true;

      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          username.contains(q) ||
          fullName.contains(q) ||
          email.contains(q);

      final matchesStatus =
          _statusFilter == 'all' ||
          (_statusFilter == 'active' && isActive == true) ||
          (_statusFilter == 'inactive' && isActive == false);

      return matchesQuery && matchesStatus;
    }).toList();

    double getEmission(JsonMap user) =>
        ((user['total_emission'] ?? user['total_emisi'] ?? 0) as num)
            .toDouble();

    String getName(JsonMap user) =>
        (user['full_name'] ?? user['nama'] ?? user['username'] ?? '')
            .toString()
            .toLowerCase();

    switch (_sortBy) {
      case 'emission_desc':
        result.sort((a, b) => getEmission(b).compareTo(getEmission(a)));
      case 'emission_asc':
        result.sort((a, b) => getEmission(a).compareTo(getEmission(b)));
      case 'name_asc':
        result.sort((a, b) => getName(a).compareTo(getName(b)));
      case 'newest':
      default:
        break;
    }

    return result;
  }

  String _formatEmission(dynamic rawValue) {
    final val = ((rawValue ?? 0) as num).toDouble();
    return '${val.toStringAsFixed(1).replaceAll('.', ',')} kg CO₂e';
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();
    final currentUsername = authState.username;
    final filtered = _filteredUsers;

    return Scaffold(
      backgroundColor: const Color(0xFFE8F3DE),
      appBar: AppBar(
        title: const Text(
          'Kelola Pengguna',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF1F7D47),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang Data',
            onPressed: _fetchUsers,
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF3F8EE), Color(0xFFE3F1D8), Color(0xFFD6EAC8)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF1F7D47)),
                )
              : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(_errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _fetchUsers,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1F7D47),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF1F7D47),
                  onRefresh: _fetchUsers,
                  child: ListView(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF073F31)
                                  .withValues(alpha: 0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Baris Atas: Search Bar + Dropdown Filter Status
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth > 540;
                                final searchField = SizedBox(
                                  width: isWide ? 340 : double.infinity,
                                  child: TextField(
                                    onChanged: (val) =>
                                        setState(() => _searchQuery = val),
                                    decoration: InputDecoration(
                                      hintText: 'Cari nama atau email...',
                                      hintStyle: const TextStyle(
                                        color: Color(0xFF7D9689),
                                        fontSize: 14,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.search,
                                        color: Color(0xFF5D7568),
                                        size: 20,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFDCE8E0),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF1F7D47),
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                );

                                final statusDropdown = Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFFDCE8E0),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _statusFilter,
                                      icon: const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: Color(0xFF0E452B),
                                        size: 20,
                                      ),
                                      style: const TextStyle(
                                        color: Color(0xFF0E452B),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'all',
                                          child: Text('Semua Status'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'active',
                                          child: Text('Aktif'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'inactive',
                                          child: Text('Nonaktif'),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() => _statusFilter = val);
                                        }
                                      },
                                    ),
                                  ),
                                );

                                final sortDropdown = Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFFDCE8E0),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _sortBy,
                                      icon: const Icon(
                                        Icons.sort_rounded,
                                        color: Color(0xFF0E452B),
                                        size: 20,
                                      ),
                                      style: const TextStyle(
                                        color: Color(0xFF0E452B),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'newest',
                                          child: Text('Terbaru'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'emission_desc',
                                          child: Text('Emisi Tertinggi'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'emission_asc',
                                          child: Text('Emisi Terendah'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'name_asc',
                                          child: Text('Nama (A–Z)'),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() => _sortBy = val);
                                        }
                                      },
                                    ),
                                  ),
                                );
                                if (isWide) {
                                  return Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      searchField,
                                      Wrap(
                                        spacing: 10,
                                        children: [
                                          sortDropdown,
                                          statusDropdown,
                                        ],
                                      ),
                                    ],
                                  );
                                }
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    searchField,
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [sortDropdown, statusDropdown],
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 24),

                            // Tabel Pengguna (Responsive Horizontal Scroll untuk layar sempit)
                            LayoutBuilder(
                              builder: (context, constraints) {
                                const minTableWidth = 680.0;
                                final tableWidth =
                                    constraints.maxWidth > minTableWidth
                                    ? constraints.maxWidth
                                    : minTableWidth;

                                return SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: SizedBox(
                                    width: tableWidth,
                                    child: Column(
                                      children: [
                                        // Header Kolom
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                flex: 34,
                                                child: Text(
                                                  'PENGGUNA',
                                                  style: TextStyle(
                                                    color: Color(0xFF073F31),
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 0.4,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 18,
                                                child: Text(
                                                  'PERAN (ROLE)',
                                                  style: TextStyle(
                                                    color: Color(0xFF073F31),
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 0.4,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 18,
                                                child: Text(
                                                  'TOTAL EMISI',
                                                  style: TextStyle(
                                                    color: Color(0xFF073F31),
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 0.4,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 15,
                                                child: Center(
                                                  child: Text(
                                                    'STATUS',
                                                    style: TextStyle(
                                                      color: Color(0xFF073F31),
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      letterSpacing: 0.4,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 15,
                                                child: Center(
                                                  child: Text(
                                                    'AKSI',
                                                    style: TextStyle(
                                                      color: Color(0xFF073F31),
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      letterSpacing: 0.4,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Divider(
                                          height: 1,
                                          color: Color(0xFFDCE8E0),
                                        ),

                                        // Baris Data Pengguna
                                        if (filtered.isEmpty)
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 32,
                                            ),
                                            child: Center(
                                              child: Text(
                                                'Tidak ada pengguna yang sesuai pencarian.',
                                                style: TextStyle(
                                                  color: Color(0xFF7D9689),
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          )
                                        else
                                          ...filtered.map((user) {
                                            final int userId = user['id'] ?? 0;
                                            final String username =
                                                (user['username'] ?? '-')
                                                    .toString();
                                            final String displayName =
                                                (user['full_name'] ??
                                                        user['nama'] ??
                                                        username)
                                                    .toString();
                                            final String email =
                                                (user['email'] ?? '-')
                                                    .toString();
                                            final bool isAdmin =
                                                (user['is_staff'] == true) ||
                                                (user['is_superuser'] ==
                                                    true) ||
                                                (user['role'] == 'Admin');
                                            final bool isActive =
                                                user['is_active'] ?? true;
                                            final bool isSelf =
                                                (user['is_self'] == true) ||
                                                (currentUsername != null &&
                                                    currentUsername ==
                                                        username);
                                            final String initial =
                                                displayName.isNotEmpty
                                                ? displayName[0].toUpperCase()
                                                : '?';

                                            return Column(
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 14,
                                                      ),
                                                  child: Row(
                                                    children: [
                                                      // Kolom 1: Avatar Inisial + Nama + Email
                                                      Expanded(
                                                        flex: 34,
                                                        child: Row(
                                                          children: [
                                                            Container(
                                                              width: 40,
                                                              height: 40,
                                                              decoration: BoxDecoration(
                                                                color:
                                                                    const Color(
                                                                      0xFFDCF2DF,
                                                                    ),
                                                                shape: BoxShape
                                                                    .circle,
                                                                border: Border.all(
                                                                  color: const Color(
                                                                    0xFF3E9C5C,
                                                                  ),
                                                                  width: 1,
                                                                ),
                                                              ),
                                                              alignment:
                                                                  Alignment
                                                                      .center,
                                                              child: Text(
                                                                initial,
                                                                style: const TextStyle(
                                                                  color: Color(
                                                                    0xFF073F31,
                                                                  ),
                                                                  fontSize: 15,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              width: 12,
                                                            ),
                                                            Expanded(
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    displayName,
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    style: const TextStyle(
                                                                      color: Color(
                                                                        0xFF073F31,
                                                                      ),
                                                                      fontSize:
                                                                          14.5,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    height: 2,
                                                                  ),
                                                                  Text(
                                                                    email.isEmpty
                                                                        ? '-'
                                                                        : email,
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    style: const TextStyle(
                                                                      color: Color(
                                                                        0xFF7D9689,
                                                                      ),
                                                                      fontSize:
                                                                          12.5,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),

                                                      // Kolom 2: Peran (Role)
                                                      Expanded(
                                                        flex: 18,
                                                        child: Text(
                                                          isAdmin
                                                              ? 'Admin'
                                                              : 'Pengguna',
                                                          style:
                                                              const TextStyle(
                                                                color: Color(
                                                                  0xFF0E452B,
                                                                ),
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                        ),
                                                      ),

                                                      // Kolom 3: Total Emisi
                                                      Expanded(
                                                        flex: 18,
                                                        child: Text(
                                                          _formatEmission(
                                                            user['total_emission'] ??
                                                                user['total_emisi'],
                                                          ),
                                                          style:
                                                              const TextStyle(
                                                                color: Color(
                                                                  0xFF073F31,
                                                                ),
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                        ),
                                                      ),

                                                      // Kolom 4: Status Badge Pill
                                                      Expanded(
                                                        flex: 15,
                                                        child: Center(
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      14,
                                                                  vertical: 4,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  Colors.white,
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    20,
                                                                  ),
                                                              border: Border.all(
                                                                color: isActive
                                                                    ? const Color(
                                                                        0xFF3E9C5C,
                                                                      )
                                                                    : const Color(
                                                                        0xFFAEBDB5,
                                                                      ),
                                                                width: 1,
                                                              ),
                                                            ),
                                                            child: Text(
                                                              isActive
                                                                  ? 'Aktif'
                                                                  : 'Nonaktif',
                                                              style: TextStyle(
                                                                color: isActive
                                                                    ? const Color(
                                                                        0xFF1F7D47,
                                                                      )
                                                                    : const Color(
                                                                        0xFF7D9689,
                                                                      ),
                                                                fontSize: 12.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),

                                                      // Kolom 5: Aksi (Hapus / Akun Anda)
                                                      Expanded(
                                                        flex: 15,
                                                        child: Center(
                                                          child: isSelf
                                                              ? const Text(
                                                                  'Akun Anda',
                                                                  style: TextStyle(
                                                                    color: Color(
                                                                      0xFF8FA398,
                                                                    ),
                                                                    fontSize:
                                                                        13,
                                                                    fontStyle:
                                                                        FontStyle
                                                                            .italic,
                                                                  ),
                                                                )
                                                              : IconButton(
                                                                  icon: const Icon(
                                                                    Icons
                                                                        .delete_outline,
                                                                    color: Colors
                                                                        .red,
                                                                    size: 20,
                                                                  ),
                                                                  tooltip: 'Hapus Pengguna',
                                                                  onPressed: () =>
                                                                      _deleteUser(
                                                                        userId,
                                                                        username,
                                                                      ),
                                                                ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const Divider(
                                                  height: 1,
                                                  color: Color(0xFFEDF4EF),
                                                ),
                                              ],
                                            );
                                          }),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 18),

                            // Footer: Menampilkan X dari Y pengguna
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  color: Color(0xFF0E452B),
                                  fontSize: 13.5,
                                ),
                                children: [
                                  const TextSpan(text: 'Menampilkan '),
                                  TextSpan(
                                    text: '${filtered.length}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const TextSpan(text: ' dari '),
                                  TextSpan(
                                    text: '${_users.length}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const TextSpan(text: ' pengguna'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
