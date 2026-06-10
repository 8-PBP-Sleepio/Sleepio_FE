import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/hotel_model.dart';
import 'camera_screen.dart';

class AddReviewPage extends StatefulWidget {
  final HotelModel hotel;
  const AddReviewPage({super.key, required this.hotel});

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
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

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
      final pickedFiles = await _picker.pickMultiImage(imageQuality: 80);
      if (pickedFiles.isNotEmpty && mounted) {
        _addImages(pickedFiles.map((file) => File(file.path)));
      }
    }
  }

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

  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Please select a rating first',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: errorRed,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(18),
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Implement API call
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Review submitted successfully!',
              style: TextStyle(fontWeight: FontWeight.w700),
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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: $e',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            backgroundColor: errorRed,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getLocationText() {
    return "${widget.hotel.address}, ${widget.hotel.city}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Review",
          style: TextStyle(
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
            onPressed: _isLoading ? null : _submitReview,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    "Post",
                    style: TextStyle(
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
    if (_selectedImages.isEmpty) {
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
            itemCount: _selectedImages.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              if (index == _selectedImages.length) {
                return _AddMorePhotoTile(onTap: _showImagePickerOptions);
              }

              return _SelectedPhotoTile(
                image: _selectedImages[index],
                onRemove: () => _removeImage(index),
              );
            },
          ),
        ),
      ],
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
