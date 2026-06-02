import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/addon_model.dart';
import '../theme/app_colors.dart';

class BookingSummary extends StatelessWidget {
  final String roomName;
  final int nights;
  final int roomPrice;
  final int addonPrice;
  final int totalPrice;

  final DateTime checkIn;
  final DateTime checkOut;
  final List<AddonModel> selectedAddons;

  const BookingSummary({
    super.key,
    required this.roomName,
    required this.nights,
    required this.roomPrice,
    required this.addonPrice,
    required this.totalPrice,
    required this.checkIn,
    required this.checkOut,
    required this.selectedAddons,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final int adminFee = (totalPrice * 0.02).round();
    final int grandTotal = totalPrice + adminFee;

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(8),

        border: Border.all(color: Colors.grey.shade300),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // TITLE
          const Text(
            "Your Booking",
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 12),

          // DATES
          _bookingRow(
            icon: Icons.calendar_month_outlined,
            label: "Dates",
            value:
                "${DateFormat('dd MMM').format(checkIn)} - ${DateFormat('dd MMM yyyy').format(checkOut)}",
          ),

          // ROOM
          _bookingRow(
            icon: Icons.bed_outlined,
            label: "Room Type",
            value: roomName,
          ),

          // ADDON
          // _bookingRow(
          //   icon: Icons.add_circle_outline,
          //   label: "Add-on",
          //   value: selectedAddons.isEmpty
          //       ? "-"
          //       : "${selectedAddons.first.title} x${selectedAddons.first.qty}",
          // ),
          if (addonPrice > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Icon(
                    Icons.add_circle_outline,
                    size: 18,
                    color: Colors.grey.shade600,
                  ),

                  const SizedBox(width: 10),

                  const Expanded(
                    child: Text("Add-on", style: TextStyle(fontSize: 13)),
                  ),

                  Expanded(
                    flex: 2,

                    child: selectedAddons.isEmpty
                        ? const Text("-", textAlign: TextAlign.right)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.end,

                            children: selectedAddons.map((addon) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),

                                child: Text(
                                  "${addon.title} x${addon.qty}",
                                  textAlign: TextAlign.right,

                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 6),

          // PHONE
          _bookingRow(
            icon: Icons.phone_outlined,
            label: "Phone",
            value: "082345869314",
          ),

          const SizedBox(height: 14),

          // PRICE DETAILS
          const Text(
            "Price Details",
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 12),

          _priceRow("Room Price", currency.format(roomPrice)),

          const SizedBox(height: 8),

          _priceRow("Add-ons", currency.format(addonPrice)),

          const SizedBox(height: 8),

          _priceRow("Subtotal", currency.format(totalPrice)),

          const SizedBox(height: 8),

          _priceRow("Admin Fee", currency.format(adminFee)),

          const SizedBox(height: 8),

          _priceRow("Total Price", currency.format(grandTotal), isBold: true),
        ],
      ),
    );
  }

  Widget _bookingRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),

          const SizedBox(width: 10),

          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),

          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,

      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),

        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
