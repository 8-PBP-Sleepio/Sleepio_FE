import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../client/api_config.dart';
import '../../models/hotel_model.dart';
import '../../services/auth_service.dart';
import 'camera_screen.dart';

class AddReviewPage extends StatefulWidget {
  final HotelModel hotel;
  final int bookingId;
  final int? reviewId;
  final Map<String, dynamic>? initialReview;

  const AddReviewPage({
    super.key,
    required this.hotel,
    required this.bookingId,
    this.reviewId,
    this.initialReview,
  });

  @override
  State<AddReviewPage> createState() => _AddReviewPageState();
}

class _AddReviewPageState extends State<AddReviewPage> {
  static const Color buttonBlue = Color(0xFF315DBB);
  static const Color textBlue = Color(0xFF17345F);
  static const Color softGrey = Color(0xFFE7E9EF);
  static const Color errorRed = Color(0xFFFF4D4D);
  static const Color successGreen = Color(0xFF39C777);

  int _rating = 0;
  int _tempRating = 0;
  final TextEditingController _commentController = TextEditingController();

  final List<File> _selectedImages = [];
  final List<_ExistingReviewImage> _existingImages = [];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  bool get _isEditing => widget.reviewId != null;

  @override
  void initState() {
    super.initState();

    final review = widget.initialReview;
    if (review != null) {
      _rating = _intValue(review['rating']);
      _tempRating = _rating;
      _commentController.text = review['comment']?.toString() ?? '';
      _existingImages.addAll(_reviewImages(review));
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // Memilih sumber foto review dari kamera atau galeri.
  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (context) => CameraScreen(
            onImageCaptured: (file) {
              if (!mounted) return;
              _addImages([file]);
            },
          ),
        ),
      );
    } else {
      final pickedFiles = await _picker.pickMultiImage(
        imageQuality: 65,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (pickedFiles.isNotEmpty && mounted) {
        _addImages(pickedFiles.map((file) => File(file.path)));
      }
    }
  }

  // Menambahkan foto baru ke daftar review tanpa memasukkan file yang sama dua kali.
  void _addImages(Iterable<File> images) {
    final existingPaths = _selectedImages.map((file) => file.path).toSet();
    final newImages = images
        .where((image) => existingPaths.add(image.path))
        .toList();

    if (newImages.isEmpty) return;

    setState(() {
      _selectedImages.addAll(newImages);
    });
  }

  // Menampilkan pilihan untuk ambil foto dari kamera atau pilih dari galeri.
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: Colors.black.withValues(alpha: 0.08),
      builder: (sheetContext) {
        final media = MediaQuery.of(sheetContext);
        final preferredHeight = (media.size.height * 0.38)
            .clamp(230.0, 300.0)
            .toDouble();
        final maxHeight = media.size.height - media.padding.top - 24;
        final sheetHeight = preferredHeight > maxHeight
            ? maxHeight
            : preferredHeight;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SizedBox(
            width: double.infinity,
            height: sheetHeight,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: Color(0xFFF6F6F7),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4D4D6),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 17),
                    // Tombol untuk membuka kamera dan mengambil foto review baru.
                    _PhotoActionButton(
                      icon: Icons.camera_alt_outlined,
                      label: 'Take Photo',
                      height: 28,
                      iconSize: 11,
                      fontSize: 9,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                    const SizedBox(height: 8),
                    // Tombol untuk memilih satu atau beberapa foto review dari galeri.
                    _PhotoActionButton(
                      icon: Icons.photo_library_outlined,
                      label: 'Add Photos From Gallery',
                      height: 28,
                      iconSize: 11,
                      fontSize: 9,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _confirmSubmitReview() async {
    if (AuthService.currentSession == null) {
      _showSubmitError('Please login first to write a review.');
      return;
    }

    if (_rating == 0) {
      _showSubmitError('Please select a rating first.');
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isEditing ? 'Update Review?' : 'Submit Review?',
                  style: const TextStyle(
                    color: textBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: Color(0xFF8EEE6E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _submitReview();
                    },
                    child: Text(
                      _isEditing ? 'Update' : 'Submit',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submitReview() async {
    if (AuthService.currentSession == null) {
      _showSubmitError('Please login first to write a review.');
      return;
    }

    if (_rating == 0) {
      _showSubmitError('Please select a rating first.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        ApiConfig.uri(_isEditing ? 'reviews/${widget.reviewId}' : 'reviews'),
      )
        ..headers.addAll({
          'Accept': 'application/json',
          if (AuthService.currentSession != null)
            'Authorization': AuthService.currentSession!.authorizationHeader,
        })
        ..fields['rating'] = _rating.toString()
        ..fields['comment'] = _commentController.text.trim();

      if (_isEditing) {
        request.fields['_method'] = 'PUT';
        request.fields['replace_images'] = '1';
        for (var i = 0; i < _existingImages.length; i++) {
          request.fields['image_urls[$i]'] = _existingImages[i].storedValue;
        }
      } else {
        request.fields['booking_id'] = widget.bookingId.toString();
      }

      for (var i = 0; i < _selectedImages.length; i++) {
        final image = _selectedImages[i];
        request.files.add(
          await http.MultipartFile.fromPath('images[$i]', image.path),
        );
      }

      final response = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final responseBody = await response.stream.bytesToString();
      final payload = _decodeBody(responseBody);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(_messageFromPayload(payload, response.statusCode));
      }

      if (payload['status'] == false) {
        throw Exception(_messageFromPayload(payload, response.statusCode));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Review updated successfully!'
                  : 'Review submitted successfully!',
              style: const TextStyle(fontWeight: FontWeight.w700),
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
        Navigator.pop(context, true);
      }
    } on TimeoutException {
      if (mounted) {
        _showSubmitError('Connection to the server timed out.');
      }
    } catch (e) {
      if (mounted) {
        _showSubmitError(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) return <String, dynamic>{};

    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String _messageFromPayload(Map<String, dynamic> payload, int statusCode) {
    final errors = payload['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final firstValue = errors.values.first;
      if (firstValue is List && firstValue.isNotEmpty) {
        return firstValue.first.toString();
      }
      if (firstValue is String && firstValue.isNotEmpty) return firstValue;
    }

    final error = payload['error']?.toString();
    final friendlyError = _friendlyReviewError(error);
    if (friendlyError != null) return friendlyError;

    final message = payload['message']?.toString();
    final friendlyMessage = _friendlyReviewError(message);
    if (friendlyMessage != null) return friendlyMessage;

    return _isEditing
        ? 'Failed to update review ($statusCode).'
        : 'Failed to submit review ($statusCode).';
  }

  String? _friendlyReviewError(String? message) {
    final text = message?.trim();
    if (text == null || text.isEmpty) return null;

    final normalized = text.toLowerCase();
    if (normalized.contains('duplicate entry') &&
        normalized.contains('reviews_booking_id_unique')) {
      return 'This booking already has a review.';
    }

    if (normalized.contains('already has a review')) {
      return 'This booking already has a review.';
    }

    return text;
  }

  void _showSubmitError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: errorRed,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  String _getLocationText() {
    return "${widget.hotel.address}, ${widget.hotel.city}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _isEditing ? "Edit Review" : "Review",
          style: const TextStyle(
            color: textBlue,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF2E3748),
            size: 16,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hotel info
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: softGrey,
                    borderRadius: BorderRadius.circular(10),
                    image:
                        widget.hotel.thumbnail != null &&
                            widget.hotel.thumbnail!.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(widget.hotel.thumbnail!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child:
                      widget.hotel.thumbnail == null ||
                          widget.hotel.thumbnail!.isEmpty
                      ? const Icon(Icons.hotel, color: Colors.grey, size: 24)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.hotel.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: textBlue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getLocationText(),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6D7890),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Rating section
            const Text(
              "How was your stay? Let us know",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textBlue,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "Click the stars to rate your experience.",
              style: TextStyle(fontSize: 11, color: Color(0xFF6D7890)),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _rating = index + 1;
                    });
                  },
                  onTapDown: (_) {
                    setState(() {
                      _tempRating = index + 1;
                    });
                  },
                  onTapUp: (_) {
                    setState(() {
                      _tempRating = _rating;
                    });
                  },
                  onTapCancel: () {
                    setState(() {
                      _tempRating = _rating;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    child: Icon(
                      index < (_tempRating > 0 ? _tempRating : _rating)
                          ? Icons.star
                          : Icons.star_border,
                      color: const Color(0xFFF4C430),
                      size: 36,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            // Write review section
            const Text(
              "Write your review",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textBlue,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _commentController,
                maxLines: 3,
                style: const TextStyle(fontSize: 13, color: textBlue),
                decoration: InputDecoration(
                  hintText: "Write your review...",
                  hintStyle: const TextStyle(
                    color: Color(0xFFB0B8C5),
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
            ),
            const SizedBox(height: 20),

            _buildPhotoComposer(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              offset: const Offset(0, -4),
              blurRadius: 12,
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonBlue,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 2,
              shadowColor: Colors.black26,
            ),
            onPressed: _isLoading ? null : _confirmSubmitReview,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    _isEditing ? "Update" : "Post",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoComposer() {
    if (_existingImages.isEmpty && _selectedImages.isEmpty) {
      return _PhotoActionButton(
        icon: Icons.camera_alt_outlined,
        label: 'Add photos or videos',
        height: 28,
        iconSize: 11,
        fontSize: 9,
        onPressed: _showImagePickerOptions,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PHOTOS',
          style: TextStyle(
            color: textBlue,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 74,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _existingImages.length + _selectedImages.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              if (index == _existingImages.length + _selectedImages.length) {
                return _AddMorePhotoTile(onTap: _showImagePickerOptions);
              }

              if (index < _existingImages.length) {
                return _ExistingPhotoTile(
                  imageUrl: _existingImages[index].displayUrl,
                  onRemove: () {
                    setState(() {
                      _existingImages.removeAt(index);
                    });
                  },
                );
              }

              final localImageIndex = index - _existingImages.length;
              return _SelectedPhotoTile(
                image: _selectedImages[localImageIndex],
                onRemove: () => _removeImage(localImageIndex),
              );
            },
          ),
        ),
      ],
    );
  }
}

int _intValue(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

Map<String, dynamic>? _map(dynamic value) {
  return value is Map<String, dynamic> ? value : null;
}

List<dynamic> _list(dynamic value) {
  if (value is List<dynamic>) return value;
  return const [];
}

class _ExistingReviewImage {
  const _ExistingReviewImage({
    required this.storedValue,
    required this.displayUrl,
  });

  final String storedValue;
  final String displayUrl;
}

List<_ExistingReviewImage> _reviewImages(Map<String, dynamic> review) {
  final images = <_ExistingReviewImage>[];
  final rawImages = [
    ..._list(review['review_images']),
    ..._list(review['images']),
  ];

  for (final item in rawImages) {
    if (item is String && item.trim().isNotEmpty) {
      final storedValue = _storedImageValue(item);
      images.add(
        _ExistingReviewImage(
          storedValue: storedValue,
          displayUrl: ApiConfig.assetUrl(_storagePath(storedValue)),
        ),
      );
      continue;
    }

    final image = _map(item);
    final url = [
      image?['image_url'],
      image?['url'],
      image?['path'],
    ].map((value) => value?.toString().trim() ?? '').firstWhere(
          (value) => value.isNotEmpty,
          orElse: () => '',
        );
    if (url.isNotEmpty) {
      final storedValue = _storedImageValue(url);
      images.add(
        _ExistingReviewImage(
          storedValue: storedValue,
          displayUrl: ApiConfig.assetUrl(_storagePath(storedValue)),
        ),
      );
    }
  }

  return images;
}

String _storedImageValue(String value) {
  final clean = value.trim();
  final uri = Uri.tryParse(clean);
  if (uri != null && uri.hasScheme) {
    final storageIndex = uri.path.indexOf('/storage/');
    if (storageIndex >= 0) {
      return uri.path.substring(storageIndex + '/storage/'.length);
    }
    return clean;
  }
  return clean.replaceFirst(RegExp(r'^/+'), '').replaceFirst(
        RegExp(r'^storage/'),
        '',
      );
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

class _ExistingPhotoTile extends StatelessWidget {
  const _ExistingPhotoTile({required this.imageUrl, required this.onRemove});

  final String imageUrl;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 74,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: 4,
            right: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, color: Colors.grey),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      offset: const Offset(0, 1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.close, size: 12, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoActionButton extends StatelessWidget {
  const _PhotoActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.height = 36,
    this.iconSize = 14,
    this.fontSize = 11,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final double height;
  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: iconSize),
        label: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: .2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _AddReviewPageState.buttonBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
    );
  }
}

class _SelectedPhotoTile extends StatelessWidget {
  const _SelectedPhotoTile({required this.image, required this.onRemove});

  final File image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 74,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: 4,
            right: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(image, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      offset: const Offset(0, 1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.close, size: 12, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddMorePhotoTile extends StatelessWidget {
  const _AddMorePhotoTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 74,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: const Color(0xFFBBC5D2),
            radius: 7,
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  color: Color(0xFF6E7888),
                  size: 18,
                ),
                SizedBox(height: 6),
                Text(
                  'ADD MORE',
                  style: TextStyle(
                    color: Color(0xFF6E7888),
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dashWidth = 4.5;
      const dashGap = 3.5;

      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
