import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/infocard.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/search_widget.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      drawer: const LeftDrawer(showFeatures: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SearchWidget(),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: const [
                  Text(
                    'Mari kita lihat dampak baikmu hari ini',
                    style: TextStyle(
                      color: Color(0xFF133C2B),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 16),
                  InfoCard(
                    icon: Icons.cloud_outlined,
                    title: 'Pemakaian Hari Ini',
                    description: '0,12 kWh',
                  ),
                  SizedBox(height: 12),
                  InfoCard(
                    icon: Icons.eco_outlined,
                    title: 'Target pengurangan Minggu Ini',
                    description: '32,76 kg CO₂e',
                  ),
                  SizedBox(height: 12),
                  Card(
                    color:  Color(0xFFF9FCF9),
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(36)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily energy use',
                            style: TextStyle(
                              color: Color(0xFF073F31),
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'this week',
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
                  ),
                  SizedBox(height: 12),
                  Card(
                    color:  Color(0xFFF9FCF9),
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(36)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.lightbulb_outline, size: 40, color:  Color.fromARGB(255, 239, 136, 0)),
                          SizedBox(height: 8),
                          Text(
                            'Rekomendasi hari ini',
                            style: TextStyle(
                              color: Color(0xFF073F31),
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 200),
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
