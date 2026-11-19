import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/search_widget.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather')),
      drawer: const LeftDrawer(showFeatures: true),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            SearchWidget(),
            Expanded(
              child: Center(
                child: Text(
                  'Weather akan tersedia nanti.',
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
