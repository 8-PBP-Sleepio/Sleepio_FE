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

  List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final result = await Navigator.push<File>(
        context,
        MaterialPageRoute(
          builder: (context) => CameraScreen(
            onImageCaptured: (file) {
              Navigator.pop(context, file);
            },
          ),
        ),
      );
      if (result != null && mounted) {
        setState(() {
          _selectedImages.add(result);
        });
      }
    } else {
      final List<XFile>? pickedFiles = await _picker.pickMultiImage(
        imageQuality: 80,
      );
      if (pickedFiles != null && pickedFiles.isNotEmpty && mounted) {
        setState(() {
          _selectedImages.addAll(pickedFiles.map((file) => File(file.path)));
        });
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        final media = MediaQuery.of(sheetContext);
        final preferredHeight = (media.size.height * 0.38)
            .clamp(200.0, 280.0)
            .toDouble();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SizedBox(
            width: double.infinity,
            height: preferredHeight,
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
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                    const SizedBox(height: 8),
                    _PhotoActionButton(
                      icon: Icons.photo_library_outlined,
                      label: 'Add Photos From Gallery',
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

            // Add photos section
            const Text(
              "Add photos or videos",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textBlue,
              ),
            ),
            const SizedBox(height: 8),

            // Photo grid
            _selectedImages.isEmpty
                ? InkWell(
                    onTap: _showImagePickerOptions,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE7E9EF),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: buttonBlue.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.camera_alt_outlined,
                              color: buttonBlue,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Add photos or videos",
                            style: TextStyle(
                              color: Color(0xFF6D7890),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _selectedImages.length + 1,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            if (index == _selectedImages.length) {
                              return _AddMorePhotoTile(
                                onTap: _showImagePickerOptions,
                              );
                            }
                            return _SelectedPhotoTile(
                              image: _selectedImages[index],
                              onRemove: () => _removeImage(index),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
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
}

class _PhotoActionButton extends StatelessWidget {
  const _PhotoActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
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
      width: 100,
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(image, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: -4,
            right: -4,
            child: InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 22,
                height: 22,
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
                child: const Icon(Icons.close, size: 14, color: Colors.black87),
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
      width: 100,
      height: 100,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE7E9EF), width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_a_photo_outlined,
                color: _AddReviewPageState.buttonBlue,
                size: 24,
              ),
              const SizedBox(height: 6),
              Text(
                'ADD MORE',
                style: TextStyle(
                  color: _AddReviewPageState.buttonBlue,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
