import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:gasswatt_mobile/models/saved_location.dart';

class WeatherMap extends StatelessWidget {
  const WeatherMap({
    super.key,
    required this.selectedLocation,
  });

  final SavedLocation? selectedLocation;

  @override
  Widget build(BuildContext context) {
    final location = selectedLocation;

    if (location == null) {
      return Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 188, 215, 174),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 48, color: Color.fromARGB(255, 19, 60, 43))
          ],
        ),
      );
    }

    final point = LatLng(location.latitude, location.longitude);

    return SizedBox(
      height: 220,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: FlutterMap(
          key: ValueKey(
            '${location.latitude},${location.longitude}',
          ),
          options: MapOptions(
            initialCenter: point,
            initialZoom: 13,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.gasswatt_mobile',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 50,
                  height: 50,
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ],
            ),
            SimpleAttributionLayer.singleLink(
              text: '© OpenStreetMap contributors',
            ),
          ],
        ),
      ),
    );
  }
}