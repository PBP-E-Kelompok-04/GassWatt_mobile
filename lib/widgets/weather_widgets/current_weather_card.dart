import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/saved_location.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/weather_widgets.dart';
import 'package:gasswatt_mobile/config.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.selectedLocation,
    required this.weatherData,
    required this.isLoadingWeather,
    required this.error,
    required this.loadWeather,
    required this.isBusy,
  });

  final SavedLocation? selectedLocation;
  final Map<String, dynamic>? weatherData;
  final bool isLoadingWeather;
  final String? error;
  final VoidCallback loadWeather;
  final bool isBusy;

  String weatherValue(String key, [String unit = '']) {
    final value = weatherData?[key];
    if (value == null) return '-';
    return '$value$unit';
  }

  @override
  Widget build(BuildContext context) {
    return WeatherCard(
      color: Color.fromARGB(255, 248, 252, 249),
      children: [
        const WeatherTitle(title: 'Cuaca Saat Ini'),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.location_on, color: Colors.red),
            SizedBox(width: 6),
            Expanded(
              child: Text(selectedLocation?.name ?? 'Belum Memilih Lokasi'),
            ),
          ],
        ),

        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weatherData == null
                        ? '--°C'
                        : weatherValue('temperature', '°C'),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 19, 60, 43),
                    ),
                  ),
                  Text(
                    weatherData?['weather_desc']?.toString() ??
                        'Pilih Lokasi Anda',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),
            if (weatherData?['weather_icon'] != null)
              Image.network(
                '$apiBaseUrl${weatherData?['weather_icon']}',
                width: 76,
                height: 76,
                fit: BoxFit.contain,
              )
            else
              const Icon(Icons.wb_cloudy, size: 76),
          ],
        ),
        if (isLoadingWeather) const LinearProgressIndicator(),
        if (error != null)
          Text(error!, style: const TextStyle(color: Colors.red)),

        if (weatherData != null)
          Text(
            'Data: ${weatherValue('observed_at')} (${weatherValue('timezone')})',
          ),

        TextButton.icon(
          onPressed: selectedLocation == null || isBusy ? null : loadWeather,
          icon: const Icon(Icons.refresh),
          label: const Text('Perbarui Cuaca'),
        ),

        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: Color.fromARGB(255, 230, 242, 233),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: WeatherStat(
                  icon: weatherData?['icons']?['uv'],
                  label: 'UV Index',
                  value: weatherValue('uv_index', ''),
                ),
              ),
              Expanded(
                child: WeatherStat(
                  icon: weatherData?['icons']?['rain'],
                  label: 'Curah Hujan',
                  value: weatherValue('precipitation', ' mm'),
                ),
              ),
              Expanded(
                child: WeatherStat(
                  icon: weatherData?['icons']?['pop'],
                  label: 'Peluang Hujan',
                  value: weatherValue('pop', '%'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
