import 'dart:async';
import 'package:flutter/material.dart';

import 'payment_success_page.dart';
import '../../models/addon_model.dart';
import '../../theme/app_colors.dart';
import 'package:intl/intl.dart';

class QRISPaymentPage extends StatefulWidget {
  final String bookingCode;
  final int totalPrice;
  final int roomPrice;
  final int addonPrice;
  final int adminFee;
  final String hotelName;
  final String hotelAddress;
  final String roomName;
  final int nights;
  final DateTime checkIn;
  final DateTime checkOut;
  final List<AddonModel> selectedAddons;
  final String paymentMethod;

  const QRISPaymentPage({
    super.key,
    required this.bookingCode,
    required this.totalPrice,
    required this.roomPrice,
    required this.addonPrice,
    required this.adminFee,
    required this.hotelName,
    required this.hotelAddress,
    required this.roomName,
    required this.nights,
    required this.checkIn,
    required this.checkOut,
    required this.selectedAddons,
    required this.paymentMethod,
  });

  @override
  State<QRISPaymentPage> createState() => _QRISPaymentPageState();
}

class _QRISPaymentPageState extends State<QRISPaymentPage> {
  int seconds = 10;

  Timer? timer;

  late final NumberFormat currencyFormatter;

  @override
  void initState() {
    super.initState();
    currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    startTimer();
  }

  String _formatCurrency(int amount) {
    return currencyFormatter.format(amount);
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (seconds == 0) {
        timer.cancel();

        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (_) => PaymentSuccessPage(
              bookingCode: widget.bookingCode,
              totalPrice: widget.totalPrice,
              roomPrice: widget.roomPrice,
              addonPrice: widget.addonPrice,
              adminFee: widget.adminFee,
              hotelName: widget.hotelName,
              hotelAddress: widget.hotelAddress,
              roomName: widget.roomName,
              nights: widget.nights,
              checkIn: widget.checkIn,
              checkOut: widget.checkOut,
              selectedAddons: widget.selectedAddons,
              paymentMethod: widget.paymentMethod,
            ),
          ),
        );
      } else {
        setState(() {
          seconds--;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 14),

              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),

                  decoration: BoxDecoration(
                    color: const Color(0xffFDE7E3),

                    borderRadius: BorderRadius.circular(8),
                  ),

                  child: Text(
                    "Complete within 00:${seconds.toString().padLeft(2, '0')}",

                    style: const TextStyle(
                      color: Colors.red,

                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Center(
                child: Text(
                  "Payment time limit to secure your reservation.",

                  style: TextStyle(color: Colors.grey),
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(8),

                    border: Border.all(color: Colors.grey.shade300),
                  ),

                  child: Column(
                    children: [
                      Container(
                        width: 176,
                        height: 176,

                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,

                          borderRadius: BorderRadius.circular(8),
                        ),

                        child: const Icon(Icons.qr_code_2, size: 140),
                      ),

                      const SizedBox(height: 16),

                      Container(
                        width: double.infinity,

                        padding: const EdgeInsets.all(14),

                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,

                          borderRadius: BorderRadius.circular(8),
                        ),

                        child: Column(
                          children: [
                            const Text("Total Payment"),

                            const SizedBox(height: 7),

                            Text(
                              _formatCurrency(widget.totalPrice),

                              style: const TextStyle(
                                fontSize: 16,

                                color: AppColors.primary,

                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      Container(
                        width: double.infinity,
                        height: 48,

                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,

                          borderRadius: BorderRadius.circular(8),
                        ),

                        child: const Center(
                          child: Text(
                            "Save QR",

                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
