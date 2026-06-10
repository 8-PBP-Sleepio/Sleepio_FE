import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../client/api_config.dart';
import '../client/hotel_client.dart';
import '../client/room_client.dart';
import '../models/hotel_model.dart';
import '../models/room_model.dart';
import '../services/auth_service.dart';
import 'review/add_review_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, this.initialTab = 1});

  final int initialTab;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const Color buttonBlue = Color(0xFF315DBB);
  late Future<List<_BookingHistoryItem>> _historyFuture;
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab == 0 ? 0 : 1;
    _historyFuture = _fetchBookings();
  }

  @override
  void didUpdateWidget(covariant HistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _selectedTab = widget.initialTab == 0 ? 0 : 1;
    }
  }

  Future<void> _refreshHistory() async {
    setState(() {
      _historyFuture = _fetchBookings();
    });

    await _historyFuture;
  }

  Future<List<_BookingHistoryItem>> _fetchBookings() async {
    final response = await http
        .get(ApiConfig.uri('bookings'), headers: AuthService.authHeaders)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_messageFromResponse(response));
    }

    final decoded = _decodeBody(response.body);
    final bookings = _readDataList(decoded['data']);
    final items = <_BookingHistoryItem>[];
    final hotelCache = <int, HotelModel?>{};
    final roomCache = <int, RoomModel>{};

    for (final item in bookings) {
      final booking = _asMap(item);
      if (booking == null) continue;

      final embeddedHotel = _extractEmbeddedHotel(booking);
      HotelModel? hotel;
      if (embeddedHotel != null) {
        hotel = HotelModel.fromJson(embeddedHotel);
      } else {
        final hotelId = await _resolveHotelId(booking, roomCache);
        if (hotelId != 0) {
          hotel = hotelCache.containsKey(hotelId)
              ? hotelCache[hotelId]
              : await HotelClient.getHotel(hotelId);
          hotelCache[hotelId] = hotel;
        }
      }

      if (hotel == null) continue;

      items.add(_BookingHistoryItem.fromBooking(booking, hotel));
    }

    items.sort((a, b) {
      final aDate =
          a.createdAt ?? a.checkIn ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          b.createdAt ?? b.checkIn ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return items;
  }

  Future<int> _resolveHotelId(
    Map<String, dynamic> booking,
    Map<int, RoomModel> roomCache,
  ) async {
    final directHotelId = _parseInt(booking['hotel_id']);
    if (directHotelId != 0) return directHotelId;

    final room = _asMap(booking['room']);
    final roomHotelId = _parseInt(room?['hotel_id']);
    if (roomHotelId != 0) return roomHotelId;

    final nestedHotel = _asMap(room?['hotel']);
    final nestedHotelId = _parseInt(nestedHotel?['id']);
    if (nestedHotelId != 0) return nestedHotelId;

    final roomType = _asMap(room?['room_type']);
    final roomTypeHotel = _asMap(roomType?['hotel']);
    final roomTypeHotelId = _parseInt(roomTypeHotel?['id']);
    if (roomTypeHotelId != 0) return roomTypeHotelId;

    final roomId = _parseInt(booking['room_id']);
    if (roomId == 0) return 0;

    try {
      final roomData = roomCache.containsKey(roomId)
          ? roomCache[roomId]!
          : await RoomClient.getRoom(roomId);
      roomCache[roomId] = roomData;
      return roomData.hotelId;
    } catch (_) {
      return 0;
    }
  }

  Map<String, dynamic>? _extractEmbeddedHotel(Map<String, dynamic> booking) {
    final directHotel = _asMap(booking['hotel']);
    if (directHotel != null) return directHotel;

    final room = _asMap(booking['room']);
    final roomHotel = _asMap(room?['hotel']);
    if (roomHotel != null) return roomHotel;

    final roomType = _asMap(room?['room_type']);
    return _asMap(roomType?['hotel']);
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) return <String, dynamic>{};

    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  List<dynamic> _readDataList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>;
    }

    return const [];
  }

  Map<String, dynamic>? _asMap(dynamic value) {
    return value is Map<String, dynamic> ? value : null;
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  String _messageFromResponse(http.Response response) {
    try {
      final payload = _decodeBody(response.body);
      final message = payload['message']?.toString();
      if (message != null && message.isNotEmpty) return message;
    } catch (_) {
      // Fall back to a generic status message below.
    }

    return 'Failed to load booking history (${response.statusCode}).';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        title: const Text(
          'My Booking',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<_BookingHistoryItem>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _HistoryMessage(
              icon: Icons.error_outline,
              message: snapshot.error.toString().replaceFirst(
                'Exception: ',
                '',
              ),
              actionLabel: 'Try Again',
              onAction: _refreshHistory,
            );
          }

          final bookings = snapshot.data ?? const <_BookingHistoryItem>[];
          final visibleBookings = _selectedTab == 0
              ? bookings.where((item) => !item.isCompleted).toList()
              : bookings.where((item) => item.isCompleted).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: _HistorySegmentedControl(
                  selectedIndex: _selectedTab,
                  onChanged: (index) {
                    setState(() {
                      _selectedTab = index;
                    });
                  },
                ),
              ),
              Expanded(
                child: visibleBookings.isEmpty
                    ? _HistoryMessage(
                        icon: _selectedTab == 0
                            ? Icons.event_available_outlined
                            : Icons.history_rounded,
                        message: _selectedTab == 0
                            ? 'No active bookings yet.'
                            : 'No completed booking history yet.',
                        actionLabel: 'Refresh',
                        onAction: _refreshHistory,
                      )
                    : RefreshIndicator(
                        onRefresh: _refreshHistory,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: visibleBookings.length,
                          itemBuilder: (context, index) {
                            return _HistoryCard(
                              item: visibleBookings[index],
                              showReviewButton: _selectedTab == 1,
                              onReviewSubmitted: _refreshHistory,
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BookingHistoryItem {
  const _BookingHistoryItem({
    required this.id,
    required this.hotel,
    required this.roomName,
    required this.statusLabel,
    required this.isCompleted,
    this.checkIn,
    this.checkOut,
    this.createdAt,
    this.review,
  });

  final int id;
  final HotelModel hotel;
  final String roomName;
  final String statusLabel;
  final bool isCompleted;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final DateTime? createdAt;
  final _ReviewSummary? review;

  factory _BookingHistoryItem.fromBooking(
    Map<String, dynamic> booking,
    HotelModel hotel,
  ) {
    final room = _map(booking['room']);
    final roomType = _map(room?['room_type']);
    final payment = _map(booking['payment']);
    final checkIn = _parseDate(booking['check_in']);
    final checkOut = _parseDate(booking['check_out']);
    final status = _firstText([
      booking['status'],
      booking['booking_status'],
      payment?['payment_status'],
      booking['payment_status'],
    ]);

    return _BookingHistoryItem(
      id: _intValue(booking['id']),
      hotel: hotel,
      roomName: _firstText([
        room?['title'],
        roomType?['name'],
        booking['room_name'],
      ], fallback: 'Room'),
      statusLabel: status.isEmpty ? 'Booked' : _titleCase(status),
      isCompleted: _isCompletedBooking(status, checkOut),
      checkIn: checkIn,
      checkOut: checkOut,
      createdAt: _parseDate(booking['created_at']),
      review: _ReviewSummary.fromBooking(booking),
    );
  }

  static bool _isCompletedBooking(String status, DateTime? checkOut) {
    final normalized = status.toLowerCase();
    const doneStatuses = {
      'completed',
      'complete',
      'done',
      'finished',
      'paid',
      'success',
      'successful',
      'confirmed',
    };

    if (doneStatuses.contains(normalized)) return true;

    if (checkOut != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final checkOutDate = DateTime(
        checkOut.year,
        checkOut.month,
        checkOut.day,
      );
      return checkOutDate.isBefore(today);
    }

    return false;
  }
}

class _ReviewSummary {
  const _ReviewSummary({
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.images,
  });

  final String reviewerName;
  final double rating;
  final String comment;
  final List<String> images;

  factory _ReviewSummary.fromBooking(Map<String, dynamic> booking) {
    final review =
        _map(booking['review']) ??
        _map(booking['latest_review']) ??
        _firstMap(_list(booking['reviews']));

    if (review == null) {
      return const _ReviewSummary(
        reviewerName: '',
        rating: 0,
        comment: '',
        images: [],
      );
    }

    final user = _map(review['user']);
    return _ReviewSummary(
      reviewerName: _firstText([
        review['user_name'],
        user?['name'],
        AuthService.currentSession?.user['name'],
      ]),
      rating: _doubleValue(review['rating']),
      comment: _firstText([review['comment'], review['review']]),
      images: _reviewImages(review),
    );
  }

  bool get hasContent => comment.isNotEmpty || images.isNotEmpty || rating > 0;
}

class _HistorySegmentedControl extends StatelessWidget {
  const _HistorySegmentedControl({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE6ECF7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          _SegmentButton(
            label: 'Active Bookings',
            isSelected: selectedIndex == 0,
            onTap: () => onChanged(0),
          ),
          _SegmentButton(
            label: 'Booking History',
            isSelected: selectedIndex == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? _HistoryPageState.buttonBlue
                : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected ? Colors.white : _HistoryPageState.buttonBlue,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: _HistoryPageState.buttonBlue,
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

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.item,
    required this.showReviewButton,
    required this.onReviewSubmitted,
  });

  final _BookingHistoryItem item;
  final bool showReviewButton;
  final Future<void> Function() onReviewSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(blurRadius: 4, color: Colors.black12, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HotelImage(url: item.hotel.thumbnail),
              const SizedBox(width: 10),
              Expanded(child: _HotelBookingInfo(item: item)),
              if (showReviewButton)
                SizedBox(
                  height: 28,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _HistoryPageState.buttonBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      final submitted = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AddReviewPage(hotel: item.hotel),
                        ),
                      );
                      if (submitted == true) await onReviewSubmitted();
                    },
                    child: const Text(
                      'Review',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (item.review != null && item.review!.hasContent) ...[
            const SizedBox(height: 10),
            _ReviewBlock(review: item.review!),
          ],
        ],
      ),
    );
  }
}

class _HotelImage extends StatelessWidget {
  const _HotelImage({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url?.trim() ?? '';
    if (imageUrl.isEmpty) return _fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        imageUrl,
        width: 76,
        height: 76,
        fit: BoxFit.cover,
        errorBuilder: (context, _, _) => _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(Icons.hotel, color: Colors.grey),
    );
  }
}

class _HotelBookingInfo extends StatelessWidget {
  const _HotelBookingInfo({required this.item});

  final _BookingHistoryItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.hotel.name,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          item.roomName,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            const Icon(Icons.location_on, color: Colors.grey, size: 11),
            const SizedBox(width: 2),
            Expanded(
              child: Text(
                _locationText(item.hotel),
                style: const TextStyle(color: Colors.grey, fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            _buildStars(item.hotel.averageRating),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                item.statusLabel,
                style: const TextStyle(
                  color: _HistoryPageState.buttonBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _locationText(HotelModel hotel) {
    final values = [
      hotel.city,
      hotel.address,
    ].where((value) => value.trim().isNotEmpty).toList();
    return values.join(', ');
  }
}

class _ReviewBlock extends StatelessWidget {
  const _ReviewBlock({required this.review});

  final _ReviewSummary review;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (review.reviewerName.isNotEmpty || review.rating > 0)
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFE6ECF7),
                child: Text(
                  review.reviewerName.isEmpty
                      ? 'U'
                      : review.reviewerName[0].toUpperCase(),
                  style: const TextStyle(
                    color: _HistoryPageState.buttonBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  review.reviewerName.isEmpty ? 'You' : review.reviewerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildStars(review.rating),
            ],
          ),
        if (review.comment.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: const TextStyle(fontSize: 11, color: Colors.black87),
          ),
        ],
        if (review.images.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 74,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: review.images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    review.images[index],
                    width: 74,
                    height: 74,
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, _) => Container(
                      width: 74,
                      height: 74,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

Widget _buildStars(double rating) {
  final fullStars = rating.floor();
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (index) {
      return Icon(
        index < fullStars ? Icons.star : Icons.star_border,
        color: const Color(0xFFF4C430),
        size: 12,
      );
    }),
  );
}

Map<String, dynamic>? _map(dynamic value) {
  return value is Map<String, dynamic> ? value : null;
}

List<dynamic> _list(dynamic value) {
  if (value is List<dynamic>) return value;
  return const [];
}

Map<String, dynamic>? _firstMap(List<dynamic> values) {
  for (final value in values) {
    final map = _map(value);
    if (map != null) return map;
  }
  return null;
}

String _firstText(List<dynamic> values, {String fallback = ''}) {
  for (final value in values) {
    final text = value?.toString().trim();
    if (text != null && text.isNotEmpty) return text;
  }
  return fallback;
}

String _titleCase(String value) {
  final words = value
      .replaceAll('_', ' ')
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}');
  return words.join(' ');
}

int _intValue(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

double _doubleValue(dynamic value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

DateTime? _parseDate(dynamic value) {
  final text = value?.toString();
  if (text == null || text.isEmpty) return null;
  return DateTime.tryParse(text);
}

List<String> _reviewImages(Map<String, dynamic> review) {
  final images = <String>[];
  final rawImages = [
    ..._list(review['review_images']),
    ..._list(review['images']),
  ];

  for (final item in rawImages) {
    if (item is String && item.trim().isNotEmpty) {
      images.add(item.trim());
      continue;
    }

    final image = _map(item);
    final url = _firstText([
      image?['image_url'],
      image?['url'],
      image?['path'],
    ]);
    if (url.isNotEmpty) images.add(url);
  }

  return images;
}
