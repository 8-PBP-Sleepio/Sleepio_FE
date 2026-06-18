import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.onImageCaptured});

  final ValueChanged<File> onImageCaptured;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  static const Color _textBlue = Color(0xFF27345C);
  static const Color _accentGold = Color(0xFFD6C11B);

  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  File? _capturedImage;
  bool _isPreviewMode = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception('No camera available');
      }

      final firstCamera = cameras.first;

      _cameraController = CameraController(
        firstCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (error) {
      debugPrint('Error initializing camera: $error');
    }
  }

  Future<void> _takePicture() async {
    try {
      if (_cameraController == null ||
          !_cameraController!.value.isInitialized) {
        return;
      }

      final image = await _cameraController!.takePicture();
      if (!mounted) return;

      setState(() {
        _capturedImage = File(image.path);
        _isPreviewMode = true;
      });
    } catch (error) {
      debugPrint('Error taking picture: $error');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to take picture')));
      }
    }
  }

  void _retakePicture() {
    setState(() {
      _capturedImage = null;
      _isPreviewMode = false;
    });
  }

  void _confirmPicture() {
    if (_capturedImage != null) {
      widget.onImageCaptured(_capturedImage!);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: !_isCameraInitialized && !_isPreviewMode
          ? const Center(child: CircularProgressIndicator())
          : _isPreviewMode
          ? _buildPreviewMode()
          : _buildCameraMode(),
    );
  }

  Widget _buildCameraMode() {
    return Column(
      children: [
        Expanded(child: CameraPreview(_cameraController!)),
        Container(
          width: double.infinity,
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 34),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Document',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Video',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Photo',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _accentGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Portrait',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Night',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Center(
                child: GestureDetector(
                  onTap: _takePicture,
                  child: Container(
                    width: 76,
                    height: 76,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE0E0E0),
                        width: 5,
                      ),
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF8B929A),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewMode() {
    //PREVIEW MODE: Menampilkan gambar yang sudah diambil, dengan tombol Retry dan Ok di bawahnya. */
    return Column(
      children: [
        Flexible(
          flex: 7,
          child: Container(
            width: double.infinity,
            color: Colors.black,
            child: kIsWeb
                ? Image.network(_capturedImage!.path, fit: BoxFit.cover)
                : Image.file(_capturedImage!, fit: BoxFit.cover),
          ),
        ),
        SizedBox(
          height: 64,
          child: Row(
            children: [
              Expanded(
                child: _PreviewActionButton(
                  label: 'Retry',
                  onPressed: _retakePicture,
                ),
              ),
              Container(width: 1, color: Colors.black),
              Expanded(
                child: _PreviewActionButton(
                  label: 'Ok',
                  onPressed: _confirmPicture,
                ),
              ),
            ],
          ),
        ),
        const Flexible(
          flex: 3,
          child: SizedBox.expand(child: ColoredBox(color: Colors.white)),
        ),
      ],
    );
  }
}

class _PreviewActionButton extends StatelessWidget {
  //Ini adalah widget custom untuk tombol Retry dan Ok, supaya style-nya sama.
  const _PreviewActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xFFE1E1E1),
          foregroundColor: _CameraScreenState._textBlue,
          shape: const RoundedRectangleBorder(),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      ),
    );
  }
}
