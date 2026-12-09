import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/weather_widgets.dart';

class WeatherDetails extends StatelessWidget {
  const WeatherDetails({super.key, required this.weatherData});

  final Map<String, dynamic>? weatherData;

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
        WeatherTitle(title: 'Detail Cuaca'),
        WeatherDetail(
          icon: weatherData?['icons']?['temp'],
          label: 'Suhu Udara',
          value: weatherValue('temperature', '°C'),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['aqi'],
          label: 'Kualitas Udara',
          value: weatherValue('aqi', ''),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['no2'],
          label: 'Polusi NO₂',
          value: weatherValue('nitrogen_dioxide', ' µg/m³'),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['humidity'],
          label: 'Kelembapan',
          value: weatherValue('humidity', '%'),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['rain'],
          label: 'Curah Hujan',
          value: weatherValue('precipitation', ' mm'),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['pop'],
          label: 'Peluang Hujan',
          value: weatherValue('pop', '%'),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['uv'],
          label: 'UV Index',
          value: weatherValue('uv_index', ''),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['wind'],
          label: 'Kecepatan Angin',
          value: weatherValue('wind_speed', ' km/jam'),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['cloud'],
          label: 'Awan',
          value: weatherValue('cloud_cover', '%'),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['code'],
          label: 'Weather Code',
          value: weatherValue('weather_code', ''),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['time'],
          label: 'Waktu',
          value: weatherValue('day_period', ''),
        ),
        WeatherDetail(
          icon: weatherData?['icons']?['observed'],
          label: 'Waktu Data',
          value: weatherValue('observed_at', ''),
        ),
      ],
    );
  }
}
