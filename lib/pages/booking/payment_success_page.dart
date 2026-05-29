import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import 'qr_page.dart';

class PaymentSuccessPage extends StatelessWidget {
  final String bookingCode;
  final int totalPrice;

  final String hotelName;
  final String roomName;
  final int nights;
  final DateTime checkIn;
  final DateTime checkOut;

  const PaymentSuccessPage({
    super.key,
    required this.bookingCode,
    required this.totalPrice,
    required this.hotelName,
    required this.roomName,
    required this.nights,
    required this.checkIn,
    required this.checkOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),

      appBar: AppBar(
        title: const Text(
          "Payment Success",
          style: TextStyle(color: Colors.black),
        ),

        centerTitle: true,

        backgroundColor: Colors.white,

        elevation: 0,
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const Icon(Icons.check_circle, size: 72, color: Colors.green),

              const SizedBox(height: 14),

              const Text(
                "Payment Completed",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text("Booking Code: $bookingCode"),

              const SizedBox(height: 4),

              Text("Total: Rp $totalPrice"),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 44,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),

                  onPressed: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(
                        builder: (_) => QrPage(
                          bookingCode: bookingCode,
                          hotelName: hotelName,
                          checkIn: checkIn,
                          checkOut: checkOut,
                        ),
                      ),
                    );
                  },

                  child: const Text(
                    "Show QR Code",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
