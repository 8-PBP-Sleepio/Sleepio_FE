import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.onImageCaptured});

  final ValueChanged<File> onImageCaptured;

  // Membuat state untuk mengatur preview kamera dan foto yang berhasil diambil.
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  File? _capturedImage;
  bool _isPreviewMode = false;

  // Menyiapkan kamera saat halaman kamera pertama kali dibuka.
  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  // Menginisialisasi kamera perangkat agar bisa menampilkan preview.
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

  // Mengambil gambar dari kamera lalu menampilkannya di mode preview.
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

  // Menghapus foto sementara agar user bisa mengambil ulang foto.
  void _retakePicture() {
    setState(() {
      _capturedImage = null;
      _isPreviewMode = false;
    });
  }

  // Mengirim foto yang dipilih kembali ke halaman sebelumnya.
  void _confirmPicture() {
    if (_capturedImage != null) {
      widget.onImageCaptured(_capturedImage!);
      Navigator.pop(context);
    }
  }

  // Membersihkan controller kamera saat halaman ditutup.
  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  // Menentukan tampilan kamera aktif, loading, atau preview foto.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isPreviewMode ? 'Preview' : 'Camera'),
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

  // Membuat tampilan kamera lengkap dengan tombol ambil foto.
  Widget _buildCameraMode() {
    return Stack(
      children: [
        CameraPreview(_cameraController!),
        Positioned(
          bottom: 30,
          left: 0,
          right: 0,
          child: Center(
            child: FloatingActionButton(
              onPressed: _takePicture,
              child: const Icon(Icons.camera_alt, size: 30),
            ),
          ),
        ),
      ],
    );
  }

  // Membuat tampilan preview setelah foto berhasil diambil.
  Widget _buildPreviewMode() {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            color: Colors.black,
            child: Image.file(_capturedImage!, fit: BoxFit.contain),
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _retakePicture,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Retry', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _confirmPicture,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Ok', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
