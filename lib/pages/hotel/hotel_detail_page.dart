import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import '../../client/api_config.dart';
import '../../models/hotel_model.dart';
import '../../models/facility_model.dart';
import '../../navigation/sleepio_navigation.dart';
import '../../services/auth_service.dart';
import '../../services/wishlist_service.dart';
import '../../utils/location_utils.dart';
import '../../widgets/sleepio_bottom_navigation_bar.dart';
import 'all_facilities_page.dart';
import 'full_screen_map_page.dart';
import '../review/reviews_page.dart';
import '../booking/room_detail_page.dart';

class HotelDetailPage extends StatefulWidget {
  const HotelDetailPage({super.key, required this.hotelId});
  final int hotelId;

  @override
  State<HotelDetailPage> createState() => _HotelDetailPageState();
}

class _HotelDetailPageState extends State<HotelDetailPage> {
  static const Color primaryBlue = Color(0xFF1B4FBE);
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textGrey = Color(0xFF8A8A8A);
  static const Color starColor = Color(0xFFFFC107);

  HotelModel? _hotel;
  List<FacilityModel> _facilities = [];
  List<Map<String, dynamic>> _reviews = [];
  List<HotelModel> _recommendedHotels = [];
  List<Map<String, dynamic>> _rawRooms = [];
  bool _isLoading = true;
  String? _error;
  bool _isDescriptionExpanded = false;
  int _currentImageIndex = 0;
  List<String> _hotelImages = [];
  bool _isWishlisted = false;
  bool _isWishlistBusy = false;

  LatLng? get _hotelCoordinates {
    final hotel = _hotel;
    if (hotel == null) return null;

    if (LocationUtils.hasValidCoordinate(hotel.latitude, hotel.longitude)) {
      return LatLng(hotel.latitude!, hotel.longitude!);
    }

    final cityCenter = LocationUtils.cityCenter(hotel.city);
    if (cityCenter == null) return null;

    return LatLng(cityCenter.latitude, cityCenter.longitude);
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _openFullScreenMap() {
    final coordinates = _hotelCoordinates;
    if (coordinates == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hotel coordinates are temporarily unavailable.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenMapPage(
          hotelName: _hotel?.name ?? 'Hotel',
          hotelAddress: '${_hotel?.address ?? ''}, ${_hotel?.city ?? ''}',
          latitude: coordinates.latitude,
          longitude: coordinates.longitude,
          hotelThumbnail: _hotel?.thumbnail,
        ),
      ),
    );
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await Future.wait([
        _loadHotel(),
        _loadFacilities(),
        _loadRecommendations(),
      ]);
    } catch (e) {
      if (mounted) setState(() => _error = 'Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleWishlist() async {
    final hotel = _hotel;
    if (hotel == null || _isWishlistBusy) return;

    setState(() => _isWishlistBusy = true);
    try {
      final isWishlisted = await WishlistService.toggleByHotelId(hotel.id);
      if (!mounted) return;

      setState(() => _isWishlisted = isWishlisted);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isWishlisted
                ? '${hotel.name} added to wishlist.'
                : '${hotel.name} removed from wishlist.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update wishlist.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isWishlistBusy = false);
    }
  }

  Future<void> _loadHotel() async {
    final response = await http.get(
      ApiConfig.uri('hotels/${widget.hotelId}'),
      headers: AuthService.authHeaders,
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final hotelData = data['data'];
      final hotel = HotelModel.fromJson(hotelData);
      setState(() {
        _hotel = hotel;
        _isWishlisted = hotel.isWishlisted;
        _hotelImages = [
          if (hotelData['thumbnail'] != null) hotelData['thumbnail'] as String,
          ...((hotelData['hotel_images'] as List<dynamic>? ?? []).map(
            (e) => e['image_url'] as String,
          )),
        ];
        _rawRooms = ((hotelData['rooms'] as List<dynamic>? ?? []))
            .map((e) => e as Map<String, dynamic>)
            .toList();
        _reviews = ((data['recent_reviews'] as List<dynamic>? ?? []))
            .map((e) => e as Map<String, dynamic>)
            .toList();
      });
    }
  }

  Future<void> _loadFacilities() async {
    final response = await http.get(
      ApiConfig.uri('facilities', queryParameters: {'per_page': '50'}),
      headers: {"Accept": "application/json"},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        _facilities = ((data['data']['data'] as List<dynamic>? ?? []))
            .map((e) => FacilityModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    }
  }

  Future<void> _loadRecommendations() async {
    final response = await http.get(
      ApiConfig.uri('hotels', queryParameters: {'per_page': '6'}),
      headers: {"Accept": "application/json"},
    );
    if (response.statusCode != 200) return;

    final data = json.decode(response.body);
    final hotelsData = _readDataList(data['data']);
    final hotels = hotelsData
        .whereType<Map<String, dynamic>>()
        .map(HotelModel.fromJson)
        .where((hotel) => hotel.id != widget.hotelId)
        .take(4)
        .toList();

    if (mounted) setState(() => _recommendedHotels = hotels);
  }

  List<dynamic> _readDataList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>;
    }
    return const [];
  }

  String _getDisplayRating(dynamic rating) {
    return '$rating';
  }

  String _formatPrice(dynamic price) {
    final amount = double.tryParse(price.toString()) ?? 0;
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryBlue))
          : _error != null
          ? _buildError()
          : _buildContent(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(_error!),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loadData, child: const Text('Try Again')),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHotelInfo(),
              const SizedBox(height: 8),
              _buildCommonFacilities(),
              const SizedBox(height: 8),
              _buildDescription(),
              const SizedBox(height: 8),
              _buildAvailableRooms(),
              const SizedBox(height: 8),
              _buildLocation(),
              const SizedBox(height: 8),
              _buildReviews(),
              const SizedBox(height: 8),
              _buildRecommendation(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: primaryBlue,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: textDark, size: 20),
        ),
      ),
      title: const Text(
        'Detail',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
      centerTitle: true,
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            tooltip: _isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
            onPressed: _hotel == null || _isWishlistBusy
                ? null
                : _toggleWishlist,
            icon: _isWishlistBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    _isWishlisted ? Icons.favorite : Icons.favorite_border,
                    color: _isWishlisted ? Colors.redAccent : textDark,
                    size: 20,
                  ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            PageView.builder(
              itemCount: _hotelImages.isEmpty ? 1 : _hotelImages.length,
              onPageChanged: (i) => setState(() => _currentImageIndex = i),
              itemBuilder: (_, i) {
                final url = _hotelImages.isEmpty ? '' : _hotelImages[i];
                return Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.hotel,
                      size: 80,
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
            if (_hotelImages.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _hotelImages.length,
                    (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _currentImageIndex == i ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentImageIndex == i
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotelInfo() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star, color: starColor, size: 14),
              const SizedBox(width: 4),
              Text(
                '${_hotel?.averageRating.toStringAsFixed(1)}/5.0 Rating',
                style: const TextStyle(fontSize: 12, color: textGrey),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _hotel?.name ?? '',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: textGrey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${_hotel?.address}, ${_hotel?.city}',
                  style: const TextStyle(fontSize: 12, color: textGrey),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommonFacilities() {
    const displayFacilities = [
      _CommonFacility(name: 'AC', icon: Icons.ac_unit),
      _CommonFacility(name: 'Restaurant', icon: Icons.restaurant),
      _CommonFacility(name: 'Pool', icon: Icons.pool),
      _CommonFacility(name: '24-Hour', icon: Icons.support_agent),
      _CommonFacility(name: 'Free WiFi', icon: Icons.wifi),
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Common Facilities',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AllFacilitiesPage(facilities: _facilities),
                  ),
                ),
                child: const Text(
                  'See All',
                  style: TextStyle(
                    fontSize: 12,
                    color: primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: displayFacilities
                  .map(
                    (f) => Container(
                      margin: const EdgeInsets.only(right: 16),
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              f.icon,
                              color: textDark,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            f.name,
                            style: const TextStyle(
                              fontSize: 11,
                              color: textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _hotel?.description ?? '',
            maxLines: _isDescriptionExpanded ? null : 4,
            overflow: _isDescriptionExpanded ? null : TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF555555),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => setState(
              () => _isDescriptionExpanded = !_isDescriptionExpanded,
            ),
            child: Text(
              _isDescriptionExpanded ? 'Show Less' : 'Read More',
              style: const TextStyle(
                fontSize: 13,
                color: primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableRooms() {
    if (_rawRooms.isEmpty) return const SizedBox.shrink();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Available Rooms',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
          ),
          const SizedBox(height: 12),
          ..._rawRooms.map((room) {
            final images = room['room_images'] as List<dynamic>? ?? [];
            final thumbnail = images.isNotEmpty
                ? images.first['image_url'] as String
                : '';
            final roomType = room['room_type'] as Map<String, dynamic>?;
            final title =
                roomType?['name']?.toString() ??
                room['room_type_name']?.toString() ??
                room['title']?.toString() ??
                room['room_number']?.toString() ??
                'Room';
            final price = room['price_per_night'] ?? 0;
            final capacity = room['capacity'] ?? 0;
            final avgRating =
                double.tryParse(room['average_rating']?.toString() ?? '0') ??
                0.0;
            final facilities = room['facilities'] as List<dynamic>? ?? [];

            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RoomDetailPage(
                    roomData: {...room, 'hotel_id': widget.hotelId},
                  ),
                ),
              ),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      child: thumbnail.isNotEmpty
                          ? Image.network(
                              thumbnail,
                              width: double.infinity,
                              height: 160,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                height: 160,
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.hotel,
                                  color: Colors.grey,
                                  size: 48,
                                ),
                              ),
                            )
                          : Container(
                              height: 160,
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.hotel,
                                color: Colors.grey,
                                size: 48,
                              ),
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
                                  title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: textDark,
                                  ),
                                ),
                              ),
                              if (avgRating > 0)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: starColor,
                                      size: 13,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      avgRating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: textGrey,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (facilities.isNotEmpty)
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: facilities.take(4).map((f) {
                                final fMap = f as Map<String, dynamic>;
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _facilityIcon(fMap['icon'] ?? ''),
                                        size: 11,
                                        color: textDark,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        fMap['name'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: textDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.people_outline,
                                    size: 13,
                                    color: textGrey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Max. $capacity guests',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: textGrey,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${_formatPrice(price)} /night',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: primaryBlue,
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
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLocation() {
    final coordinates = _hotelCoordinates;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Location',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
              GestureDetector(
                onTap: _openFullScreenMap,
                child: const Text(
                  'Open Map',
                  style: TextStyle(
                    fontSize: 12,
                    color: primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _openFullScreenMap,
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFE8EEF7),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: coordinates == null
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(color: const Color(0xFFD4E2F4)),
                          Icon(
                            Icons.map_outlined,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: _LocationCaption(
                              text:
                                  '${_hotel?.address ?? ''}, ${_hotel?.city ?? ''}',
                            ),
                          ),
                        ],
                      )
                    : Stack(
                        children: [
                          FlutterMap(
                            options: MapOptions(
                              initialCenter: coordinates,
                              initialZoom: 15,
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.none,
                              ),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                                subdomains: const ['a', 'b', 'c'],
                                userAgentPackageName: 'com.sleepio.fe',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: coordinates,
                                    width: 40,
                                    height: 40,
                                    child: const Icon(
                                      Icons.location_pin,
                                      color: Colors.red,
                                      size: 40,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: _LocationCaption(
                              text:
                                  '${_hotel?.address ?? ''}, ${_hotel?.city ?? ''}',
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviews() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Reviews',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReviewsPage(
                      hotelId: widget.hotelId,
                      hotelName: _hotel?.name ?? '',
                    ),
                  ),
                ),
                child: const Text(
                  'See All',
                  style: TextStyle(
                    fontSize: 12,
                    color: primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_reviews.isEmpty)
            const Text(
              'No reviews yet.',
              style: TextStyle(fontSize: 13, color: textGrey),
            )
          else
            ..._reviews.take(3).map((r) => _buildReviewItem(r)),
        ],
      ),
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    final user = review['user'] as Map<String, dynamic>?;
    final name = user?['name'] ?? 'User';
    final rating = review['rating'] ?? 0;
    final comment = review['comment'] ?? '';
    final profilePhoto = user?['profile_photo'] as String?;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey[200],
            backgroundImage: profilePhoto != null && profilePhoto.isNotEmpty
                ? NetworkImage(profilePhoto)
                : null,
            child: profilePhoto == null || profilePhoto.isEmpty
                ? Text(
                    name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: textDark,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, color: starColor, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          _getDisplayRating(rating),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: starColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: textGrey,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendation() {
    if (_recommendedHotels.isEmpty) return const SizedBox.shrink();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recommendation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _recommendedHotels.length,
              itemBuilder: (_, i) {
                final hotel = _recommendedHotels[i];
                final thumbnail = hotel.thumbnail ?? '';
                return Container(
                  width: 260,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                    color: Colors.white,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HotelDetailPage(hotelId: hotel.id),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              bottomLeft: Radius.circular(12),
                            ),
                            child: thumbnail.isNotEmpty
                                ? Image.network(
                                    thumbnail,
                                    width: 90,
                                    height: 110,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 90,
                                      height: 110,
                                      color: Colors.grey[200],
                                      child: const Icon(
                                        Icons.hotel,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  )
                                : Container(
                                    width: 90,
                                    height: 110,
                                    color: Colors.grey[200],
                                    child: const Icon(
                                      Icons.hotel,
                                      color: Colors.grey,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    hotel.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: textDark,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 11,
                                        color: textGrey,
                                      ),
                                      const SizedBox(width: 2),
                                      Expanded(
                                        child: Text(
                                          hotel.address,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: textGrey,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: starColor,
                                        size: 11,
                                      ),
                                      Text(
                                        ' ${hotel.averageRating.toStringAsFixed(1)}/5.0 (532)',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return SleepioBottomNavigationBar(
      currentIndex: 0,
      onTap: (index) => openSleepioTab(context, index),
    );
  }

  IconData _facilityIcon(String icon) {
    switch (icon) {
      case 'wifi':
        return Icons.wifi;
      case 'waves':
        return Icons.pool;
      case 'parking-circle':
        return Icons.local_parking;
      case 'utensils':
        return Icons.restaurant;
      case 'dumbbell':
        return Icons.fitness_center;
      case 'wind':
        return Icons.ac_unit;
      case 'tv':
        return Icons.tv;
      case 'bath':
        return Icons.bathtub;
      case 'briefcase':
        return Icons.work_outline;
      case 'glass-water':
        return Icons.local_bar;
      case 'clock':
        return Icons.access_time;
      default:
        return Icons.star;
    }
  }
}

class _LocationCaption extends StatelessWidget {
  const _LocationCaption({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(blurRadius: 8, color: Colors.black.withValues(alpha: 0.08)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, size: 14, color: Color(0xFF1B4FBE)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11, color: Color(0xFF1A1A2E)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommonFacility {
  const _CommonFacility({required this.name, required this.icon});

  final String name;
  final IconData icon;
}