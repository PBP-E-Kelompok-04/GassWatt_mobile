import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/infocard.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/search_widget.dart';

class EmissionPage extends StatelessWidget {
  const EmissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    //placeholder untuk kemudian mengambil data bersesuaian
    const cards = [
      InfoCard(
        icon: Icons.cloud_outlined,
        title: 'Emisi Hari Ini',
        description: '1,46 kg CO₂e',
      ),
      InfoCard(
        icon: Icons.eco_outlined,
        title: 'Penghematan Minggu Ini',
        description: '32,76 kg CO₂e',
      ),
      InfoCard(
        icon: Icons.speed,
        title: 'Eco Score (Weekly)',
        description: '77/100',
      ),
      InfoCard(
        icon: Icons.directions_car_outlined,
        title: 'Emisi Transportasi',
        description: '1,40 kg CO₂e/hari',
      ),
      InfoCard(
        icon: Icons.bolt_outlined,
        title: 'Emisi Perangkat Listrik',
        description: '0,09 kg CO₂e/hari',
      ),
      InfoCard(
        icon: Icons.recycling,
        title: 'Emisi Berhasil dihindari dari Barang Reusable',
        description: '0,03 kg CO₂e/hari',
      ),
      Text(
        'Dampak Positif Minggu Ini',
        style: TextStyle(
          color: Color.fromARGB(255, 0, 0, 0),
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
      InfoCard(
        icon: Icons.forest_outlined,
        title: 'Kebutuhan Serap',
        description: '24 Pohon/Hari',
      ),
      InfoCard(
        icon: Icons.directions_car_outlined,
        title: 'Perjalanan dihindari dalam seminggu',
        description: '84,0 Km',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Emission')),
      drawer: const LeftDrawer(showFeatures: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SearchWidget(),
            const SizedBox(height: 16),
            
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: cards.length + 2, 
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return const Text(
                      'Ringkasan Jejak Karbon & Dampak Kamu',
                      style: TextStyle(
                        color: Color.fromARGB(255, 0, 0, 0),
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    );
                  }

                  if (index <= cards.length) {
                    return cards[index - 1];
                  }                  
                  
                  return Card(
                    color: const Color(0xFFF9FCF9),
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(36),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jejak Karbon Harian',
                            style: TextStyle(
                              color: Color(0xFF073F31),
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'kg CO₂e selama 7 hari terakhir',
                            style: TextStyle(
                              color: Color(0xFF7D9689),
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 200),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) => const SizedBox(height: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
