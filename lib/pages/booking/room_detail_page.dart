import 'package:flutter/material.dart'; // Mengimpor dependency yang dibutuhkan.
import 'package:intl/intl.dart'; // Mengimpor dependency yang dibutuhkan.

import '../../navigation/sleepio_navigation.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../widgets/sleepio_bottom_navigation_bar.dart'; // Mengimpor dependency yang dibutuhkan.
import 'booking_page.dart'; // Mengimpor dependency yang dibutuhkan.

class RoomDetailPage extends StatefulWidget { // Mendeklarasikan class.
  const RoomDetailPage({super.key, required this.roomData}); // Mendeklarasikan nilai atau constructor konstan.
  final Map<String, dynamic> roomData; // Menyimpan nilai final.

  @override // Menimpa method bawaan Flutter.
  State<RoomDetailPage> createState() => _RoomDetailPageState(); // Penjelasan baris kode.
} // Menutup blok kode.

class _RoomDetailPageState extends State<RoomDetailPage> { // Mendeklarasikan class.
  static const Color primaryBlue = Color(0xFF1B4FBE); // Mendeklarasikan member static.
  static const Color textDark = Color(0xFF1A1A2E); // Mendeklarasikan member static.
  static const Color textGrey = Color(0xFF8A8A8A); // Mendeklarasikan member static.

  int _currentImageIndex = 0; // Penjelasan baris kode.
  List<String> _roomImages = []; // Penjelasan baris kode.
  late PageController _pageController; // Penjelasan baris kode.

  @override // Menimpa method bawaan Flutter.
  void initState() { // Menjalankan aksi tanpa nilai balik.
    super.initState(); // Penjelasan baris kode.
    _pageController = PageController(viewportFraction: 0.78); // Penjelasan baris kode.
    _loadImages(); // Penjelasan baris kode.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  void dispose() { // Menjalankan aksi tanpa nilai balik.
    _pageController.dispose(); // Penjelasan baris kode.
    super.dispose(); // Penjelasan baris kode.
  } // Menutup blok kode.

  void _loadImages() { // Menjalankan aksi tanpa nilai balik.
    final images = widget.roomData['room_images'] as List<dynamic>? ?? []; // Menyimpan nilai final.
    setState(() { // Memperbarui state tampilan.
      _roomImages = images.map((e) => e['image_url'] as String).toList(); // Penjelasan baris kode.
    }); // Penjelasan baris kode.
  } // Menutup blok kode.

  int _parseInt(dynamic value) { // Penjelasan baris kode.
    if (value == null) return 0; // Mengecek kondisi tertentu.
    if (value is int) return value; // Mengecek kondisi tertentu.
    if (value is double) return value.toInt(); // Mengecek kondisi tertentu.
    return int.tryParse(value.toString()) ?? 0; // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  String _formatPrice(dynamic price) { // Penjelasan baris kode.
    final amount = double.tryParse(price.toString()) ?? 0; // Menyimpan nilai final.
    return NumberFormat.currency( // Mengembalikan nilai dari fungsi.
      locale: 'id_ID', // Penjelasan baris kode.
      symbol: 'Rp ', // Penjelasan baris kode.
      decimalDigits: 0, // Penjelasan baris kode.
    ).format(amount); // Penjelasan baris kode.
  } // Menutup blok kode.

  IconData _facilityIcon(String icon) { // Menampilkan ikon pada UI.
    switch (icon) { // Penjelasan baris kode.
      case 'wifi':
        return Icons.wifi; // Mengembalikan nilai dari fungsi.
      case 'waves':
        return Icons.pool; // Mengembalikan nilai dari fungsi.
      case 'parking-circle':
        return Icons.local_parking; // Mengembalikan nilai dari fungsi.
      case 'utensils':
        return Icons.restaurant; // Mengembalikan nilai dari fungsi.
      case 'dumbbell':
        return Icons.fitness_center; // Mengembalikan nilai dari fungsi.
      case 'wind':
        return Icons.ac_unit; // Mengembalikan nilai dari fungsi.
      case 'tv':
        return Icons.tv; // Mengembalikan nilai dari fungsi.
      case 'bath':
        return Icons.bathtub; // Mengembalikan nilai dari fungsi.
      case 'briefcase':
        return Icons.work_outline; // Mengembalikan nilai dari fungsi.
      case 'glass-water':
        return Icons.local_bar; // Mengembalikan nilai dari fungsi.
      case 'clock':
        return Icons.access_time; // Mengembalikan nilai dari fungsi.
      default:
        return Icons.star; // Mengembalikan nilai dari fungsi.
    } // Menutup blok kode.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  Widget build(BuildContext context) { // Membuat widget tampilan.
    final title = widget.roomData['title'] ?? 'Room'; // Menyimpan nilai final.
    final description = widget.roomData['description'] ?? ''; // Menyimpan nilai final.
    final price = widget.roomData['price_per_night'] ?? 0; // Menyimpan nilai final.
    final capacity = widget.roomData['capacity'] ?? 0; // Menyimpan nilai final.
    final facilities = widget.roomData['facilities'] as List<dynamic>? ?? []; // Menyimpan nilai final.

    return Scaffold( // Mengembalikan nilai dari fungsi.
      backgroundColor: const Color(0xFFF5F7FA), // Penjelasan baris kode.
      body: CustomScrollView( // Penjelasan baris kode.
        slivers: [ // Penjelasan baris kode.
          _buildSliverAppBar(), // Penjelasan baris kode.
          SliverToBoxAdapter( // Penjelasan baris kode.
            child: Column( // Penjelasan baris kode.
              crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
              children: [ // Penjelasan baris kode.
                const SizedBox(height: 16), // Mendeklarasikan nilai atau constructor konstan.
                // Room Info Card
                Container( // Penjelasan baris kode.
                  margin: const EdgeInsets.symmetric(horizontal: 16), // Penjelasan baris kode.
                  padding: const EdgeInsets.all(16), // Penjelasan baris kode.
                  decoration: BoxDecoration( // Penjelasan baris kode.
                    color: Colors.white, // Penjelasan baris kode.
                    borderRadius: BorderRadius.circular(12), // Penjelasan baris kode.
                    boxShadow: [ // Penjelasan baris kode.
                      BoxShadow( // Penjelasan baris kode.
                        color: Colors.black.withValues(alpha: 0.06), // Penjelasan baris kode.
                        blurRadius: 8, // Penjelasan baris kode.
                        offset: const Offset(0, 2), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                  child: Column( // Penjelasan baris kode.
                    crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
                    children: [ // Penjelasan baris kode.
                      Text( // Menampilkan teks pada UI.
                        title, // Penjelasan baris kode.
                        style: const TextStyle( // Penjelasan baris kode.
                          fontSize: 16, // Penjelasan baris kode.
                          fontWeight: FontWeight.w800, // Penjelasan baris kode.
                          color: textDark, // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      const SizedBox(height: 6), // Mendeklarasikan nilai atau constructor konstan.
                      Text( // Menampilkan teks pada UI.
                        description, // Penjelasan baris kode.
                        style: const TextStyle( // Penjelasan baris kode.
                          fontSize: 12, // Penjelasan baris kode.
                          color: textGrey, // Penjelasan baris kode.
                          height: 1.5, // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                const SizedBox(height: 12), // Mendeklarasikan nilai atau constructor konstan.
                // Facilities Card
                Container( // Penjelasan baris kode.
                  margin: const EdgeInsets.symmetric(horizontal: 16), // Penjelasan baris kode.
                  padding: const EdgeInsets.all(12), // Penjelasan baris kode.
                  decoration: BoxDecoration( // Penjelasan baris kode.
                    color: Colors.white, // Penjelasan baris kode.
                    borderRadius: BorderRadius.circular(12), // Penjelasan baris kode.
                    boxShadow: [ // Penjelasan baris kode.
                      BoxShadow( // Penjelasan baris kode.
                        color: Colors.black.withValues(alpha: 0.06), // Penjelasan baris kode.
                        blurRadius: 8, // Penjelasan baris kode.
                        offset: const Offset(0, 2), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                  child: Column( // Penjelasan baris kode.
                    crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
                    children: [ // Penjelasan baris kode.
                      const Text( // Mendeklarasikan nilai atau constructor konstan.
                        'Facilities', // Penjelasan baris kode.
                        style: TextStyle( // Penjelasan baris kode.
                          fontSize: 14, // Penjelasan baris kode.
                          fontWeight: FontWeight.w700, // Penjelasan baris kode.
                          color: textDark, // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      const SizedBox(height: 10), // Mendeklarasikan nilai atau constructor konstan.
                      GridView.builder( // Penjelasan baris kode.
                        shrinkWrap: true, // Penjelasan baris kode.
                        physics: const NeverScrollableScrollPhysics(), // Penjelasan baris kode.
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount( // Mendeklarasikan nilai atau constructor konstan.
                              crossAxisCount: 3, // Penjelasan baris kode.
                              childAspectRatio: 2.0, // Penjelasan baris kode.
                              crossAxisSpacing: 8, // Penjelasan baris kode.
                              mainAxisSpacing: 8, // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                        itemCount: facilities.length, // Penjelasan baris kode.
                        itemBuilder: (_, i) { // Penjelasan baris kode.
                          final f = facilities[i] as Map<String, dynamic>; // Menyimpan nilai final.
                          return Container( // Mengembalikan nilai dari fungsi.
                            decoration: BoxDecoration( // Penjelasan baris kode.
                              color: const Color(0xFFF5F5F5), // Penjelasan baris kode.
                              borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                            child: Row( // Penjelasan baris kode.
                              mainAxisAlignment: MainAxisAlignment.center, // Penjelasan baris kode.
                              children: [ // Penjelasan baris kode.
                                Icon( // Menampilkan ikon pada UI.
                                  _facilityIcon(f['icon'] ?? ''), // Menampilkan ikon pada UI.
                                  size: 16, // Penjelasan baris kode.
                                  color: textDark, // Penjelasan baris kode.
                                ), // Penjelasan baris kode.
                                const SizedBox(width: 4), // Mendeklarasikan nilai atau constructor konstan.
                                Flexible( // Penjelasan baris kode.
                                  child: Text( // Menampilkan teks pada UI.
                                    f['name'] ?? '', // Penjelasan baris kode.
                                    style: const TextStyle( // Penjelasan baris kode.
                                      fontSize: 10, // Penjelasan baris kode.
                                      color: textDark, // Penjelasan baris kode.
                                    ), // Penjelasan baris kode.
                                    maxLines: 1, // Penjelasan baris kode.
                                    overflow: TextOverflow.ellipsis, // Penjelasan baris kode.
                                  ), // Penjelasan baris kode.
                                ), // Penjelasan baris kode.
                              ], // Menutup blok kode.
                            ), // Penjelasan baris kode.
                          ); // Menutup blok kode.
                        }, // Menutup blok kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                const SizedBox(height: 12), // Mendeklarasikan nilai atau constructor konstan.
                // Price per Night
                Container( // Penjelasan baris kode.
                  margin: const EdgeInsets.symmetric(horizontal: 16), // Penjelasan baris kode.
                  padding: const EdgeInsets.symmetric( // Penjelasan baris kode.
                    horizontal: 16, // Penjelasan baris kode.
                    vertical: 14, // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  decoration: BoxDecoration( // Penjelasan baris kode.
                    color: Colors.white, // Penjelasan baris kode.
                    borderRadius: BorderRadius.circular(12), // Penjelasan baris kode.
                    boxShadow: [ // Penjelasan baris kode.
                      BoxShadow( // Penjelasan baris kode.
                        color: Colors.black.withValues(alpha: 0.06), // Penjelasan baris kode.
                        blurRadius: 8, // Penjelasan baris kode.
                        offset: const Offset(0, 2), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                  child: Row( // Penjelasan baris kode.
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // Penjelasan baris kode.
                    children: [ // Penjelasan baris kode.
                      const Text( // Mendeklarasikan nilai atau constructor konstan.
                        'Price per Night', // Penjelasan baris kode.
                        style: TextStyle(fontSize: 13, color: textGrey), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      Text( // Menampilkan teks pada UI.
                        _formatPrice(price), // Penjelasan baris kode.
                        style: const TextStyle( // Penjelasan baris kode.
                          fontSize: 14, // Penjelasan baris kode.
                          fontWeight: FontWeight.w800, // Penjelasan baris kode.
                          color: textDark, // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                const SizedBox(height: 12), // Mendeklarasikan nilai atau constructor konstan.
                // Capacity
                Container( // Penjelasan baris kode.
                  margin: const EdgeInsets.symmetric(horizontal: 16), // Penjelasan baris kode.
                  padding: const EdgeInsets.symmetric( // Penjelasan baris kode.
                    horizontal: 16, // Penjelasan baris kode.
                    vertical: 14, // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  decoration: BoxDecoration( // Penjelasan baris kode.
                    color: Colors.white, // Penjelasan baris kode.
                    borderRadius: BorderRadius.circular(12), // Penjelasan baris kode.
                    boxShadow: [ // Penjelasan baris kode.
                      BoxShadow( // Penjelasan baris kode.
                        color: Colors.black.withValues(alpha: 0.06), // Penjelasan baris kode.
                        blurRadius: 8, // Penjelasan baris kode.
                        offset: const Offset(0, 2), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                  child: Row( // Penjelasan baris kode.
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // Penjelasan baris kode.
                    children: [ // Penjelasan baris kode.
                      const Text( // Mendeklarasikan nilai atau constructor konstan.
                        'Capacity', // Penjelasan baris kode.
                        style: TextStyle(fontSize: 13, color: textGrey), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      Row( // Penjelasan baris kode.
                        children: [ // Penjelasan baris kode.
                          const Icon( // Mendeklarasikan nilai atau constructor konstan.
                            Icons.people_outline, // Penjelasan baris kode.
                            size: 16, // Penjelasan baris kode.
                            color: textDark, // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                          const SizedBox(width: 6), // Mendeklarasikan nilai atau constructor konstan.
                          Text( // Menampilkan teks pada UI.
                            'Max. $capacity Guests', // Penjelasan baris kode.
                            style: const TextStyle( // Penjelasan baris kode.
                              fontSize: 13, // Penjelasan baris kode.
                              fontWeight: FontWeight.w600, // Penjelasan baris kode.
                              color: textDark, // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                        ], // Menutup blok kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                const SizedBox(height: 24), // Mendeklarasikan nilai atau constructor konstan.
                // Book Now Button
                Padding( // Penjelasan baris kode.
                  padding: const EdgeInsets.symmetric(horizontal: 16), // Penjelasan baris kode.
                  child: SizedBox( // Penjelasan baris kode.
                    width: double.infinity, // Penjelasan baris kode.
                    height: 52, // Penjelasan baris kode.
                    child: ElevatedButton( // Penjelasan baris kode.
                      onPressed: () { // Penjelasan baris kode.
                        final hotelId = _parseInt(widget.roomData['hotel_id']); // Menyimpan nilai final.
                        if (hotelId == 0) { // Mengecek kondisi tertentu.
                          ScaffoldMessenger.of(context).showSnackBar( // Penjelasan baris kode.
                            const SnackBar( // Mendeklarasikan nilai atau constructor konstan.
                              content: Text( // Menampilkan teks pada UI.
                                'Hotel data is incomplete. Please reopen this room from hotel detail.', // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ); // Menutup blok kode.
                          return; // Penjelasan baris kode.
                        } // Menutup blok kode.

                        Navigator.push( // Mengatur navigasi halaman.
                          context, // Penjelasan baris kode.
                          MaterialPageRoute( // Penjelasan baris kode.
                            builder: (_) => BookingPage( // Mengolah data booking.
                              hotelId: hotelId, // Penjelasan baris kode.
                              initialRoomTypeId: _parseInt( // Penjelasan baris kode.
                                widget.roomData['room_type_id'], // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                              initialGuestTotal: _parseInt( // Penjelasan baris kode.
                                widget.roomData['capacity'], // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                        ); // Menutup blok kode.
                      }, // Menutup blok kode.
                      style: ElevatedButton.styleFrom( // Penjelasan baris kode.
                        backgroundColor: primaryBlue, // Penjelasan baris kode.
                        shape: RoundedRectangleBorder( // Penjelasan baris kode.
                          borderRadius: BorderRadius.circular(12), // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                        elevation: 0, // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      child: const Text( // Menampilkan teks pada UI.
                        'Book Now', // Penjelasan baris kode.
                        style: TextStyle( // Penjelasan baris kode.
                          fontSize: 16, // Penjelasan baris kode.
                          fontWeight: FontWeight.w700, // Penjelasan baris kode.
                          color: Colors.white, // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                const SizedBox(height: 24), // Mendeklarasikan nilai atau constructor konstan.
              ], // Menutup blok kode.
            ), // Penjelasan baris kode.
          ), // Penjelasan baris kode.
        ], // Menutup blok kode.
      ), // Penjelasan baris kode.
      bottomNavigationBar: _buildBottomNav(), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  Widget _buildSliverAppBar() { // Membuat widget tampilan.
    return SliverAppBar( // Mengembalikan nilai dari fungsi.
      expandedHeight: 260, // Penjelasan baris kode.
      pinned: true, // Penjelasan baris kode.
      backgroundColor: primaryBlue, // Penjelasan baris kode.
      leading: GestureDetector( // Penjelasan baris kode.
        onTap: () => Navigator.pop(context), // Mengatur navigasi halaman.
        child: Container( // Penjelasan baris kode.
          margin: const EdgeInsets.all(8), // Penjelasan baris kode.
          decoration: BoxDecoration( // Penjelasan baris kode.
            color: Colors.white.withValues(alpha: 0.9), // Penjelasan baris kode.
            shape: BoxShape.circle, // Penjelasan baris kode.
          ), // Penjelasan baris kode.
          child: const Icon(Icons.arrow_back, color: textDark, size: 20), // Menampilkan ikon pada UI.
        ), // Penjelasan baris kode.
      ), // Penjelasan baris kode.
      title: const Text( // Menampilkan teks pada UI.
        'Detail', // Penjelasan baris kode.
        style: TextStyle( // Penjelasan baris kode.
          color: Colors.white, // Penjelasan baris kode.
          fontWeight: FontWeight.w700, // Penjelasan baris kode.
          fontSize: 16, // Penjelasan baris kode.
        ), // Penjelasan baris kode.
      ), // Penjelasan baris kode.
      centerTitle: true, // Penjelasan baris kode.
      actions: [ // Penjelasan baris kode.
        Container( // Penjelasan baris kode.
          margin: const EdgeInsets.all(8), // Penjelasan baris kode.
          decoration: BoxDecoration( // Penjelasan baris kode.
            color: Colors.white.withValues(alpha: 0.9), // Penjelasan baris kode.
            shape: BoxShape.circle, // Penjelasan baris kode.
          ), // Penjelasan baris kode.
          child: const Icon(Icons.more_vert, color: textDark, size: 20), // Menampilkan ikon pada UI.
        ), // Penjelasan baris kode.
      ], // Menutup blok kode.
      flexibleSpace: FlexibleSpaceBar( // Penjelasan baris kode.
        background: _roomImages.isEmpty // Penjelasan baris kode.
            ? Container( // Penjelasan baris kode.
                color: Colors.grey[300], // Penjelasan baris kode.
                child: const Icon(Icons.hotel, size: 80, color: Colors.grey), // Menampilkan ikon pada UI.
              ) // Menutup blok kode.
            : Stack( // Penjelasan baris kode.
                children: [ // Penjelasan baris kode.
                  PageView.builder( // Penjelasan baris kode.
                    controller: _pageController, // Penjelasan baris kode.
                    itemCount: _roomImages.length, // Penjelasan baris kode.
                    onPageChanged: (i) =>
                        setState(() => _currentImageIndex = i), // Memperbarui state tampilan.
                    itemBuilder: (_, i) => Padding( // Penjelasan baris kode.
                      padding: EdgeInsets.only( // Penjelasan baris kode.
                        right: i < _roomImages.length - 1 ? 8 : 0, // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      child: Image.network( // Penjelasan baris kode.
                        _roomImages[i], // Penjelasan baris kode.
                        fit: BoxFit.cover, // Penjelasan baris kode.
                        errorBuilder: (_, _, _) => Container( // Penjelasan baris kode.
                          color: Colors.grey[300], // Penjelasan baris kode.
                          child: const Icon( // Menampilkan ikon pada UI.
                            Icons.hotel, // Penjelasan baris kode.
                            size: 80, // Penjelasan baris kode.
                            color: Colors.grey, // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  if (_roomImages.length > 1) // Mengecek kondisi tertentu.
                    Positioned( // Penjelasan baris kode.
                      bottom: 12, // Penjelasan baris kode.
                      left: 0, // Penjelasan baris kode.
                      right: 0, // Penjelasan baris kode.
                      child: Row( // Penjelasan baris kode.
                        mainAxisAlignment: MainAxisAlignment.center, // Penjelasan baris kode.
                        children: List.generate( // Penjelasan baris kode.
                          _roomImages.length, // Penjelasan baris kode.
                          (i) => Container( // Penjelasan baris kode.
                            margin: const EdgeInsets.symmetric(horizontal: 3), // Penjelasan baris kode.
                            width: _currentImageIndex == i ? 16 : 6, // Penjelasan baris kode.
                            height: 6, // Penjelasan baris kode.
                            decoration: BoxDecoration( // Penjelasan baris kode.
                              color: _currentImageIndex == i // Penjelasan baris kode.
                                  ? Colors.white // Penjelasan baris kode.
                                  : Colors.white.withValues(alpha: 0.5), // Penjelasan baris kode.
                              borderRadius: BorderRadius.circular(3), // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                ], // Menutup blok kode.
              ), // Penjelasan baris kode.
      ), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  Widget _buildBottomNav() { // Membuat widget tampilan.
    return SleepioBottomNavigationBar( // Mengembalikan nilai dari fungsi.
      currentIndex: 0, // Penjelasan baris kode.
      onTap: (index) => openSleepioTab(context, index), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.
} // Menutup blok kode.

