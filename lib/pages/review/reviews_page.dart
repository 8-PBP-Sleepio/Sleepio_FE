import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../client/api_config.dart';
import '../../models/hotel_model.dart';
import '../../navigation/sleepio_navigation.dart';
import '../../services/auth_service.dart';
import '../../utils/booking_status_utils.dart';
import '../../widgets/inline_error_box.dart';
import '../../widgets/sleepio_bottom_navigation_bar.dart';
import 'add_review_page.dart';
import 'review_detail_page.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({
    super.key,
    required this.hotelId,
    required this.hotelName,
  });
  final int hotelId;
  final String hotelName;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  static const Color primaryBlue = Color(0xFF1B4FBE);
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textGrey = Color(0xFF8A8A8A);
  static const Color starColor = Color(0xFFFFC107);

  List<Map<String, dynamic>> _reviews = [];
  Map<int, int> _ratingDistribution = {};
  HotelModel? _hotel;
  int _totalReviews = 0;
  double _averageRating = 0.0;
  bool _isLoading = true;
  bool _isOpeningReview = false;
  String? _error;
  String? _writeReviewError;
  String _selectedFilter = 'Latest';
  final List<String> _filters = ['Latest', 'Most popular', 'Picture'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await Future.wait([_loadReviews(), _loadHotelStats()]);
    } catch (e) {
      if (mounted) setState(() => _error = 'Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadHotelStats() async {
    final response = await http.get(
      ApiConfig.uri('hotels/${widget.hotelId}'),
      headers: AuthService.authHeaders,
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final hotelData = data['data'] as Map<String, dynamic>;
      final dist = data['rating_distribution'] as Map<String, dynamic>? ?? {};
      final total = data['total_reviews'] as int? ?? 0;

      double avg = 0.0;
      final rawAvg = hotelData['average_rating'];
      if (rawAvg is double) {
        avg = rawAvg;
      } else if (rawAvg is int) {
        avg = rawAvg.toDouble();
      } else if (rawAvg is String) {
        avg = double.tryParse(rawAvg) ?? 0.0;
      }

      if (mounted) {
        setState(() {
          _averageRating = avg;
          _totalReviews = total;
          _hotel = HotelModel.fromJson(hotelData);
          _ratingDistribution = {
            5: dist['5'] as int? ?? 0,
            4: dist['4'] as int? ?? 0,
            3: dist['3'] as int? ?? 0,
            2: dist['2'] as int? ?? 0,
            1: dist['1'] as int? ?? 0,
          };
        });
      }
    }
  }

  Future<void> _openWriteReview() async {
    if (_isOpeningReview) return;

    if (AuthService.currentSession == null) {
      _setWriteReviewError('Please login first to write a review.');
      return;
    }

    final hotel = _hotel;
    if (hotel == null) {
      _setWriteReviewError('Please wait a moment, then try again.');
      return;
    }

    setState(() {
      _isOpeningReview = true;
      _writeReviewError = null;
    });
    try {
      final response = await http
          .get(ApiConfig.uri('my-bookings'), headers: AuthService.authHeaders)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        _setWriteReviewError(
          'We could not verify your bookings right now. Try again.',
        );
        return;
      }

      final decoded = json.decode(response.body);
      final bookings = _readDataList(
        decoded is Map<String, dynamic> ? decoded['data'] : null,
      );
      final hotelBookings = bookings
          .whereType<Map<String, dynamic>>()
          .where((booking) => _bookingHotelId(booking) == widget.hotelId)
          .toList();
      final reviewedBookingIds = _reviewedBookingIds();
      final booking = hotelBookings
          .where(_isReviewableBookingForHotel)
          .where((booking) => !_isReviewedBooking(booking, reviewedBookingIds))
          .cast<Map<String, dynamic>?>()
          .firstWhere((booking) => booking != null, orElse: () => null);

      if (!mounted) return;

      if (booking == null) {
        _setWriteReviewError(
          _reviewUnavailableMessage(hotelBookings, reviewedBookingIds),
        );
        return;
      }

      final submitted = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              AddReviewPage(hotel: hotel, bookingId: _parseInt(booking['id'])),
        ),
      );

      if (submitted == true) {
        setState(() => _writeReviewError = null);
        await _loadData();
      }
    } catch (_) {
      if (mounted) {
        _setWriteReviewError(
          'Something went wrong while opening the review form.',
        );
      }
    } finally {
      if (mounted) setState(() => _isOpeningReview = false);
    }
  }

  String _reviewUnavailableMessage(
    List<Map<String, dynamic>> hotelBookings,
    Set<int> reviewedBookingIds,
  ) {
    if (hotelBookings.isEmpty) {
      return 'You can write a review after completing a paid booking at this hotel.';
    }

    if (hotelBookings.any((booking) {
      return _isReviewableBookingForHotel(booking) &&
          _isReviewedBooking(booking, reviewedBookingIds);
    })) {
      return 'You have already reviewed your eligible booking for this hotel.';
    }

    final hasPaidBooking = hotelBookings.any((booking) {
      final payment = _asMap(booking['payment']);
      return BookingStatusUtils.isPaid(booking['status']) ||
          BookingStatusUtils.isPaid(booking['booking_status']) ||
          BookingStatusUtils.isPaid(payment?['payment_status']) ||
          BookingStatusUtils.isPaid(booking['payment_status']);
    });

    if (!hasPaidBooking) {
      return 'Only paid or completed bookings can be reviewed.';
    }

    final hasFutureCheckout = hotelBookings.any((booking) {
      final checkOut = _parseDate(booking['check_out']);
      if (checkOut == null) return false;
      final checkoutDate = DateTime(checkOut.year, checkOut.month, checkOut.day);
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      return !todayDate.isAfter(checkoutDate);
    });

    if (hasFutureCheckout) {
      return 'Reviews can be posted after your check-out date.';
    }

    return 'No eligible booking was found for this hotel.';
  }

  void _setWriteReviewError(String message) {
    if (!mounted) return;
    setState(() => _writeReviewError = message);
  }

  bool _isReviewableBookingForHotel(Map<String, dynamic> booking) {
    final payment = _asMap(booking['payment']);
    final bookingStatus = _firstText([
      booking['status'],
      booking['booking_status'],
    ]);
    final paymentStatus = _firstText([
      payment?['payment_status'],
      booking['payment_status'],
    ]);
    final checkOut = _parseDate(booking['check_out']);
    if (!BookingStatusUtils.canReviewAfterPaidStay(
      bookingStatus: bookingStatus,
      paymentStatus: paymentStatus,
      checkOut: checkOut,
    )) {
      return false;
    }

    if (_parseInt(booking['id']) == 0) return false;
    if (_hasReview(booking)) return false;

    return _bookingHotelId(booking) == widget.hotelId;
  }

  DateTime? _parseDate(dynamic value) {
    final text = value?.toString();
    if (text == null || text.isEmpty) return null;
    return DateTime.tryParse(text);
  }

  bool _hasReview(Map<String, dynamic> booking) {
    return _asMap(booking['review']) != null ||
        _asMap(booking['latest_review']) != null ||
        _readDataList(booking['reviews']).isNotEmpty;
  }

  bool _isReviewedBooking(
    Map<String, dynamic> booking,
    Set<int> reviewedBookingIds,
  ) {
    final bookingId = _parseInt(booking['id']);
    if (bookingId == 0) return false;
    return _hasReview(booking) || reviewedBookingIds.contains(bookingId);
  }

  Set<int> _reviewedBookingIds() {
    return _reviews
        .map((review) {
          final booking = _asMap(review['booking']);
          return _parseInt(review['booking_id'] ?? booking?['id']);
        })
        .where((bookingId) => bookingId != 0)
        .toSet();
  }

  int _bookingHotelId(Map<String, dynamic> booking) {
    final directHotelId = _parseInt(booking['hotel_id']);
    if (directHotelId != 0) return directHotelId;

    final room = _asMap(booking['room']);
    final roomHotelId = _parseInt(room?['hotel_id']);
    if (roomHotelId != 0) return roomHotelId;

    final roomHotel = _asMap(room?['hotel']);
    final nestedHotelId = _parseInt(roomHotel?['id']);
    if (nestedHotelId != 0) return nestedHotelId;

    final roomType = _asMap(room?['room_type']);
    final roomTypeHotel = _asMap(roomType?['hotel']);
    return _parseInt(roomTypeHotel?['id']);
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

  String _firstText(List<dynamic> values, {String fallback = ''}) {
    for (final value in values) {
      final text = value?.toString().trim();
      if (text != null && text.isNotEmpty) return text;
    }
    return fallback;
  }

  String _imageUrl(dynamic value) {
    if (value is String) return ApiConfig.assetUrl(_storagePath(value));

    final image = _asMap(value);
    final url = _firstText([
      image?['image_url'],
      image?['url'],
      image?['path'],
    ]);
    if (url.isEmpty) return '';

    return ApiConfig.assetUrl(_storagePath(url));
  }

  String _storagePath(String value) {
    final clean = value.trim();
    final uri = Uri.tryParse(clean);
    if (uri != null && uri.hasScheme) return clean;
    if (clean.startsWith('/storage/') || clean.startsWith('storage/')) {
      return clean;
    }
    return 'storage/${clean.replaceFirst(RegExp(r'^/+'), '')}';
  }

  Future<void> _loadReviews() async {
    final sortMap = {
      'Latest': 'latest',
      'Most popular': 'popular',
      'Picture': 'picture',
    };
    final response = await http.get(
      ApiConfig.uri(
        'reviews',
        queryParameters: {
          'hotel_id': widget.hotelId.toString(),
          'sort': sortMap[_selectedFilter] ?? 'latest',
          'per_page': '20',
        },
      ),
      headers: AuthService.authHeaders,
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (mounted) {
        setState(() {
          _reviews = ((data['data']['data'] as List<dynamic>? ?? []))
              .map((e) => e as Map<String, dynamic>)
              .toList();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: textDark),
        ),
        title: const Text(
          'Review',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryBlue))
          : _error != null
          ? _buildError()
          : _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _buildRatingSummary(),
              _buildFilterTabs(),
              _buildReviewsHeader(),
              if (_selectedFilter == 'Picture')
                _buildPictureGrid()
              else
                ...(_selectedFilter == 'Most popular'
                    ? _reviews.take(1).map((r) => _buildReviewItem(r))
                    : _reviews.map((r) => _buildReviewItem(r))),
              if (_reviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No reviews yet.',
                      style: TextStyle(color: textGrey),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRatingSummary() {
    final distribution = _ratingDistribution.isNotEmpty
        ? _ratingDistribution
        : {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    final maxCount = distribution.values.fold<int>(
      0,
      (max, count) => count > max ? count : max,
    );

    String formatCount(int count) {
      if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
      return '$count';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _averageRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  color: textDark,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: List.generate(5, (i) {
                  final filled = i < _averageRating.floor();
                  final halfFilled =
                      !filled &&
                      i < _averageRating &&
                      (_averageRating - _averageRating.floor()) >= 0.5;
                  return Icon(
                    halfFilled
                        ? Icons.star_half
                        : filled
                        ? Icons.star
                        : Icons.star_border,
                    color: starColor,
                    size: 18,
                  );
                }),
              ),
              const SizedBox(height: 4),
              Text(
                '${formatCount(_totalReviews)} review',
                style: const TextStyle(fontSize: 12, color: textGrey),
              ),
            ],
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 200,
            child: Column(
              children: [5, 4, 3, 2, 1].map((star) {
                final count = distribution[star] ?? 0;
                final ratio = maxCount > 0 ? count / maxCount : 0.0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        '$star',
                        style: const TextStyle(fontSize: 11, color: textDark),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: ratio.toDouble(),
                            minHeight: 6,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              star >= 4 ? textDark : Colors.grey[400]!,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 28,
                        child: Text(
                          formatCount(count),
                          style: const TextStyle(fontSize: 10, color: textGrey),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedFilter = filter);
              _loadReviews();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? primaryBlue : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? primaryBlue : Colors.grey[300]!,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    filter,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : textGrey,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 14,
                    color: isSelected ? Colors.white : textGrey,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildReviewsHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'All Reviews',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
              GestureDetector(
                onTap: _openWriteReview,
                child: _isOpeningReview
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Write Review',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primaryBlue,
                        ),
                      ),
              ),
            ],
          ),
          if (_writeReviewError != null) ...[
            const SizedBox(height: 10),
            InlineErrorBox(message: _writeReviewError!),
          ],
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(_error!),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loadData, child: const Text('Try Again')),
        ],
      ),
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    final user = review['user'] as Map<String, dynamic>?;
    final name = user?['name'] ?? 'User';
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final comment = review['comment'] ?? '';
    final profilePhoto = user?['profile_photo'] as String?;
    final reviewImages = review['review_images'] as List<dynamic>? ?? [];
    final likesCount = _parseInt(review['likes_count']);
    final commentsCount = _parseInt(review['comments_count']);
    final createdAt = review['created_at'] as String? ?? '';
    final timeAgo = _formatTimeAgo(createdAt);
    final isMostPopular = _selectedFilter == 'Most popular';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReviewDetailPage(review: review)),
      ),
      child: isMostPopular
          ? _buildMostPopularCard(
              name: name,
              rating: rating,
              comment: comment,
              profilePhoto: profilePhoto,
              reviewImages: reviewImages,
              likesCount: likesCount,
              commentsCount: commentsCount,
              timeAgo: timeAgo,
            )
          : _buildDefaultCard(
              name: name,
              rating: rating,
              comment: comment,
              profilePhoto: profilePhoto,
              reviewImages: reviewImages,
              likesCount: likesCount,
              commentsCount: commentsCount,
              timeAgo: timeAgo,
            ),
    );
  }

  Widget _buildDefaultCard({
    required String name,
    required int rating,
    required String comment,
    required String? profilePhoto,
    required List<dynamic> reviewImages,
    required int likesCount,
    required int commentsCount,
    required String timeAgo,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.grey[200],
                backgroundImage: profilePhoto != null
                    ? NetworkImage(profilePhoto)
                    : null,
                child: profilePhoto == null
                    ? Text(
                        name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                          fontSize: 16,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeAgo,
                      style: const TextStyle(fontSize: 11, color: textGrey),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < rating ? Icons.star : Icons.star_border,
                    color: starColor,
                    size: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            comment,
            style: const TextStyle(fontSize: 13, color: textDark, height: 1.5),
          ),
          if (reviewImages.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 84,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: reviewImages.length,
                itemBuilder: (_, i) {
                  final imageUrl = _imageUrl(reviewImages[i]);
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 84,
                    height: 84,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, color: Colors.grey),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              GestureDetector(
                onTap: () {},
                child: Row(
                  children: [
                    const Icon(
                      Icons.thumb_up_outlined,
                      size: 15,
                      color: textGrey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$likesCount likes',
                      style: const TextStyle(fontSize: 12, color: textGrey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  const Icon(
                    Icons.chat_bubble_outline,
                    size: 15,
                    color: textGrey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$commentsCount Comment',
                    style: const TextStyle(fontSize: 12, color: textGrey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
        ],
      ),
    );
  }

  Widget _buildMostPopularCard({
    required String name,
    required int rating,
    required String comment,
    required String? profilePhoto,
    required List<dynamic> reviewImages,
    required int likesCount,
    required int commentsCount,
    required String timeAgo,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.grey[200],
                backgroundImage: profilePhoto != null
                    ? NetworkImage(profilePhoto)
                    : null,
                child: profilePhoto == null
                    ? Text(
                        name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                          fontSize: 18,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeAgo,
                      style: const TextStyle(fontSize: 12, color: textGrey),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < rating ? Icons.star : Icons.star_border,
                    color: starColor,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            comment,
            style: const TextStyle(fontSize: 14, color: textDark, height: 1.6),
          ),
          if (reviewImages.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildPhotoGrid(reviewImages),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.thumb_up_alt_outlined,
                size: 16,
                color: textGrey,
              ),
              const SizedBox(width: 4),
              Text(
                '$likesCount likes',
                style: const TextStyle(fontSize: 12, color: textGrey),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.chat_bubble_outline, size: 16, color: textGrey),
              const SizedBox(width: 4),
              Text(
                '$commentsCount Comment',
                style: const TextStyle(fontSize: 12, color: textGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGrid(List<dynamic> images) {
    if (images.isEmpty) return const SizedBox.shrink();

    if (images.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          _imageUrl(images[0]),
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            height: 200,
            color: Colors.grey[200],
            child: const Icon(Icons.image, color: Colors.grey, size: 48),
          ),
        ),
      );
    }

    if (images.length == 2) {
      return Row(
        children: List.generate(2, (i) {
          final url = _imageUrl(images[i]);
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(
                right: i == 0 ? 4 : 0,
                left: i == 1 ? 4 : 0,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  url,
                  height: 160,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 160,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
              ),
            ),
          );
        }),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
                child: Image.network(
                  _imageUrl(images[0]),
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 140,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
                child: Image.network(
                  _imageUrl(images[1]),
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 140,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            _imageUrl(images[2]),
            width: double.infinity,
            height: 140,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              height: 140,
              color: Colors.grey[200],
              child: const Icon(Icons.image, color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPictureGrid() {
    final List<Map<String, dynamic>> allPhotos = [];
    for (final review in _reviews) {
      final images = review['review_images'] as List<dynamic>? ?? [];
      for (final img in images) {
        allPhotos.add({
          'image_url': _imageUrl(img),
          'review': review,
        });
      }
    }

    if (allPhotos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No photos yet.',
            style: TextStyle(color: Color(0xFF8A8A8A)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
          childAspectRatio: 1.0,
        ),
        itemCount: allPhotos.length,
        itemBuilder: (_, i) {
          final photo = allPhotos[i];
          final url = photo['image_url'] as String;
          final review = photo['review'] as Map<String, dynamic>;
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReviewDetailPage(review: review),
              ),
            ),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: Colors.grey[200],
                child: const Icon(Icons.image, color: Colors.grey),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatTimeAgo(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inDays >= 30) {
        final months = (diff.inDays / 30).floor();
        return '$months month${months == 1 ? '' : 's'} ago';
      }
      if (diff.inDays >= 7) {
        final weeks = (diff.inDays / 7).floor();
        return '$weeks week${weeks == 1 ? '' : 's'} ago';
      }
      if (diff.inDays >= 1) {
        return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
      }
      if (diff.inHours >= 1) {
        return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
      }
      return 'Just now';
    } catch (_) {
      return '';
    }
  }

  Widget _buildBottomNav() {
    return SleepioBottomNavigationBar(
      currentIndex: 0,
      onTap: (index) => openSleepioTab(context, index),
    );
  }
}
