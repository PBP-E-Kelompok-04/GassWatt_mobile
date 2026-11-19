import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather')),
      drawer: const LeftDrawer(showFeatures: true),
      body: const Center(
        child: Text(
          'Weather akan tersedia nanti.',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
