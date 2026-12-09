import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/config.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key, required this.children, required this.color});
  final List<Widget> children;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class WeatherTitle extends StatelessWidget {
  const WeatherTitle({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color.fromARGB(255, 19, 60, 43),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class WeatherStat extends StatelessWidget {
  const WeatherStat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });
  final String? icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (icon != null)
          Image.network(
            '$apiBaseUrl$icon',
            width: 36,
            height: 36,
            fit: BoxFit.contain,
          )
        else
          const SizedBox(height: 6),

        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class WeatherDetail extends StatelessWidget {
  const WeatherDetail({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });
  final String? icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: icon != null
          ? Image.network(
              '$apiBaseUrl$icon',
              width: 25,
              height: 25,
              fit: BoxFit.contain,
            )
          : const SizedBox(height: 5),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
