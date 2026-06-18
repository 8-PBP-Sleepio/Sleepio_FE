import 'package:flutter/material.dart';

import '../models/hotel_model.dart';
import '../services/wishlist_service.dart';
import '../utils/error_message_utils.dart';
import 'hotel/hotel_detail_page.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  static const Color buttonBlue = Color(0xFF315DBB);

  late Future<List<HotelModel>> _wishlistFuture;

  @override
  void initState() {
    super.initState();
    _wishlistFuture = WishlistService.loadHotels();
  }

  Future<void> _refreshWishlist() async {
    setState(() {
      _wishlistFuture = WishlistService.loadHotels();
    });

    await _wishlistFuture;
  }

  Future<void> _removeHotel(HotelModel hotel) async {
    await WishlistService.remove(hotel.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${hotel.name} removed from wishlist.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    await _refreshWishlist();
  }

  Future<void> _openHotel(HotelModel hotel) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HotelDetailPage(hotelId: hotel.id)),
    );
    if (mounted) await _refreshWishlist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        title: const Text(
          'Wishlist',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<HotelModel>>(
        future: _wishlistFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _WishlistMessage(
              icon: Icons.error_outline,
              message: toEnglishMessage(snapshot.error),
              actionLabel: 'Try Again',
              onAction: _refreshWishlist,
            );
          }

          final hotels = snapshot.data ?? const <HotelModel>[];
          if (hotels.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshWishlist,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.24),
                  _WishlistMessageBody(
                    icon: Icons.favorite_border,
                    message: 'No hotels in your wishlist yet.',
                    actionLabel: 'Refresh',
                    onAction: _refreshWishlist,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshWishlist,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: hotels.length,
              itemBuilder: (context, index) {
                final hotel = hotels[index];
                return _WishlistCard(
                  hotel: hotel,
                  onTap: () => _openHotel(hotel),
                  onRemove: () => _removeHotel(hotel),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _WishlistMessage extends StatelessWidget {
  const _WishlistMessage({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _WishlistMessageBody(
        icon: icon,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }
}

class _WishlistMessageBody extends StatelessWidget {
  const _WishlistMessageBody({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.grey, size: 48),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: _WishlistPageState.buttonBlue,
              foregroundColor: Colors.white,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _WishlistCard extends StatelessWidget {
  const _WishlistCard({
    required this.hotel,
    required this.onTap,
    required this.onRemove,
  });

  final HotelModel hotel;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(blurRadius: 4, color: Colors.black12, offset: Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WishlistHotelImage(url: hotel.thumbnail),
                const SizedBox(width: 12),
                Expanded(child: _WishlistHotelInfo(hotel: hotel)),
                IconButton(
                  tooltip: 'Remove from wishlist',
                  onPressed: onRemove,
                  icon: const Icon(Icons.favorite, color: Colors.redAccent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WishlistHotelImage extends StatelessWidget {
  const _WishlistHotelImage({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url?.trim() ?? '';
    if (imageUrl.isEmpty) return _fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        imageUrl,
        width: 82,
        height: 82,
        fit: BoxFit.cover,
        errorBuilder: (context, _, _) => _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(Icons.hotel, color: Colors.grey),
    );
  }
}

class _WishlistHotelInfo extends StatelessWidget {
  const _WishlistHotelInfo({required this.hotel});

  final HotelModel hotel;

  @override
  Widget build(BuildContext context) {
    final location = [
      hotel.city,
      hotel.address,
    ].where((value) => value.trim().isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hotel.name,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Icon(Icons.location_on, color: Colors.grey, size: 12),
            const SizedBox(width: 3),
            Expanded(
              child: Text(
                location.isEmpty ? 'Location unavailable' : location,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star, color: Color(0xFFF4C430), size: 13),
            const SizedBox(width: 3),
            Text(
              '${hotel.averageRating.toStringAsFixed(1)}/5.0',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
