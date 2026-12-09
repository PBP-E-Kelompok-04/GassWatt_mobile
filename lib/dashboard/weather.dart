import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:gasswatt_mobile/services/weather_api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/models/saved_location.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/current_weather_card.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/weather_location_card.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/weather_recommendation_card.dart';
import 'package:gasswatt_mobile/widgets/weather_widgets/weather_details.dart';
import 'package:gasswatt_mobile/widgets/dashboard_header.dart';
import 'package:gasswatt_mobile/widgets/dashboard_greeting.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  late final String token;
  late final WeatherApiClient api;
  final TextEditingController locationController = TextEditingController();

  SavedLocation? selectedLocation;
  List<SavedLocation> searchResults = [];
  List<SavedLocation> savedLocations = [];
  Map<String, dynamic>? weatherData;

  String selectedCategory = 'Energi';
  final List<String> categories = const ['Energi', 'Mobilitas', 'Lainnya'];

  bool isSearch = false;
  bool hasSearch = false;
  bool isLoadingWeather = false;
  bool isSavingLocation = false;
  bool isLoadingGPS = false;
  bool get isBusy => isSearch || isLoadingWeather || isSavingLocation || isLoadingGPS;
  String? error;

  @override
  void initState() {
    super.initState();
    token = context.read<AuthState>().token!;
    api = context.read<WeatherApiClient>();
    loadSavedLocations(loadActive: true);
  }

  @override
  void dispose() {
    locationController.dispose();
    super.dispose();
  }

  void clearSearch() {
    setState(() {
      searchResults = [];
      isSearch = false;
      hasSearch = false;
      error = null;
    });
  }

  Future<void> searchLocations(String q) async {
    q = q.trim();
    clearSearch();

    setState(() => isSearch = true);

    try {
      final results = await api.searchLocations(q, token: token);
      if (!mounted) return;
      setState(() {
        searchResults = results;
        hasSearch = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        error = 'Gagal mencari lokasi (${e.statusCode}): ${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'Gagal mencari lokasi: $e');
    } finally {
      if (mounted) {
        setState(() => isSearch = false);
      }
    }
  }

  Future<void> selectLocation(SavedLocation location) async {
    clearSearch();
    locationController.text = location.name;
    setState(() => selectedLocation = location);
    await loadWeather();
  }

  Future<void> loadWeather() async {
    final location = selectedLocation;
    if (location == null) return;
    setState(() {
      isLoadingWeather = true;
      weatherData = null;
      error = null;
    });

    try {
      final data = await api.getWeather(
        location.latitude,
        location.longitude,
        token: token,
      );
      if (!mounted) return;
      setState(() => weatherData = data);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        error = 'Gagal mengambil cuaca (${e.statusCode}): ${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'Gagal mengambil cuaca: $e');
    } finally {
      if (mounted) {
        setState(() => isLoadingWeather = false);
      }
    }
  }

  Future<void> loadSavedLocations({bool loadActive = false}) async {
    try {
      final results = await api.getSavedLocations(token: token);

      if (!mounted) return;
      setState(() => savedLocations = results);

      if (loadActive && selectedLocation == null) {
        for (final location in savedLocations) {
          if (location.isActive) {
            await selectLocation(location);
            break;
          }
        }
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil lokasi: $e')),
      );
    }
  }

  Future<void> saveLocation() async {
    final location = selectedLocation;
    if (location == null || isSavingLocation) return;

    setState(() => isSavingLocation = true);

    try {
      final saved = await api.saveLocation(location, token: token);

      if (!mounted) return;
      await loadSavedLocations();

      if (!mounted) return;
      if (selectedLocation == location) {
        setState(() => selectedLocation = saved);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi berhasil disimpan.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan lokasi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSavingLocation = false);
      }
    }
  }

  Future<void> activateLocation(SavedLocation location) async {
    final id = location.id;

    if (id == null || isSavingLocation) return;

    setState(() => isSavingLocation = true);

    try {
      final activated = await api.activateLocation(id, token: token);

      if (!mounted) return;

      await selectLocation(activated);

      if (!mounted) return;

      await loadSavedLocations();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengaktifkan lokasi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSavingLocation = false);
      }
    }
  }

  Future<void> updateLocation(SavedLocation location) async {
    final id = location.id;

    if (id == null || isSavingLocation) return;

    final _formKey = GlobalKey<FormState>();
    String name = location.name;

    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah Nama Lokasi'),
          content: Form(
            key: _formKey,
            child: TextFormField(
              initialValue: location.name,
              onChanged: (value) {
                name = value;
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama lokasi tidak boleh kosong.';
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Nama Lokasi',
                border: OutlineInputBorder(),
              ),
            ),
          ),   
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  Navigator.pop(context, name.trim());
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (!mounted || newName == null || isSavingLocation) return;

    setState(() => isSavingLocation = true);

    try {
      final updated = await api.updateLocation(id, newName, token: token);

      if (!mounted) return;

      if (selectedLocation?.id == id) {
        setState(() {
          selectedLocation = updated;
          locationController.text = updated.name;
        });
      }

      await loadSavedLocations();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lokasi berhasil diubah.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah lokasi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSavingLocation = false);
      }
    }
  }

  Future<void> deleteLocation(SavedLocation location) async {
    final id = location.id;

    if (id == null || isSavingLocation) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Lokasi'),
          content: Text('Apakah kamu yakin ingin menghapus ${location.name}?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Hapus',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true || isSavingLocation) return;

    setState(() => isSavingLocation = true);

    try {
      await api.deleteLocation(id, token: token);

      if (!mounted) return;

      if (selectedLocation?.id == id) {
        setState(() {
          selectedLocation = null;
          weatherData = null;
          isLoadingWeather = false;
          locationController.clear();
        });
      }

      await loadSavedLocations();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus lokasi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSavingLocation = false);
      }
    }
  }

  Future<void> getCurrentLocation() async {
    if (isBusy) return;
    setState(() => isLoadingGPS = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('GPS perangkat belum aktif.');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Aktifkan izin lokasi melalui pengaturan perangkat.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      final location = SavedLocation(
        name: 'Lokasi Saya (GPS)',
        latitude: position.latitude,
        longitude: position.longitude,
      );

      await selectLocation(location);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => isLoadingGPS = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthState>();
    final username = user.username ?? 'Hannah';
    final email = 'hannah@ui.ac.id';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        backgroundColor: const Color.fromARGB(255, 22, 137, 93),
        foregroundColor: const Color(0xFFFFFFFF),
      ),
      drawer: const LeftDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE4F6E8), Color(0xFFC5EBC9)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      DashboardHeader(username: username, email: email,),
                      const SizedBox(height: 22),
                      DashboardGreeting(username: username, text: 'Mari lihat cuaca dan rekomendasimu hari ini!'),
                      const SizedBox(height: 22),
                      CurrentWeatherCard(
                        selectedLocation: selectedLocation,
                        weatherData: weatherData,
                        isLoadingWeather: isLoadingWeather,
                        error: error,
                        loadWeather: loadWeather,
                        isBusy: isBusy,
                      ),

                      WeatherLocationCard(
                        locationController: locationController,
                        searchLocations: searchLocations,
                        clearSearch: clearSearch,
                        isSearch: isSearch,
                        error: error,
                        hasSearch: hasSearch,
                        searchResults: searchResults,
                        selectLocation: selectLocation,
                        selectedLocation: selectedLocation,
                        getCurrentLocation: getCurrentLocation,
                        saveLocation: saveLocation,
                        savedLocations: savedLocations,
                        activateLocation: activateLocation,
                        updateLocation: updateLocation,
                        deleteLocation: deleteLocation,
                        isBusy: isBusy,
                      ),

                      WeatherRecommendationCard(
                        weatherData: weatherData,
                        selectedCategory: selectedCategory,
                        categories: categories,
                        isLoadingWeather: isLoadingWeather,
                        onCategoryChanged: (category) {
                          setState(() => selectedCategory = category);
                        },
                      ),

                      WeatherDetails(weatherData: weatherData),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}