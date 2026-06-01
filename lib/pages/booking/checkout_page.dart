import 'package:flutter/material.dart';
import '../../widgets/booking_summary.dart';
import '../../widgets/payment_method_tile.dart';
import 'payment_success_page.dart';
import 'bank_transfer_page.dart';
import 'qris_payment_page.dart';
import 'package:flutter/material.dart';
import '../../models/addon_model.dart';

class CheckoutPage extends StatefulWidget {
  final String bookingCode;
  final String roomName;
  final int nights;
  final int roomPrice;
  final int addonPrice;
  final int totalPrice;
  final DateTime checkIn;
  final DateTime checkOut;
  final String hotelName;
  final String hotelAddress;
  final List<AddonModel> selectedAddons;

  const CheckoutPage({
    super.key,
    required this.bookingCode,
    required this.roomName,
    required this.nights,
    required this.roomPrice,
    required this.addonPrice,
    required this.totalPrice,
    required this.checkIn,
    required this.checkOut,
    required this.hotelName,
    required this.hotelAddress,
    required this.selectedAddons,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color primaryBlue = Color(0xff4054B2);

  String selectedPayment = "";

  void showConfirmDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Confirm Payment?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: Color(0xffB9F07E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);

                      // 🔥 HITUNG ULANG TOTAL DENGAN ADMIN FEE (2%)
                      final adminFee = (widget.totalPrice * 0.02).round();
                      final grandTotal = widget.totalPrice + adminFee;

                      if (selectedPayment == "QRIS") {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QRISPaymentPage(
                              totalPrice: grandTotal, // ← PAKAI grandTotal
                              hotelName: widget.hotelName,
                              roomName: widget.roomName,
                              nights: widget.nights,
                              checkIn: widget.checkIn,
                              checkOut: widget.checkOut,
                              selectedAddons: widget.selectedAddons,
                            ),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BankTransferPage(
                              totalPrice: grandTotal, // ← PAKAI grandTotal
                              nights: widget.nights,
                              roomName: widget.roomName,
                              hotelName: widget.hotelName,
                              checkIn: widget.checkIn,
                              checkOut: widget.checkOut,
                              selectedAddons: widget.selectedAddons,
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      "Confirm",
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text(
          "Booking",

          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),

        centerTitle: true,

        backgroundColor: Colors.white,

        elevation: 0,
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // Di CheckoutPage, ganti bagian Row hotel:
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 72,
                          height: 72,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.hotel, size: 36),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.hotelName, // ← PAKAI DARI PARAMETER
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.hotelAddress, // ← PAKAI DARI PARAMETER
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  BookingSummary(
                    roomName: widget.roomName,
                    nights: widget.nights,
                    roomPrice: widget.roomPrice,
                    addonPrice: widget.addonPrice,
                    totalPrice: widget.totalPrice,
                    checkIn: widget.checkIn,
                    checkOut: widget.checkOut,
                    selectedAddons: widget.selectedAddons,
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Bank Transfer",

                    style: TextStyle(
                      color: primaryBlue,

                      fontWeight: FontWeight.bold,

                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 14),

                  PaymentMethodTile(
                    title: "Bank Central Asia (BCA)",

                    isSelected: selectedPayment == "BCA",

                    onTap: () {
                      setState(() {
                        selectedPayment = "BCA";
                      });
                    },
                  ),

                  PaymentMethodTile(
                    title: "Bank Rakyat Indonesia (BRI)",

                    isSelected: selectedPayment == "BRI",

                    onTap: () {
                      setState(() {
                        selectedPayment = "BRI";
                      });
                    },
                  ),

                  PaymentMethodTile(
                    title: "Bank Negara Indonesia (BNI)",

                    isSelected: selectedPayment == "BNI",

                    onTap: () {
                      setState(() {
                        selectedPayment = "BNI";
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "QRIS",

                    style: TextStyle(
                      color: primaryBlue,

                      fontWeight: FontWeight.bold,

                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 14),

                  PaymentMethodTile(
                    title: "QRIS",

                    isSelected: selectedPayment == "QRIS",

                    onTap: () {
                      setState(() {
                        selectedPayment = "QRIS";
                      });
                    },
                  ),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: Colors.white,

              boxShadow: [
                BoxShadow(
                  blurRadius: 10,

                  color: Colors.black.withOpacity(0.05),
                ),
              ],
            ),

            child: SizedBox(
              width: double.infinity,
              height: 58,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),

                onPressed: () {
                  if (selectedPayment.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please select a payment method."),
                      ),
                    );

                    return;
                  }

                  // MUNCULKAN POPUP
                  showConfirmDialog();
                },

                child: const Text(
                  "Payment",

                  style: TextStyle(
                    color: Colors.white,

                    fontWeight: FontWeight.bold,

                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
