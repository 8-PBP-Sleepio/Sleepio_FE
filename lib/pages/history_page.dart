import 'package:flutter/material.dart';
import '../models/hotel_model.dart'; // Import HotelModel yang benar
import 'add_review_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    // DUMMY DATA menggunakan HotelModel yang benar
    final List<HotelModel> historyHotels = [
      HotelModel(
        id: 3,
        name: "Raffles Jakarta",
        description: "Luxury hotel in Kuningan",
        address: "Kuningan",
        city: "South Jakarta",
        thumbnail:
            "https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=500",
        averageRating: 4.8,
      ),
      HotelModel(
        id: 4,
        name: "Four Seasons Hotel",
        description: "5-star hotel in Senayan",
        address: "Senayan",
        city: "Central Jakarta",
        thumbnail:
            "https://images.unsplash.com/photo-1455587734955-081b22074882?w=500",
        averageRating: 4.9,
      ),
      HotelModel(
        id: 5,
        name: "The St. Regis Jakarta",
        description: "Luxury hotel in SCBD",
        address: "SCBD",
        city: "South Jakarta",
        thumbnail:
            "https://images.unsplash.com/photo-1522798514-97ceb8c4f1c8?w=500",
        averageRating: 4.7,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        title: const Text(
          "History",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: historyHotels.length,
        itemBuilder: (context, index) {
          return _HistoryCard(hotel: historyHotels[index]);
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.hotel});
  final HotelModel hotel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(blurRadius: 6, color: Colors.black12, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: hotel.thumbnail != null && hotel.thumbnail!.isNotEmpty
                ? Image.network(
                    hotel.thumbnail!,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, __) => Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, size: 40),
                    ),
                  )
                : Container(
                    width: 90,
                    height: 90,
                    color: Colors.grey[300],
                    child: const Icon(Icons.hotel, size: 40),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hotel.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${hotel.averageRating.toStringAsFixed(1)}/5.0',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.grey, size: 12),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        "${hotel.address}, ${hotel.city}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStars(hotel.averageRating),
                    SizedBox(
                      height: 30,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF315DBB),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddReviewPage(hotel: hotel),
                            ),
                          );
                        },
                        child: const Text(
                          "Review",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStars(double rating) {
    int fullStars = rating.floor();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < fullStars ? Icons.star : Icons.star_border,
          color: const Color(0xFFF4C430),
          size: 14,
        );
      }),
    );
  }
}
