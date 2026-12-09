import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/infocard.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/search_widget.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      drawer: const LeftDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SearchWidget(),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  const Text(
                    'Admin Portal GassWatt',
                    style: TextStyle(
                      color: Color(0xFF133C2B),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const InfoCard(
                    icon: Icons.people_outline,
                    title: 'Total Pengguna Terdaftar',
                    description: '24 Pengguna Aktif',
                  ),
                  const SizedBox(height: 12),
                  const InfoCard(
                    icon: Icons.eco_outlined,
                    title: 'Total Emisi Keseluruhan',
                    description: '1.245,80 kg CO₂e',
                  ),
                  const SizedBox(height: 12),
                  const InfoCard(
                    icon: Icons.help_outline,
                    title: 'Total FAQ Aktif',
                    description: '8 Pertanyaan',
                  ),
                  const SizedBox(height: 16),
                  // Bagian 1: Kelola Pengguna
                  Card(
                    color: const Color(0xFFF9FCF9),
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(36)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.manage_accounts_outlined,
                                size: 32,
                                color: Color(0xFF073F31),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Kelola Pengguna',
                                style: TextStyle(
                                  color: Color(0xFF073F31),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Pantau dan kelola daftar akun pengguna terdaftar.',
                            style: TextStyle(
                              color: Color(0xFF7D9689),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFF133C2B),
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            title: const Text(
                              'admin',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text('Admin • Aktif'),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () {},
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Bagian 2: Kelola FAQ
                  Card(
                    color: const Color(0xFFF9FCF9),
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(36)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.question_answer_outlined,
                                    size: 32,
                                    color: Color(0xFF073F31),
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Kelola FAQ',
                                    style: TextStyle(
                                      color: Color(0xFF073F31),
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: () {},
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Tambah'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF133C2B),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tambah, ubah, dan hapus pertanyaan umum (maks. 250 karakter).',
                            style: TextStyle(
                              color: Color(0xFF7D9689),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Bagaimana cara menghitung emisi karbon harian?',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text(
                              'Isi survei transportasi, listrik, dan barang reusable pada menu Dashboard.',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Color(0xFF073F31),
                                  ),
                                  onPressed: () {},
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
