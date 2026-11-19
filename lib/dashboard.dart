import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      drawer: const LeftDrawer(showFeatures: true),
      body: const Center(
        child: Text('Dashboard utama', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}

class FeaturePlaceholderPage extends StatelessWidget {
  const FeaturePlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      drawer: const LeftDrawer(showFeatures: true),
      body: Center(
        child: Text(
          '$title akan tersedia nanti.',
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
