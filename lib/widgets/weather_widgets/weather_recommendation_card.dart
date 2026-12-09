import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/config.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/weather_widgets.dart';

class WeatherRecommendationCard extends StatelessWidget {
  const WeatherRecommendationCard({
    super.key,
    required this.weatherData,
    required this.selectedCategory,
    required this.categories,
    required this.isLoadingWeather,
    required this.onCategoryChanged,
  });

  final Map<String, dynamic>? weatherData;
  final String selectedCategory;
  final List<String> categories;
  final bool isLoadingWeather;
  final ValueChanged<String> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final recommendation =
        weatherData?['recommendations'] as Map<String, dynamic>?;
    final items =
        recommendation?[selectedCategory.toLowerCase()] as List<dynamic>? ?? [];
    return WeatherCard(
      color: Color.fromARGB(255, 248, 252, 249),
      children: [
        const WeatherTitle(title: 'Rekomendasi untukmu'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final category in categories)
              ChoiceChip(
                showCheckmark: false,
                label: Text(category),
                selected: selectedCategory == category,
                selectedColor: const Color.fromARGB(255, 35, 122, 85),
                labelStyle: TextStyle(
                  color: selectedCategory == category
                      ? Colors.white
                      : Colors.black,
                ),
                onSelected: (selected) {
                  if (selected) {
                    onCategoryChanged(category);
                  }
                },
              ),
          ],
        ),

        const SizedBox(height: 12),
        if (isLoadingWeather)
          const Text('Memuat rekomendasi...')
        else if (weatherData == null)
          const Text(
            'Pilih lokasi dan muat cuaca untuk mendapatkan rekomendasi ramah lingkungan.',
          )
        else
          for (final item in items)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F4EA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.network(
                    '$apiBaseUrl${item['icon']}',
                    width: 36,
                    height: 36,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'].toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 19, 60, 43),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['desc'].toString(),
                          style: const TextStyle(
                            color: Color(0xFF456658),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
