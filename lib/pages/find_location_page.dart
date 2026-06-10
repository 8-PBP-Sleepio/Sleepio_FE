import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class FindLocationPage extends StatefulWidget {
  const FindLocationPage({super.key});

  @override
  State<FindLocationPage> createState() => _FindLocationPageState();
}

class _FindLocationPageState extends State<FindLocationPage> {
  final TextEditingController _searchController = TextEditingController();
  
  // Data statis populer (Bisa diganti dari API jika ada)
  final List<Map<String, String>> _allDestinations = [
    {"city": "Jakarta", "province": "Indonesia"},
    {"city": "Bandung", "province": "West Java, Indonesia"},
    {"city": "Yogyakarta", "province": "Special Region of Yogyakarta, Indonesia"},
    {"city": "Bali", "province": "Indonesia"},
    {"city": "Surabaya", "province": "East Java, Indonesia"},
    {"city": "Semarang", "province": "Central Java, Indonesia"},
  ];

  List<Map<String, String>> _filteredDestinations = [];

  @override
  void initState() {
    super.initState();
    // Tampilkan semua saat pertama kali dibuka
    _filteredDestinations = _allDestinations;
  }

  // Fungsi untuk memfilter list berdasarkan ketikan user
  void _filterSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredDestinations = _allDestinations;
      } else {
        _filteredDestinations = _allDestinations.where((destination) {
          return destination["city"]!.toLowerCase().contains(query.toLowerCase()) ||
                 destination["province"]!.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  // Fungsi saat kota diklik
  void _selectLocation(String city, String province) {
    Navigator.pop(context, {
      'city': city,
      'province': province,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Find Your Location",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              
              // SEARCH BAR
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _filterSearch, // Panggil fungsi filter saat mengetik
                  decoration: const InputDecoration(
                    hintText: "Search city...",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              const Text("Popular Destinations", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),

              // LIST DESTINASI BERDASARKAN HASIL FILTER
              if (_filteredDestinations.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text("City not found.", style: TextStyle(color: Colors.grey)),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _filteredDestinations.length,
                  itemBuilder: (context, index) {
                    final item = _filteredDestinations[index];
                    return _buildDestinationItem(item["city"]!, item["province"]!);
                  },
                ),

              const SizedBox(height: 24),
              
              // EXPLORE NEARBY & MAPS (Menghindari Red Screen di Web)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Explore Nearby", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  TextButton(
                    onPressed: () {},
                    child: const Text("Open Maps", style: TextStyle(color: Color(0xFF315DBB), fontSize: 12)),
                  )
                ],
              ),
              const SizedBox(height: 12),
              
              // MAPS CONTAINER
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: kIsWeb 
                      // Jika dijalankan di web tanpa API Key, tampilkan Placeholder
                      ? Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Text(
                              "Google Maps on Web\nrequires API Key in index.html", 
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      // Jika di emulator Android/iOS, tampilkan map
                      : GoogleMap(
                          mapType: MapType.normal,
                          initialCameraPosition: const CameraPosition(
                            target: LatLng(-6.200000, 106.816666), // Jakarta default
                            zoom: 12,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET UNTUK KOTA (BISA DIKLIK)
  Widget _buildDestinationItem(String city, String province) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(city, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: Text(province, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          onTap: () {
            // Ketika diklik, panggil fungsi ini
            _selectLocation(city, province);
          },
        ),
        Divider(height: 1, color: Colors.grey[300]),
      ],
    );
  }
}