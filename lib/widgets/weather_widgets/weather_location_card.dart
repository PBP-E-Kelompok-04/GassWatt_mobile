import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/models/saved_location.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/weather_widgets.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/weather_map.dart';

class WeatherLocationCard extends StatelessWidget {
  const WeatherLocationCard({
    super.key,
    required this.locationController,
    required this.searchLocations,
    required this.clearSearch,
    required this.isSearch,
    required this.error,
    required this.hasSearch,
    required this.searchResults,
    required this.selectLocation,
    required this.selectedLocation,
    required this.getCurrentLocation,
    required this.saveLocation,
    required this.savedLocations,
    required this.activateLocation,
    required this.updateLocation,
    required this.deleteLocation,
    required this.isBusy,
  });

  final TextEditingController locationController;
  final ValueChanged<String> searchLocations;
  final VoidCallback clearSearch;
  final bool isSearch;
  final String? error;
  final bool hasSearch;
  final List<SavedLocation> searchResults;
  final ValueChanged<SavedLocation> selectLocation;
  final SavedLocation? selectedLocation;
  final VoidCallback getCurrentLocation;
  final VoidCallback saveLocation;
  final List<SavedLocation> savedLocations;
  final ValueChanged<SavedLocation> activateLocation;
  final ValueChanged<SavedLocation> updateLocation;
  final ValueChanged<SavedLocation> deleteLocation;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return WeatherCard(
      color: Color.fromARGB(255, 248, 252, 249),
      children: [
        const WeatherTitle(title: 'Lokasi Anda'),
        const SizedBox(height: 12),
        TextField(
          enabled: !isBusy,
          controller: locationController,
          onSubmitted: searchLocations,
          onChanged: (_) => clearSearch(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Ketik nama Kota/daerah',
            prefixIcon: IconButton(
              icon: const Icon(Icons.search),
              onPressed: isBusy
                  ? null
                  : () => searchLocations(locationController.text),
            ),
            suffixIcon: IconButton(
              icon: const Icon(Icons.close),
              onPressed: isBusy
                  ? null
                  : () {
                      locationController.clear();
                      clearSearch();
                    },
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),

        if (isSearch) const LinearProgressIndicator(),
        if (error != null)
          Text(error!, style: const TextStyle(color: Colors.red)),
        if (hasSearch && searchResults.isEmpty)
          const Text('Lokasi tidak ditemukan.'),

        for (final location in searchResults)
          ListTile(
            enabled: !isBusy,
            leading: const Icon(Icons.location_on_outlined),
            title: Text(location.name),
            subtitle: Text('${location.latitude}, ${location.longitude}'),
            onTap: isBusy ? null : () => selectLocation(location),
          ),

        const SizedBox(height: 12),
        WeatherMap(selectedLocation: selectedLocation),
        const SizedBox(height: 12),
        const Text('Gunakan GPS atau cari lokasi di atas.'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: isBusy ? null : getCurrentLocation,
              child: const Text('GPS Perangkat'),
            ),
            ElevatedButton(
              onPressed: selectedLocation == null || isBusy
                  ? null
                  : saveLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 19, 60, 43),
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan Lokasi'),
            ),
          ],
        ),

        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text('Lokasi Tersimpan'),
          children: [
            if (savedLocations.isEmpty)
              const ListTile(title: Text('Belum ada lokasi tersimpan'))
            else
              for (final location in savedLocations)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    location.isActive
                        ? Icons.check_circle
                        : Icons.location_on_outlined,
                    color: Color.fromARGB(255, 19, 60, 43),
                  ),
                  title: Text(location.name),
                  subtitle: Text(location.isActive ? 'Lokasi aktif' : ''),
                  onTap: isBusy ? null : () => activateLocation(location),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: isBusy
                            ? null
                            : () => updateLocation(location),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: isBusy
                            ? null
                            : () => deleteLocation(location),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ],
    );
  }
}
