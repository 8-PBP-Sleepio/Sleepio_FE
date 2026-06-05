import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../theme/app_colors.dart';

class FullScreenMapPage extends StatefulWidget {
  final String hotelName;
  final String hotelAddress;
  final double? latitude;
  final double? longitude;
  final String? hotelThumbnail;
  final double? distanceKm;

  const FullScreenMapPage({
    super.key,
    required this.hotelName,
    required this.hotelAddress,
    required this.latitude,
    required this.longitude,
    this.hotelThumbnail,
    this.distanceKm,
  });

  @override
  State<FullScreenMapPage> createState() => _FullScreenMapPageState();
}

class _FullScreenMapPageState extends State<FullScreenMapPage> {
  final MapController _mapController = MapController();
  LatLng? _currentLocation;
  bool _isLocating = false;
  String? _locationError;

  void _showLocationMessage(String message, {SnackBarAction? action}) {
    setState(() {
      _locationError = message;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          action: action,
        ),
      );
  }

  LatLng? get _hotelPoint {
    if (widget.latitude == null || widget.longitude == null) return null;
    return LatLng(widget.latitude!, widget.longitude!);
  }

  double? get _effectiveDistanceKm {
    if (widget.distanceKm != null) return widget.distanceKm;
    if (_currentLocation == null || _hotelPoint == null) return null;
    return Geolocator.distanceBetween(
          _currentLocation!.latitude,
          _currentLocation!.longitude,
          _hotelPoint!.latitude,
          _hotelPoint!.longitude,
        ) /
        1000;
  }

  Future<void> _centerCurrentLocation() async {
    setState(() {
      _isLocating = true;
      _locationError = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        _showLocationMessage(
          'Turn on device location to use this button.',
          action: SnackBarAction(
            label: 'Settings',
            onPressed: () => Geolocator.openLocationSettings(),
          ),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        _showLocationMessage('Location permission is required.');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        _showLocationMessage(
          'Location permission is permanently denied.',
          action: SnackBarAction(
            label: 'Settings',
            onPressed: () => Geolocator.openAppSettings(),
          ),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final current = LatLng(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() {
        _currentLocation = current;
        _locationError = null;
      });
      _mapController.move(current, 15);
    } catch (_) {
      if (!mounted) return;
      _showLocationMessage('Unable to fetch current location.');
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  Widget _buildMap() {
    final hotelPoint = _hotelPoint;
    if (hotelPoint == null) {
      return Container(
        color: Colors.grey.shade100,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined, size: 42, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(
              'Hotel coordinates are unavailable.',
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],
        ),
      );
    }

    final markers = <Marker>[
      Marker(
        point: hotelPoint,
        width: 46,
        height: 46,
        child: const Icon(Icons.location_pin, color: Colors.red, size: 46),
      ),
    ];

    if (_currentLocation != null) {
      markers.add(
        Marker(
          point: _currentLocation!,
          width: 28,
          height: 28,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue.shade600,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      );
    }

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: hotelPoint,
        initialZoom: 15,
        minZoom: 4,
        maxZoom: 19,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.sleepio_fe',
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }

  Widget _buildTopControls() {
    return Row(
      children: [
        Material(
          color: Colors.white,
          elevation: 2,
          borderRadius: BorderRadius.circular(14),
          child: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
        ),

        const Spacer(),

        Material(
          color: Colors.white,
          elevation: 2,
          borderRadius: BorderRadius.circular(14),
          child: IconButton(
            tooltip: 'Current location',
            onPressed: _isLocating ? null : _centerCurrentLocation,
            icon: _isLocating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationErrorBanner() {
    final message = _locationError;
    if (message == null) return const SizedBox.shrink();

    return Material(
      color: const Color(0xFFFFE8E8),
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFFD43C3C), size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFFD43C3C),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoomControls() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.white,
          elevation: 2,
          borderRadius: BorderRadius.circular(14),
          child: IconButton(
            tooltip: 'Zoom in',
            onPressed: () {
              _mapController.move(
                _mapController.camera.center,
                _mapController.camera.zoom + 1,
              );
            },
            icon: const Icon(Icons.add),
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: Colors.white,
          elevation: 2,
          borderRadius: BorderRadius.circular(14),
          child: IconButton(
            tooltip: 'Zoom out',
            onPressed: () {
              _mapController.move(
                _mapController.camera.center,
                _mapController.camera.zoom - 1,
              );
            },
            icon: const Icon(Icons.remove),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomCard() {
    final distanceKm = _effectiveDistanceKm;
    final image = widget.hotelThumbnail;

    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                blurRadius: 24,
                color: Colors.black.withValues(alpha: 0.16),
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: image != null && image.isNotEmpty
                    ? Image.network(
                        image,
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _hotelPlaceholder(),
                      )
                    : _hotelPlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.hotelName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.hotelAddress,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        height: 1.35,
                      ),
                    ),
                    if (distanceKm != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${distanceKm.toStringAsFixed(distanceKm < 10 ? 1 : 0)} km from your current location',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hotelPlaceholder() {
    return Container(
      width: 58,
      height: 58,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(Icons.hotel, color: Colors.grey.shade500),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: _buildMap()),

          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: _buildTopControls(),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 66,
            left: 16,
            right: 16,
            child: _buildLocationErrorBanner(),
          ),

          Positioned(right: 16, bottom: 180, child: _buildZoomControls()),

          Positioned.fill(child: IgnorePointer(child: _buildBottomCard())),
        ],
      ),
    );
  }
}
