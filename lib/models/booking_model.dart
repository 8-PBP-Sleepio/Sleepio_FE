class BookingModel {
  final String hotelName;
  final String roomName;
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final int roomPrice;
  final int addonPrice;
  final int totalPrice;

  BookingModel({
    required this.hotelName,
    required this.roomName,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.roomPrice,
    required this.addonPrice,
    required this.totalPrice,
  });
}
