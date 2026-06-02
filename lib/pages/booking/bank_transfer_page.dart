import 'dart:async';
import 'package:flutter/material.dart';

import 'payment_success_page.dart';
import '../../models/addon_model.dart';
import '../../theme/app_colors.dart';
import 'package:intl/intl.dart';

class BankTransferPage extends StatefulWidget {
  final String bookingCode;
  final int totalPrice;
  final int roomPrice;
  final int addonPrice;
  final int adminFee;
  final int nights;
  final String roomName;
  final String hotelName;
  final String hotelAddress;
  final DateTime checkIn;
  final DateTime checkOut;
  final List<AddonModel> selectedAddons;
  final String paymentMethod;

  const BankTransferPage({
    super.key,
    required this.bookingCode,
    required this.totalPrice,
    required this.roomPrice,
    required this.addonPrice,
    required this.adminFee,
    required this.nights,
    required this.roomName,
    required this.hotelName,
    required this.hotelAddress,
    required this.checkIn,
    required this.checkOut,
    required this.selectedAddons,
    required this.paymentMethod,
  });

  @override
  State<BankTransferPage> createState() => _BankTransferPageState();
}

class _BankTransferPageState extends State<BankTransferPage> {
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
              hotelName: widget.hotelName, // ← PAKAI DARI PARAMETER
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
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const SizedBox(height: 14),

              // STATUS
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffF5E2D2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time, size: 16, color: Color(0xff3B2414)),
                    SizedBox(width: 6),
                    Text(
                      "AWAITING PAYMENT",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xff3B2414),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                "Payment deadline expires in",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                "00:${seconds.toString().padLeft(2, '0')}",
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 26),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            "https://images.unsplash.com/photo-1566073771259-6a8506099945",
                            width: 62,
                            height: 62,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "PESANAN ANDA",
                                style: TextStyle(
                                  fontSize: 10,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 7),
                              // 🔥 PAKAI HOTEL NAME DARI PARAMETER
                              Text(
                                widget.hotelName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${1} Room • ${widget.nights} Night • ${widget.roomName}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                "City View",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffF4F4F4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Payment",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            _formatCurrency(widget.totalPrice),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "PAYMENT DETAILS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Bank",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.paymentMethod,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _formatCurrency(widget.totalPrice),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Divider(color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text(
                      "Virtual Account Number",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            "881234567890",
                            style: TextStyle(
                              fontSize: 15,
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.copy),
                          label: const Text("Copy"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "Transfer Steps",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 12),
                          Text("1. Login to m-BCA app"),
                          SizedBox(height: 7),
                          Text("2. Select m-Transfer menu"),
                          SizedBox(height: 7),
                          Text("3. Select BCA Virtual Account"),
                          SizedBox(height: 7),
                          Text("4. Enter Virtual Account Number"),
                          SizedBox(height: 7),
                          Text("5. Complete transaction"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
