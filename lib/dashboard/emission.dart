import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';

class EmissionPage extends StatelessWidget {
  const EmissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emission')),
      drawer: const LeftDrawer(showFeatures: true),
      body: const Center(
        child: Text(
          'Emission akan tersedia nanti.',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
