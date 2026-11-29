import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/search_widget.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  static const darkGreen = Color.fromARGB(255, 19, 60, 43);
  static const lightGreen = Color.fromARGB(255, 216, 234, 207);
  String selectedCategory = 'Energi';
  String searchQuery = '';
  final TextEditingController locationController = TextEditingController();

  final Map<String, List<String>> recommendations = const {
    'Energi': ['Pilih lokasi untuk mendapatkan rekomendasi ramah lingkungan.'],
    'Mobilitas': ['Pilih lokasi untuk mendapatkan rekomendasi ramah lingkungan.'],
    'Lainnya': ['Pilih lokasi untuk mendapatkan rekomendasi ramah lingkungan.'],
  };

  @override
  void dispose() {
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
      ),
      drawer: const LeftDrawer(showFeatures: true),
      backgroundColor: const Color.fromARGB(255, 242, 247, 242),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              SearchWidget(onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              }),

              const SizedBox(height: 16),

              Expanded(
                child: ListView(
                  children: [
                    const Text(
                      'Weather Dashboard',
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                    )),

                    const SizedBox(height: 16),
                    buildCurrentWeather(),
                    buildLocation(),
                    buildRecommendations(),
                    buildWeatherDetails(),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCurrentWeather() {
    return WeatherCard(
      color: lightGreen,
      children: [
        const WeatherTitle(title: 'Cuaca Saat Ini'),
        const SizedBox(height: 12),
        const Row(
          children: [
            Icon(Icons.location_on, color: Colors.red),
            SizedBox(width: 6),
            Expanded(child: Text('Belum Memilih Lokasi'))
        ]),

        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '--°C',
                    style: TextStyle(
                      fontSize: 48, 
                      fontWeight: FontWeight.bold, 
                      color: darkGreen
                    ),
                  ),
                  Text(
                    'Pilih Lokasi Anda', 
                    style: TextStyle(fontSize: 18)
                  ),
                ],
              )
            ),
            Icon(Icons.wb_cloudy, size: 76, color: darkGreen),
          ],
        ),
        TextButton.icon(
          onPressed: null,
          icon: const Icon(Icons.refresh),
          label: const Text('Perbarui Cuaca'),
        ),

        const Divider(),
        const Row(
          children: [
            Expanded(child: WeatherStat(icon: Icons.wb_sunny, label: 'UV Index', value: '-')),
            Expanded(child: WeatherStat(icon: Icons.water_drop, label: 'Curah Hujan', value: '-')),
            Expanded(child: WeatherStat(icon: Icons.umbrella, label: 'Peluang Hujan', value: '-')),
          ],
        ),
      ],
    );
  }

  Widget buildLocation() {
    return WeatherCard(
      color: lightGreen,
      children: [
        const WeatherTitle(title: 'Lokasi Anda'),
        const SizedBox(height: 12),
        TextField(
          controller: locationController,
          onSubmitted: null,
          decoration: InputDecoration(
            hintText: 'Ketik nama Kota/daerah',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => locationController.clear(),
            ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),

        const SizedBox(height: 12),
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 188, 215, 174),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.map_outlined, size: 48, color: darkGreen)
            ],
          ),
        ),

        const SizedBox(height: 12),
        const Text('Gunakan GPS atau cari lokasi di atas.'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(onPressed: null, child: const Text('GPS Perangkat')),
            ElevatedButton(
              onPressed: null,
              style: ElevatedButton.styleFrom(backgroundColor: darkGreen, foregroundColor: Colors.white), 
              child: const Text('Simpan Lokasi'))
          ],
        ),

        const ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text('Lokasi Tersimpan'),
          children: [ListTile(title: Text('Belum ada lokasi tersimpan.'))],
        ),
      ],
    );
  }

  Widget buildRecommendations() {
    final recommendation = recommendations[selectedCategory]!;
    return WeatherCard(
      color: lightGreen,
      children: [
        const WeatherTitle(title: 'Rekomendasi untukmu'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final category in recommendations.keys)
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
                    setState(() {
                      selectedCategory = category;
                    });
                  }
                },
              ),
          ],
        ),

        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: lightGreen, 
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recommendation[0], style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildWeatherDetails() {
    return const WeatherCard(
      color: lightGreen,
      children: [
        WeatherTitle(title: 'Detail Cuaca'),
        WeatherDetail(icon: Icons.thermostat, label: 'Suhu Udara', value: '-'),
        WeatherDetail(icon: Icons.air, label: 'Kualitas Udara', value: '-'),
        WeatherDetail(icon: Icons.air, label: 'Polusi NO₂', value: '-'),
        WeatherDetail(icon: Icons.water_drop, label: 'Kelembapan', value: '-'),
        WeatherDetail(icon: Icons.grain, label: 'Curah Hujan', value: '-'),
        WeatherDetail(icon: Icons.umbrella, label: 'Peluang Hujan', value: '-'),
        WeatherDetail(icon: Icons.wb_sunny, label: 'UV Index', value: '-'),
        WeatherDetail(icon: Icons.air, label: 'Kecepatan Angin', value: '-'),
        WeatherDetail(icon: Icons.cloud, label: 'Awan', value: '-'),
        WeatherDetail(icon: Icons.info_outline, label: 'Weather Code', value: '-'),
        WeatherDetail(icon: Icons.access_time, label: 'Waktu', value: '-'),
        WeatherDetail(icon: Icons.update, label: 'Waktu Data', value: '-'),
      ]
    );
  }
}
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key, required this.children, this.color = const Color(0xFFF9FCF9)});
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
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
        fontWeight: FontWeight.bold
      ),
    );
  }
}

class WeatherStat extends StatelessWidget {
  const WeatherStat({super.key, required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color.fromARGB(255, 19, 60, 43)),
        const SizedBox(height: 6),
        Text(
          label, 
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class WeatherDetail extends StatelessWidget {
  const WeatherDetail({super.key, required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon, 
        color: const Color.fromARGB(255, 19, 60, 43)
      ),
      title: Text(label),
      trailing: Text(
        value, 
        style: const TextStyle(
          fontWeight: FontWeight.bold
      )),
    );
  }
}