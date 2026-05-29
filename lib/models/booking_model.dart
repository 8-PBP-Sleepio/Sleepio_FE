// lib/models/booking_model.dart
import 'addon_model.dart';

class BookingModel {
  final int id;
  final String bookingCode;
  final int userId;
  final int roomId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int totalNight;
  final int guestTotal;
  final int subtotal;
  final int adminFee;
  final int totalPrice;
  final String status; // pending/paid/completed/cancelled
  final String? qrCode;
  final String? pdfReceipt;
  final List<BookingAddonModel> addons;

  BookingModel({
    required this.id,
    required this.bookingCode,
    required this.userId,
    required this.roomId,
    required this.checkIn,
    required this.checkOut,
    required this.totalNight,
    required this.guestTotal,
    required this.subtotal,
    required this.adminFee,
    required this.totalPrice,
    required this.status,
    this.qrCode,
    this.pdfReceipt,
    this.addons = const [],
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
    id: json["id"],
    bookingCode: json["booking_code"],
    userId: json["user_id"],
    roomId: json["room_id"],
    checkIn: DateTime.parse(json["check_in"]),
    checkOut: DateTime.parse(json["check_out"]),
    totalNight: json["total_night"],
    guestTotal: json["guest_total"],
    subtotal: json["subtotal"],
    adminFee: json["admin_fee"],
    totalPrice: json["total_price"],
    status: json["status"],
    qrCode: json["qr_code"],
    pdfReceipt: json["pdf_receipt"],
    addons: json["addons"] != null
        ? (json["addons"] as List)
              .map((e) => BookingAddonModel.fromJson(e))
              .toList()
        : [],
  );
}

class BookingAddonModel {
  final int id;
  final int bookingId;
  final int addonId;
  final int quantity;
  final int subtotal;
  final String? addonName;

  BookingAddonModel({
    required this.id,
    required this.bookingId,
    required this.addonId,
    required this.quantity,
    required this.subtotal,
    this.addonName,
  });

  factory BookingAddonModel.fromJson(Map<String, dynamic> json) =>
      BookingAddonModel(
        id: json["id"],
        bookingId: json["booking_id"],
        addonId: json["addon_id"],
        quantity: json["qty"],
        subtotal: json["subtotal"],
        addonName: json["addon_name"],
      );
}
