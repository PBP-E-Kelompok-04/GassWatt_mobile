import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/search_widget.dart';

class SurveyPage extends StatelessWidget {
  const SurveyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey')),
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
                    'Mari isi survey kebiasaan sehari-harimu.',
                    style: TextStyle(
                      color: Color(0xFF133C2B),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Pilih dan isi kebiasaan sehari-hari yang biasa kamu lakukan',
                    style: TextStyle(
                      color: Color(0xFF133C2B),
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 32),

                  Row(children: [
                    Icon(Icons.train, size: 30),
                      Text(
                        'Transportasi',
                        style: TextStyle(
                          color: Color(0xFF073F31),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ]
                  ),
                  
                  SizedBox(height: 32),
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
                          Row(children: [
                            Icon(Icons.train, size: 40),
                              Text(
                                'Transportasi',
                                style: TextStyle(
                                  color: Color(0xFF073F31),
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ]
                          ),
                          
                          SizedBox(height: 8),
                          Text(
                            'Masukkan pemakaian transportasi kamu sehari-hari beserta jarak penggunaannya.',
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
