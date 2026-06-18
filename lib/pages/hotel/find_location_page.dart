import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../client/api_config.dart';
import '../../utils/error_message_utils.dart';
import '../../utils/location_utils.dart';

class FindLocationPage extends StatefulWidget {
  const FindLocationPage({super.key});

  @override
  State<FindLocationPage> createState() => _FindLocationPageState();
}

class _FindLocationPageState extends State<FindLocationPage> {
  final TextEditingController _searchController = TextEditingController();

  List<_Destination> _allDestinations = [];
  List<_Destination> _filteredDestinations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDestinations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDestinations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.get(
        ApiConfig.uri('hotels', queryParameters: {'per_page': '1000'}),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Failed to load locations (${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
      final hotels = _readDataList(data);
      final destinationByCity = <String, _Destination>{};

      for (final hotel in hotels) {
        final item = hotel is Map<String, dynamic> ? hotel : null;
        if (item == null) continue;

        final city = _readString(item['city']);
        if (city.isEmpty) continue;

        final coordinates =
            LocationUtils.coordinateFromJson(item) ??
            LocationUtils.cityCenter(city);
        final key = city.toLowerCase();
        destinationByCity.putIfAbsent(
          key,
          () => _Destination(
            city: city,
            province: _readString(item['province']).ifEmpty(
              _readString(
                item['country'],
              ).ifEmpty(_readString(item['address'])),
            ),
            latitude: coordinates?.latitude,
            longitude: coordinates?.longitude,
          ),
        );
      }

      final destinations = destinationByCity.values.toList()
        ..sort((a, b) => a.city.compareTo(b.city));

      if (!mounted) return;
      setState(() {
        _allDestinations = destinations;
        _filteredDestinations = _filterDestinations(_searchController.text);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = toEnglishMessage(error);
        _isLoading = false;
      });
    }
  }

  List<dynamic> _readDataList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>;
    }

    return const [];
  }

  String _readString(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  void _filterSearch(String query) {
    setState(() {
      _filteredDestinations = _filterDestinations(query);
    });
  }

  List<_Destination> _filterDestinations(String query) {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return List<_Destination>.from(_allDestinations);

    return _allDestinations.where((destination) {
      return destination.city.toLowerCase().contains(keyword) ||
          destination.province.toLowerCase().contains(keyword);
    }).toList();
  }

  void _selectLocation(_Destination destination) {
    Navigator.pop(context, {
      'city': destination.city,
      'province': destination.province,
      if (destination.latitude != null) 'latitude': destination.latitude,
      if (destination.longitude != null) 'longitude': destination.longitude,
    });
  }

  LatLng get _mapCenter {
    _Destination? destinationWithCoordinate;
    for (final destination in _allDestinations) {
      if (destination.latitude != null && destination.longitude != null) {
        destinationWithCoordinate = destination;
        break;
      }
    }

    if (destinationWithCoordinate != null) {
      return LatLng(
        destinationWithCoordinate.latitude!,
        destinationWithCoordinate.longitude!,
      );
    }

    return const LatLng(-6.200000, 106.816666);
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
          'Find Your Location',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadDestinations,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                _buildSearchBar(),
                const SizedBox(height: 24),
                const Text(
                  'Available Destinations',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                _buildDestinationList(),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Explore Nearby',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    TextButton(
                      onPressed: _loadDestinations,
                      child: const Text(
                        'Refresh',
                        style: TextStyle(
                          color: Color(0xFF315DBB),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildMap(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterSearch,
        decoration: const InputDecoration(
          hintText: 'Search city...',
          hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildDestinationList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return _LocationMessage(
        message: _error!,
        actionLabel: 'Try Again',
        onAction: _loadDestinations,
      );
    }

    if (_filteredDestinations.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('City not found.', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredDestinations.length,
      itemBuilder: (context, index) {
        final item = _filteredDestinations[index];
        return _buildDestinationItem(item);
      },
    );
  }

  Widget _buildMap() {
    final markers = _allDestinations
        .where(
          (destination) =>
              destination.latitude != null && destination.longitude != null,
        )
        .map(
          (destination) => Marker(
            point: LatLng(destination.latitude!, destination.longitude!),
            width: 36,
            height: 36,
            child: const Icon(
              Icons.location_pin,
              color: Color(0xFFE53935),
              size: 36,
            ),
          ),
        )
        .toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: _mapCenter,
            initialZoom: 12,
            minZoom: 4,
            maxZoom: 18,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
              subdomains: const ['a', 'b', 'c'],
              userAgentPackageName: 'com.sleepio.fe',
            ),
            if (markers.isNotEmpty) MarkerLayer(markers: markers),
          ],
        ),
      ),
    );
  }

  Widget _buildDestinationItem(_Destination destination) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            destination.city,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          subtitle: Text(
            destination.province,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          onTap: () => _selectLocation(destination),
        ),
        Divider(height: 1, color: Colors.grey[300]),
      ],
    );
  }
}

class _LocationMessage extends StatelessWidget {
  const _LocationMessage({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF315DBB),
                foregroundColor: Colors.white,
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _Destination {
  const _Destination({
    required this.city,
    required this.province,
    this.latitude,
    this.longitude,
  });

  final String city;
  final String province;
  final double? latitude;
  final double? longitude;
}

extension _BlankStringFallback on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
