import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../client/api_config.dart';
import 'review_detail_page.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key, required this.hotelId, required this.hotelName});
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
  int _totalReviews = 0;
  double _averageRating = 0.0;
  bool _isLoading = true;
  String? _error;
  String _selectedFilter = 'Latest';
  final List<String> _filters = ['Latest', 'Most popular', 'Picture'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      await Future.wait([_loadReviews(), _loadHotelStats()]);
    } catch (e) {
      if (mounted) setState(() => _error = 'Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadHotelStats() async {
    final response = await http.get(
      ApiConfig.uri('hotels/${widget.hotelId}'),
      headers: {"Accept": "application/json"},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final hotelData = data['data'] as Map<String, dynamic>;
      final dist = data['rating_distribution'] as Map<String, dynamic>? ?? {};
      final total = data['total_reviews'] as int? ?? 0;

      double avg = 0.0;
      final rawAvg = hotelData['average_rating'];
      if (rawAvg is double) avg = rawAvg;
      else if (rawAvg is int) avg = rawAvg.toDouble();
      else if (rawAvg is String) avg = double.tryParse(rawAvg) ?? 0.0;

      if (mounted) {
        setState(() {
          _averageRating = avg;
          _totalReviews = total;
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

  Future<void> _loadReviews() async {
    final sortMap = {
      'Latest': 'latest',
      'Most popular': 'popular',
      'Picture': 'picture',
    };
    final response = await http.get(
      ApiConfig.uri('reviews', queryParameters: {
        'hotel_id': widget.hotelId.toString(),
        'sort': sortMap[_selectedFilter] ?? 'latest',
        'per_page': '20',
      }),
      headers: {"Accept": "application/json"},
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
              else ...(
                _selectedFilter == 'Most popular'
                  ? _reviews.take(1).map((r) => _buildReviewItem(r))
                  : _reviews.map((r) => _buildReviewItem(r))
              ),
              if (_reviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text('Belum ada review.',
                        style: TextStyle(color: textGrey)),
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
    // Dummy distribution seperti Figma (2.4k review)
    final dummyDist = {5: 1800, 4: 420, 3: 110, 2: 45, 1: 12};
    final dummyTotal = 2400;
    final maxCount = dummyDist.values.reduce((a, b) => a > b ? a : b);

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
          // Left: big rating number + stars + total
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
                  final halfFilled = !filled &&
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
                '${formatCount(dummyTotal)} review',
                style: const TextStyle(fontSize: 12, color: textGrey),
              ),
            ],
          ),
          const SizedBox(width: 20),
          // Right: bar chart dengan lebar terbatas seperti Figma
          SizedBox(
            width: 200,
            child: Column(
              children: [5, 4, 3, 2, 1].map((star) {
                final count = dummyDist[star] ?? 0;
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Semua Ulasan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
          ),
          GestureDetector(
            onTap: () {
              // Navigate to write review page
            },
            child: const Text(
              'Tulis Ulasan',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: primaryBlue,
              ),
            ),
          ),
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
          ElevatedButton(
            onPressed: _loadData,
            child: const Text('Coba Lagi'),
          ),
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
    final createdAt = review['created_at'] as String? ?? '';
    final timeAgo = _formatTimeAgo(createdAt);
    final isMostPopular = _selectedFilter == 'Most popular';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReviewDetailPage(review: review),
        ),
      ),
      child: isMostPopular
          ? _buildMostPopularCard(
              name: name,
              rating: rating,
              comment: comment,
              profilePhoto: profilePhoto,
              reviewImages: reviewImages,
              timeAgo: timeAgo,
            )
          : _buildDefaultCard(
              name: name,
              rating: rating,
              comment: comment,
              profilePhoto: profilePhoto,
              reviewImages: reviewImages,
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
    required String timeAgo,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.grey[200],
                backgroundImage:
                    profilePhoto != null ? NetworkImage(profilePhoto) : null,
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
                    Text(name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: textDark)),
                    const SizedBox(height: 2),
                    Text(timeAgo,
                        style:
                            const TextStyle(fontSize: 11, color: textGrey)),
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
          Text(comment,
              style: const TextStyle(
                  fontSize: 13, color: textDark, height: 1.5)),
          if (reviewImages.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 84,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: reviewImages.length,
                itemBuilder: (_, i) {
                  final imageUrl =
                      reviewImages[i]['image_url'] as String? ?? '';
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 84,
                    height: 84,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[200],
                          child:
                              const Icon(Icons.image, color: Colors.grey),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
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
    required String timeAgo,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFEEEEEE)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.grey[200],
                backgroundImage:
                    profilePhoto != null ? NetworkImage(profilePhoto) : null,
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
                    Text(name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: textDark)),
                    const SizedBox(height: 2),
                    Text(timeAgo,
                        style:
                            const TextStyle(fontSize: 12, color: textGrey)),
                  ],
                ),
              ),
              // Star rating kanan atas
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
          // Comment
          Text(
            comment,
            style: const TextStyle(
              fontSize: 14,
              color: textDark,
              height: 1.6,
            ),
          ),
          // Photo grid (besar seperti Figma)
          if (reviewImages.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildPhotoGrid(reviewImages),
          ],
          const SizedBox(height: 12),
          // Suka + Komentar row
          Row(
            children: [
              const Icon(Icons.thumb_up_alt_outlined,
                  size: 16, color: textGrey),
              const SizedBox(width: 4),
              Text(
                '${(reviewImages.length * 8) + 0} Suka',
                style: const TextStyle(fontSize: 12, color: textGrey),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.chat_bubble_outline,
                  size: 16, color: textGrey),
              const SizedBox(width: 4),
              Text(
                '${reviewImages.length + 0} Komentar',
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
          images[0]['image_url'] as String? ?? '',
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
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
          final url = images[i]['image_url'] as String? ?? '';
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: i == 0 ? 4 : 0, left: i == 1 ? 4 : 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  url,
                  height: 160,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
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

    // 3+ images: 2 kolom atas + 1 bawah (seperti Figma)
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
                  images[0]['image_url'] as String? ?? '',
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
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
                  images[1]['image_url'] as String? ?? '',
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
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
            images[2]['image_url'] as String? ?? '',
            width: double.infinity,
            height: 140,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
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
    // Kumpulkan semua foto dari semua review yang punya foto
    final List<Map<String, dynamic>> allPhotos = [];
    for (final review in _reviews) {
      final images = review['review_images'] as List<dynamic>? ?? [];
      for (final img in images) {
        allPhotos.add({
          'image_url': img['image_url'] as String? ?? '',
          'review': review,
        });
      }
    }

    if (allPhotos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text('Belum ada foto.',
              style: TextStyle(color: Color(0xFF8A8A8A))),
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
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[200],
                child: const Icon(Icons.image, color: Colors.grey),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPictureCard(Map<String, dynamic> review) {
    final user = review['user'] as Map<String, dynamic>?;
    final name = user?['name'] ?? 'User';
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final comment = review['comment'] ?? '';
    final profilePhoto = user?['profile_photo'] as String?;
    final reviewImages = review['review_images'] as List<dynamic>? ?? [];
    final createdAt = review['created_at'] as String? ?? '';
    final timeAgo = _formatTimeAgo(createdAt);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReviewDetailPage(review: review),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info + rating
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
                      Text(name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: textDark)),
                      const SizedBox(height: 2),
                      Text(timeAgo,
                          style: const TextStyle(
                              fontSize: 12, color: textGrey)),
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
            // Comment
            Text(
              comment,
              style: const TextStyle(
                  fontSize: 14, color: textDark, height: 1.6),
            ),
            // Photo Gallery title
            if (reviewImages.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Photo Gallery',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
              const SizedBox(height: 12),
              _buildPhotoGrid(reviewImages),
            ],
            const SizedBox(height: 12),
            // Likes + Comments
            Row(
              children: [
                const Icon(Icons.thumb_up_alt_outlined,
                    size: 16, color: textGrey),
                const SizedBox(width: 4),
                const Text('24 likes',
                    style: TextStyle(fontSize: 12, color: textGrey)),
                const SizedBox(width: 16),
                const Icon(Icons.chat_bubble_outline,
                    size: 16, color: textGrey),
                const SizedBox(width: 4),
                const Text('3 Comment',
                    style: TextStyle(fontSize: 12, color: textGrey)),
              ],
            ),
          ],
        ),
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
        return '$months bulan yang lalu';
      } else if (diff.inDays >= 7) {
        final weeks = (diff.inDays / 7).floor();
        return '$weeks minggu yang lalu';
      } else if (diff.inDays >= 1) {
        return '${diff.inDays} hari yang lalu';
      } else if (diff.inHours >= 1) {
        return '${diff.inHours} jam yang lalu';
      } else {
        return 'Baru saja';
      }
    } catch (_) {
      return '';
    }
  }

  Widget _buildBottomNav() {
    return Container(
      height: 60,
      color: const Color(0xFF315DBB),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.home_outlined, color: Colors.white, size: 20),
                  SizedBox(height: 2),
                  Text('Home',
                      style: TextStyle(color: Colors.white, fontSize: 10)),
                ],
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {},
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_month_outlined,
                      color: Colors.white, size: 20),
                  SizedBox(height: 2),
                  Text('My Booking',
                      style: TextStyle(color: Colors.white, fontSize: 10)),
                ],
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {},
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person, color: Colors.white, size: 20),
                  SizedBox(height: 2),
                  Text('Profile',
                      style: TextStyle(color: Colors.white, fontSize: 10)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}