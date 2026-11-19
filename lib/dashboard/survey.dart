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
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            SearchWidget(),
            Expanded(
              child: Center(
                child: Text(
                  'Survey akan tersedia nanti.',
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
