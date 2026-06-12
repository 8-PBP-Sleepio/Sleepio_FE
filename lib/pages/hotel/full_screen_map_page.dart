import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../theme/app_colors.dart';
import '../../utils/location_utils.dart';

class FullScreenMapPage extends StatefulWidget {
  const FullScreenMapPage({
    super.key,
    required this.hotelName,
    required this.hotelAddress,
    required this.latitude,
    required this.longitude,
    this.hotelThumbnail,
  });

  final String hotelName;
  final String hotelAddress;
  final double? latitude;
  final double? longitude;
  final String? hotelThumbnail;

  @override
  State<FullScreenMapPage> createState() => _FullScreenMapPageState();
}

class _FullScreenMapPageState extends State<FullScreenMapPage> {
  final MapController _mapController = MapController();
  LatLng? _currentLocation;
  bool _isLocating = false;
  String? _locationError;

  LatLng? get _hotelPoint {
    if (!LocationUtils.hasValidCoordinate(widget.latitude, widget.longitude)) {
      return null;
    }
    return LatLng(widget.latitude!, widget.longitude!);
  }

  double? get _distanceKm {
    final hotelPoint = _hotelPoint;
    final currentLocation = _currentLocation;
    if (hotelPoint == null || currentLocation == null) return null;

    return Geolocator.distanceBetween(
          currentLocation.latitude,
          currentLocation.longitude,
          hotelPoint.latitude,
          hotelPoint.longitude,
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
        _showLocationMessage(
          'Turn on device location to use this button.',
          action: SnackBarAction(
            label: 'Settings',
            onPressed: Geolocator.openLocationSettings,
          ),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showLocationMessage('Location permission is required.');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showLocationMessage(
          'Location permission is permanently denied.',
          action: SnackBarAction(
            label: 'Settings',
            onPressed: Geolocator.openAppSettings,
          ),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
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

  void _showLocationMessage(String message, {SnackBarAction? action}) {
    if (!mounted) return;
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

  Widget _buildMap() {
    final hotelPoint = _hotelPoint;
    if (hotelPoint == null) {
      return _MapUnavailable(message: 'Hotel coordinates are unavailable.');
    }

    final markers = <Marker>[
      Marker(
        point: hotelPoint,
        width: 46,
        height: 46,
        child: const Icon(Icons.location_pin, color: Colors.red, size: 46),
      ),
      if (_currentLocation != null)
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
    ];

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
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c'],
          userAgentPackageName: 'com.sleepio.fe',
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }

  Widget _buildTopControls() {
    return Row(
      children: [
        _FloatingMapButton(
          tooltip: 'Back',
          icon: Icons.arrow_back,
          onPressed: () => Navigator.pop(context),
        ),
        const Spacer(),
        _FloatingMapButton(
          tooltip: 'Current location',
          icon: Icons.my_location,
          onPressed: _isLocating ? null : _centerCurrentLocation,
          child: _isLocating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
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
        _FloatingMapButton(
          tooltip: 'Zoom in',
          icon: Icons.add,
          onPressed: () {
            _mapController.move(
              _mapController.camera.center,
              _mapController.camera.zoom + 1,
            );
          },
        ),
        const SizedBox(height: 10),
        _FloatingMapButton(
          tooltip: 'Zoom out',
          icon: Icons.remove,
          onPressed: () {
            _mapController.move(
              _mapController.camera.center,
              _mapController.camera.zoom - 1,
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomCard() {
    final distanceKm = _distanceKm;
    final image = widget.hotelThumbnail?.trim() ?? '';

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
                child: image.isNotEmpty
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
                        style: const TextStyle(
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

class _FloatingMapButton extends StatelessWidget {
  const _FloatingMapButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.child,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(14),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: child ?? Icon(icon),
      ),
    );
  }
}

class _MapUnavailable extends StatelessWidget {
  const _MapUnavailable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.map_outlined, size: 42, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
