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
