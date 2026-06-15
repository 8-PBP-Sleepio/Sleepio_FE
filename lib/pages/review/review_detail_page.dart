import 'dart:async';

import 'package:flutter/material.dart';

import '../../client/api_config.dart';
import '../../client/review_interaction_client.dart';
import '../../navigation/sleepio_navigation.dart';
import '../../services/auth_service.dart';
import '../../widgets/sleepio_bottom_navigation_bar.dart';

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
  final FocusNode _commentFocusNode = FocusNode();
  late Map<String, dynamic> _review;
  bool _isRefreshing = false;
  bool _isLikeBusy = false;
  bool _isCommenting = false;
  String? _commentError;

  @override
  void initState() {
    super.initState();
    _review = Map<String, dynamic>.from(widget.review);
    unawaited(_refreshReview());
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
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
        return '$months month${months == 1 ? '' : 's'} ago';
      } else if (diff.inDays >= 7) {
        final weeks = (diff.inDays / 7).floor();
        return '$weeks week${weeks == 1 ? '' : 's'} ago';
      } else if (diff.inDays >= 1) {
        return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
      } else {
        return 'Just now';
      }
    } catch (_) {
      return '1 week ago';
    }
  }

  List<Map<String, dynamic>> _readComments(Map<String, dynamic> review) {
    final rawComments = review['comments'] ?? review['review_comments'];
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
            'profilePhoto': user?['profile_photo']?.toString() ?? '',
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

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    final normalized = value?.toString().toLowerCase().trim();
    return normalized == 'true' || normalized == '1';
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

    final image = value is Map<String, dynamic> ? value : null;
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

  int get _reviewId => _parseInt(_review['id']);

  Future<void> _refreshReview() async {
    final reviewId = _reviewId;
    if (reviewId == 0 || _isRefreshing) return;

    setState(() => _isRefreshing = true);
    try {
      final review = await ReviewInteractionClient.getReview(reviewId);
      if (!mounted) return;
      setState(() {
        _review = review;
        _commentError = null;
      });
    } catch (_) {
      // Keep the initially passed review visible when refresh fails.
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  Future<void> _toggleLike() async {
    final reviewId = _reviewId;
    if (reviewId == 0 || _isLikeBusy) return;

    if (AuthService.currentSession == null) {
      _showMessage('Please login first to like a review.');
      return;
    }

    setState(() => _isLikeBusy = true);
    try {
      final review = await ReviewInteractionClient.toggleLike(reviewId);
      if (!mounted) return;
      setState(() => _review = review);
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLikeBusy = false);
    }
  }

  Future<void> _submitComment() async {
    final reviewId = _reviewId;
    final text = _commentController.text.trim();
    if (reviewId == 0 || _isCommenting) return;

    if (AuthService.currentSession == null) {
      setState(() => _commentError = 'Please login first to comment.');
      return;
    }

    if (text.isEmpty) {
      setState(() => _commentError = 'Comment cannot be empty.');
      return;
    }

    setState(() {
      _isCommenting = true;
      _commentError = null;
    });

    try {
      final review = await ReviewInteractionClient.postComment(
        reviewId: reviewId,
        comment: text,
      );
      if (!mounted) return;
      setState(() => _review = review);
      _commentController.clear();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _commentError = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isCommenting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _replyTo(String name) {
    final prefix = '@$name ';
    _commentController.text = prefix;
    _commentController.selection = TextSelection.collapsed(
      offset: prefix.length,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      FocusScope.of(context).requestFocus(_commentFocusNode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final review = _review;
    final user = review['user'] as Map<String, dynamic>?;
    final name = user?['name'] ?? 'User';
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final comment = review['comment'] ?? '';
    final profilePhoto = user?['profile_photo'] as String?;
    final reviewImages = review['review_images'] as List<dynamic>? ?? [];
    final comments = _readComments(review);
    final likesCount = _parseInt(review['likes_count']);
    final commentsCount = _parseInt(
      review['comments_count'] ?? comments.length,
    );
    final isLiked = _parseBool(review['is_liked']);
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
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: _toggleLike,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              _isLikeBusy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      isLiked
                                          ? Icons.thumb_up
                                          : Icons.thumb_up_outlined,
                                      size: 20,
                                      color: isLiked ? primaryBlue : textGrey,
                                    ),
                              const SizedBox(width: 6),
                              Text(
                                '$likesCount likes',
                                style: TextStyle(
                                  color: isLiked ? primaryBlue : textDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 22),
                      const Icon(
                        Icons.chat_bubble_outline,
                        size: 20,
                        color: textGrey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$commentsCount Comment',
                        style: const TextStyle(
                          color: textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (comments.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'Comments',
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
                  if (_isRefreshing)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                ],
              ),
            ),
          ),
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
        children: images.map((img) {
          final url = _imageUrl(img);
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
                  _imageUrl(images[0]),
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
                  _imageUrl(images[1]),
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
              _imageUrl(images[2]),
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
    final profilePhoto = comment['profilePhoto'] as String? ?? '';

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
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _replyTo(comment['name'] as String),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: primaryBlue,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Reply'),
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
                    backgroundImage: profilePhoto.isNotEmpty
                        ? NetworkImage(profilePhoto)
                        : null,
                    child: profilePhoto.isEmpty
                        ? Text(
                            (comment['name'] as String)
                                .substring(0, 1)
                                .toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryBlue,
                            ),
                          )
                        : null,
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
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _replyTo(comment['name'] as String),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: primaryBlue,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Reply'),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_commentError != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _commentError!,
                style: const TextStyle(
                  color: Color(0xFFFF3B3B),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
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
                    enabled: !_isCommenting,
                    focusNode: _commentFocusNode,
                    decoration: const InputDecoration(
                      hintText: 'Write a comment...',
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
                onTap: _isCommenting ? null : _submitComment,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: _isCommenting
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.white, size: 18),
                ),
              ),
            ],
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
}
