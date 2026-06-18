import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../client/api_config.dart';
import '../utils/error_message_utils.dart';
import '../widgets/sleepio_bottom_navigation_bar.dart';
import 'hotel/find_location_page.dart';
import 'history_page.dart';
import 'hotel/hotel_detail_page.dart';
import 'profile/profile_page.dart';
import 'wishlist_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.showLoginSuccess = false,
    this.loginSuccessMessage = 'Login successful',
    this.initialIndex = 0,
  });

  final bool showLoginSuccess;
  final String loginSuccessMessage;
  final int initialIndex;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color successGreen = Color(0xFF39C777);
  static const Color scaffoldBg = Color(0xFFF3F4F6);

  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex < 0
        ? 0
        : widget.initialIndex > 3
        ? 3
        : widget.initialIndex;
    if (widget.showLoginSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.loginSuccessMessage,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            backgroundColor: successGreen,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(18),
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      body: IndexedStack(
        index: selectedIndex,
        children: [
          const _HomeTabContent(),
          const HistoryPage(initialTab: 0),
          const WishlistPage(),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: SleepioBottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}

// --- TAB KONTEN HOME ---
class _HomeTabContent extends StatefulWidget {
  const _HomeTabContent();

  @override
  State<_HomeTabContent> createState() => _HomeTabContentState();
}

class _HomeTabContentState extends State<_HomeTabContent> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  late Future<List<HotelModel>> _hotelsFuture;

  String _displayCity = "Jakarta";
  String _displayCountry = "Indonesia";
  double? _currentLat;
  double? _currentLng;
  String _sortMode = 'most_popular';

  @override
  void initState() {
    super.initState();
    _hotelsFuture = _fetchHotels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<List<HotelModel>> _fetchHotels({
    String query = '',
    String city = '',
  }) async {
    try {
      final response = await http.get(
        ApiConfig.uri(
          'hotels',
          queryParameters: {
            if (query.isNotEmpty) 'search': query,
            if (city.isNotEmpty) 'city': city,
            if (_currentLat != null) 'lat': _currentLat.toString(),
            if (_currentLng != null) 'lng': _currentLng.toString(),
          },
        ),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == true && jsonResponse['data'] != null) {
          final List<dynamic> data = jsonResponse['data']['data'];
          final hotels = data
              .map((hotel) => HotelModel.fromJson(hotel))
              .toList();
          final lowestRoomPrices = await _fetchLowestRoomPricesByHotel();

          final pricedHotels = hotels
              .map(
                (hotel) => hotel.copyWith(
                  price: lowestRoomPrices[hotel.id] ?? hotel.price,
                ),
              )
              .toList();

          return _applyHotelFilters(pricedHotels);
        } else {
          throw Exception(jsonResponse['message'] ?? 'Invalid data format');
        }
      } else {
        throw Exception('Failed to load data. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Connection or server error: $e');
    }
  }

  Future<Map<int, double>> _fetchLowestRoomPricesByHotel() async {
    try {
      final response = await http.get(
        ApiConfig.uri('rooms', queryParameters: {'per_page': '1000'}),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) return {};

      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      final roomsData = _readDataList(jsonResponse['data']);
      final lowestPrices = <int, double>{};

      for (final room in roomsData) {
        if (room is! Map<String, dynamic>) continue;

        final hotelId = _parseInt(room['hotel_id']);
        final price = _parseDouble(room['price_per_night']);
        if (hotelId == 0 || price <= 0) continue;

        final currentPrice = lowestPrices[hotelId];
        if (currentPrice == null || price < currentPrice) {
          lowestPrices[hotelId] = price;
        }
      }

      return lowestPrices;
    } catch (_) {
      return {};
    }
  }

  List<dynamic> _readDataList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>;
    }
    return const [];
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  List<HotelModel> _applyHotelFilters(Iterable<HotelModel> hotels) {
    final filtered = hotels.toList();

    switch (_sortMode) {
      case 'lowest':
        filtered.sort((a, b) {
          final aPrice = a.price <= 0 ? double.infinity : a.price;
          final bPrice = b.price <= 0 ? double.infinity : b.price;
          return aPrice.compareTo(bPrice);
        });
        break;
      case 'highest':
        filtered.sort((a, b) {
          final aPrice = a.price <= 0 ? -1.0 : a.price;
          final bPrice = b.price <= 0 ? -1.0 : b.price;
          return bPrice.compareTo(aPrice);
        });
        break;
      case 'near_me':
        // Sorting by distance requires per-hotel coordinates from the API.
        // Falls back to the default ordering for now.
        break;
      default: // most_popular
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    return filtered;
  }

  bool get _hasHotelFilters => _sortMode != 'most_popular';

  void _refreshHotels() {
    setState(() {
      _hotelsFuture = _fetchHotels(
        query: _searchController.text,
        city: _displayCity == "Jakarta" && _currentLat == null
            ? ''
            : _displayCity,
      );
    });
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _hotelsFuture = _fetchHotels(
          query: query,
          city: _displayCity == "Jakarta" && _currentLat == null
              ? ''
              : _displayCity,
        );
      });
    });
  }

  Future<void> _openFilterSheet() async {
    var tempSortMode = _sortMode;

    final applied = await showGeneralDialog<bool>(
      context: context,
      barrierLabel: 'Filter',
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, _, _) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Align(
              alignment: Alignment.centerRight,
              child: Material(
                color: Colors.white,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.72,
                  height: double.infinity,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => Navigator.pop(context, false),
                                icon: const Icon(
                                  Icons.arrow_back,
                                  color: Colors.black,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              const Expanded(
                                child: Text(
                                  'Filter',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: _SortOptionButton(
                                  label: 'Lowest',
                                  selected: tempSortMode == 'lowest',
                                  onTap: () => setSheetState(
                                    () => tempSortMode = 'lowest',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SortOptionButton(
                                  label: 'Highest',
                                  selected: tempSortMode == 'highest',
                                  onTap: () => setSheetState(
                                    () => tempSortMode = 'highest',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _SortOptionButton(
                                  label: 'Near Me',
                                  selected: tempSortMode == 'near_me',
                                  onTap: () => setSheetState(
                                    () => tempSortMode = 'near_me',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SortOptionButton(
                                  label: 'Most Popular',
                                  selected: tempSortMode == 'most_popular',
                                  onTap: () => setSheetState(
                                    () => tempSortMode = 'most_popular',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => setSheetState(
                                    () => tempSortMode = 'most_popular',
                                  ),
                                  child: const Text('Clear'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF315DBB),
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () {
                                    _sortMode = tempSortMode;
                                    Navigator.pop(context, true);
                                  },
                                  child: const Text('Apply'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );

    if (applied == true) _refreshHotels();
  }

  void _openAllHotels(List<HotelModel> hotels) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _AllHotelsPage(hotels: hotels)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          _refreshHotels();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FindLocationPage(),
                        ),
                      );

                      if (result != null && result is Map<String, dynamic>) {
                        setState(() {
                          _displayCity = result['city'] ?? "Unknown City";
                          _displayCountry = result['province'] ?? "Indonesia";
                          _currentLat = result['latitude'];
                          _currentLng = result['longitude'];

                          _hotelsFuture = _fetchHotels(
                            query: _searchController.text,
                            city: _displayCity,
                          );
                        });
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Color(0xFF315DBB),
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Current Location",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                "$_displayCity, $_displayCountry",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            decoration: const InputDecoration(
                              hintText: "Search...",
                              hintStyle: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Material(
                        color: _hasHotelFilters
                            ? const Color(0xFF315DBB)
                            : const Color(0xFFE9EEFA),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _openFilterSheet,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Icon(
                              Icons.tune,
                              color: _hasHotelFilters
                                  ? Colors.white
                                  : const Color(0xFF315DBB),
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                FutureBuilder<List<HotelModel>>(
                  future: _hotelsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox(
                        height: 300,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(
                            'Failed to load hotels:\n${toEnglishMessage(snapshot.error)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      );
                    }

                    final hotels = snapshot.data ?? [];
                    if (hotels.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text("No hotels found."),
                        ),
                      );
                    }

                    final popularHotels = hotels.take(2).toList();
                    final nearbyHotels = hotels.skip(2).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (popularHotels.isNotEmpty) ...[
                          _SectionHeader(
                            title: "Most Popular",
                            onSeeAll: () => _openAllHotels(hotels),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 240,
                            child: ListView.builder(
                              padding: const EdgeInsets.only(
                                left: 16,
                                right: 8,
                              ),
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              itemCount: popularHotels.length,
                              itemBuilder: (context, index) =>
                                  _PopularHotelCard(
                                    hotel: popularHotels[index],
                                  ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        if (nearbyHotels.isNotEmpty) ...[
                          _SectionHeader(
                            title: "Nearby Hotel",
                            onSeeAll: () => _openAllHotels(hotels),
                          ),
                          const SizedBox(height: 12),
                          ListView.builder(
                            itemCount: nearbyHotels.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) =>
                                _NearbyHotelCard(hotel: nearbyHotels[index]),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SortOptionButton extends StatelessWidget {
  const _SortOptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF315DBB) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFF315DBB) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _AllHotelsPage extends StatelessWidget {
  const _AllHotelsPage({required this.hotels});

  final List<HotelModel> hotels;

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
          'All Hotels',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: hotels.length,
        itemBuilder: (context, index) => _NearbyHotelCard(hotel: hotels[index]),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;

  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: Color(0xFF1E1E1E),
            ),
          ),
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF315DBB),
              padding: EdgeInsets.zero,
              minimumSize: const Size(58, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              "See All",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularHotelCard extends StatelessWidget {
  const _PopularHotelCard({required this.hotel});
  final HotelModel hotel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 12, bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(blurRadius: 8, color: Colors.black12, offset: Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _openHotelDetail(context, hotel);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: _HotelThumbnail(
                  imageUrl: hotel.imageUrl,
                  height: 130,
                  width: double.infinity,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            hotel.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildStars(hotel.rating),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${hotel.rating.toStringAsFixed(1)}/5.0  (${hotel.reviewCount} Reviews)',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.grey,
                          size: 12,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            "${hotel.city}, ${hotel.address}",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStars(double rating) {
    int fullStars = rating.floor();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (index) => Icon(
          index < fullStars ? Icons.star : Icons.star_border,
          color: const Color(0xFFF4C430),
          size: 12,
        ),
      ),
    );
  }
}

class _NearbyHotelCard extends StatelessWidget {
  const _NearbyHotelCard({required this.hotel});
  final HotelModel hotel;

  @override
  Widget build(BuildContext context) {
    final priceFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(blurRadius: 6, color: Colors.black12, offset: Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            _openHotelDetail(context, hotel);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _HotelThumbnail(
                    imageUrl: hotel.imageUrl,
                    width: 80,
                    height: 80,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hotel.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${hotel.rating.toStringAsFixed(1)}/5.0  (${hotel.reviewCount} Reviews)',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.grey,
                            size: 12,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              hotel.city,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStars(hotel.rating),
                          Text(
                            priceFormat.format(hotel.price),
                            style: const TextStyle(
                              color: Color(0xFF315DBB),
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildStars(double rating) {
    int fullStars = rating.floor();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (index) => Icon(
          index < fullStars ? Icons.star : Icons.star_border,
          color: const Color(0xFFF4C430),
          size: 12,
        ),
      ),
    );
  }
}

class HotelModel {
  final int id;
  final String name;
  final String address;
  final String city;
  final double rating;
  final String imageUrl;
  final int reviewCount;
  final double price;

  HotelModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.rating,
    required this.imageUrl,
    required this.reviewCount,
    required this.price,
  });

  HotelModel copyWith({double? price}) {
    return HotelModel(
      id: id,
      name: name,
      address: address,
      city: city,
      rating: rating,
      imageUrl: imageUrl,
      reviewCount: reviewCount,
      price: price ?? this.price,
    );
  }

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    String image = "";
    if (json['hotel_images'] != null &&
        (json['hotel_images'] as List).isNotEmpty) {
      image = json['hotel_images'][0]['image_url']?.toString() ?? '';
    } else if (json['thumbnail'] != null) {
      image = json['thumbnail'].toString();
    }

    return HotelModel(
      id: _parseInt(json['id']),
      name: json['name']?.toString() ?? 'No Name',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      rating: double.tryParse(json['average_rating']?.toString() ?? '0') ?? 0.0,
      reviewCount: _parseInt(json['review_count']),
      price: json['starting_price'] != null
          ? double.tryParse(json['starting_price'].toString()) ?? 0.0
          : 0.0,
      imageUrl: image,
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

void _openHotelDetail(BuildContext context, HotelModel hotel) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => HotelDetailPage(hotelId: hotel.id)),
  );
}

class _HotelThumbnail extends StatelessWidget {
  const _HotelThumbnail({
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  final String imageUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _fallback();
    }

    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }
}
