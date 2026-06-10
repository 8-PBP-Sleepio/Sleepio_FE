// lib/pages/review_detail_page.dart
import 'package:flutter/material.dart';

class ReviewDetailPage extends StatefulWidget {
  const ReviewDetailPage({super.key, required this.review});
  final Map<String, dynamic> review;

  @override
  State<ReviewDetailPage> createState() => _ReviewDetailPageState();
}

class _ReviewDetailPageState extends State<ReviewDetailPage> {
  static const Color primaryBlue = Color(0xFF1B4FBE);
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textGrey = Color(0xFF8A8A8A);
  static const Color starColor = Color(0xFFFFC107);
  static const Color orangeColor = Color(0xFFE8650A);

  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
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
      } else {
        return 'Baru saja';
      }
    } catch (_) {
      return '1 minggu yang lalu';
    }
  }

  List<Map<String, dynamic>> _readComments(Map<String, dynamic> review) {
    final rawComments = review['comments'];
    if (rawComments is! List<dynamic>) return const [];

    return rawComments
        .whereType<Map<String, dynamic>>()
        .map((comment) {
          final user = comment['user'] as Map<String, dynamic>?;
          return {
            'isManagement':
                comment['is_management'] == true ||
                comment['isManagement'] == true ||
                comment['type']?.toString().toLowerCase() == 'management',
            'name':
                comment['name']?.toString() ??
                user?['name']?.toString() ??
                'User',
            'date': _formatTimeAgo(comment['created_at']?.toString() ?? ''),
            'comment':
                comment['comment']?.toString() ??
                comment['content']?.toString() ??
                '',
          };
        })
        .where((comment) {
          return (comment['comment'] as String).isNotEmpty;
        })
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final review = widget.review;
    final user = review['user'] as Map<String, dynamic>?;
    final name = user?['name'] ?? 'User';
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final comment = review['comment'] ?? '';
    final profilePhoto = user?['profile_photo'] as String?;
    final reviewImages = review['review_images'] as List<dynamic>? ?? [];
    final comments = _readComments(review);
    final createdAt = review['created_at'] as String? ?? '';
    final timeAgo = _formatTimeAgo(createdAt);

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
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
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
                              style: const TextStyle(
                                fontSize: 12,
                                color: textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Star rating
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
                  const SizedBox(height: 16),
                  // Comment text
                  Text(
                    comment,
                    style: const TextStyle(
                      fontSize: 14,
                      color: textDark,
                      height: 1.6,
                    ),
                  ),
                  // Photo Gallery
                  if (reviewImages.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Photo Gallery',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPhotoGallery(reviewImages),
                  ],
                  if (comments.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'Komentar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...comments.map((c) => _buildCommentItem(c)),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
          // Input komentar
          _buildCommentInput(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildPhotoGallery(List<dynamic> images) {
    if (images.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          images[0]['image_url'] as String? ?? '',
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
        children: images.map((img) {
          final url = img['image_url'] as String? ?? '';
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(
                right: img == images.first ? 4 : 0,
                left: img == images.last ? 4 : 0,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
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
        }).toList(),
      );
    }

    // 3+ images: grid layout like Figma
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  images[0]['image_url'] as String? ?? '',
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
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  images[1]['image_url'] as String? ?? '',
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
          ],
        ),
        if (images.length > 2) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              images[2]['image_url'] as String? ?? '',
              width: double.infinity,
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: 160,
                color: Colors.grey[200],
                child: const Icon(Icons.image, color: Colors.grey),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCommentItem(Map<String, dynamic> comment) {
    final isManagement = comment['isManagement'] as bool;

    if (isManagement) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3EE),
          borderRadius: BorderRadius.circular(12),
          border: const Border(left: BorderSide(color: orangeColor, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: orangeColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.hotel,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: orangeColor,
                      ),
                    ),
                  ],
                ),
                Text(
                  comment['date'],
                  style: const TextStyle(fontSize: 11, color: textGrey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              comment['comment'],
              style: const TextStyle(
                fontSize: 13,
                color: textDark,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    // Regular user comment
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.grey[200],
                    child: Text(
                      (comment['name'] as String).substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    comment['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: textDark,
                    ),
                  ),
                ],
              ),
              Text(
                comment['date'],
                style: const TextStyle(fontSize: 11, color: textGrey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment['comment'],
                  style: const TextStyle(
                    fontSize: 13,
                    color: textDark,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Balas',
                  style: TextStyle(
                    fontSize: 12,
                    color: primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _commentController,
                decoration: const InputDecoration(
                  hintText: 'Tulis komentar...',
                  hintStyle: TextStyle(color: textGrey, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                style: const TextStyle(fontSize: 13, color: textDark),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              if (_commentController.text.trim().isNotEmpty) {
                _commentController.clear();
              }
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: primaryBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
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
                  Text(
                    'Home',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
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
                  Icon(
                    Icons.calendar_month_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(height: 2),
                  Text(
                    'My Booking',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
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
                  Text(
                    'Profile',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
