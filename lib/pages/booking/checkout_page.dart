import 'package:flutter/material.dart';
import '../../widgets/booking_summary.dart';
import '../../widgets/payment_method_tile.dart';
import 'bank_transfer_page.dart';
import 'qris_payment_page.dart';
import '../../models/addon_model.dart';
import '../../client/payment_client.dart';
import 'dart:convert';

class CheckoutPage extends StatefulWidget {
  final int bookingId;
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
    required this.bookingId,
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
  static const Color errorRed = Color(0xFFFF5C5C);
  static const Color errorBg = Color(0xFFFFDCDC);
  static const Color errorText = Color(0xFFFF3B3B);

  String selectedPayment = "";
  bool isProcessing = false;
  String? paymentMethodError; // Error untuk metode pembayaran

  // Error Message Box Widget (sama seperti di LoginPage)
  Widget _errorMessageBox(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: errorBg,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: errorRed, size: 15),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: errorText,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment() async {
    if (isProcessing) return;

    setState(() => isProcessing = true);

    final adminFee = (widget.totalPrice * 0.02).round();
    final grandTotal = widget.totalPrice + adminFee;

    try {
      final response = await PaymentClient.create(
        bookingId: widget.bookingId,
        paymentMethod: selectedPayment,
        paymentStatus: 'success',
      );

      if (!mounted) return;

      final data = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (selectedPayment == "QRIS") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => QRISPaymentPage(
                bookingCode: widget.bookingCode,
                totalPrice: grandTotal,
                roomPrice: widget.roomPrice,
                addonPrice: widget.addonPrice,
                adminFee: adminFee,
                hotelName: widget.hotelName,
                hotelAddress: widget.hotelAddress,
                roomName: widget.roomName,
                nights: widget.nights,
                checkIn: widget.checkIn,
                checkOut: widget.checkOut,
                selectedAddons: widget.selectedAddons,
                paymentMethod: selectedPayment,
              ),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => BankTransferPage(
                bookingCode: widget.bookingCode,
                totalPrice: grandTotal,
                roomPrice: widget.roomPrice,
                addonPrice: widget.addonPrice,
                adminFee: adminFee,
                nights: widget.nights,
                roomName: widget.roomName,
                hotelName: widget.hotelName,
                hotelAddress: widget.hotelAddress,
                checkIn: widget.checkIn,
                checkOut: widget.checkOut,
                selectedAddons: widget.selectedAddons,
                paymentMethod: selectedPayment,
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? "Payment failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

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
                      _processPayment();
                    },
                    child: isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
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

  void _handlePayment() {
    // Reset error
    setState(() {
      paymentMethodError = null;
    });

    // Validasi pemilihan metode pembayaran
    if (selectedPayment.isEmpty) {
      setState(() {
        paymentMethodError = "Please select a payment method.";
      });
      return;
    }

    showConfirmDialog();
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
                              widget.hotelName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.hotelAddress,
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
                        paymentMethodError = null; // Reset error saat pilih
                      });
                    },
                  ),
                  PaymentMethodTile(
                    title: "Bank Rakyat Indonesia (BRI)",
                    isSelected: selectedPayment == "BRI",
                    onTap: () {
                      setState(() {
                        selectedPayment = "BRI";
                        paymentMethodError = null;
                      });
                    },
                  ),
                  PaymentMethodTile(
                    title: "Bank Negara Indonesia (BNI)",
                    isSelected: selectedPayment == "BNI",
                    onTap: () {
                      setState(() {
                        selectedPayment = "BNI";
                        paymentMethodError = null;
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
                        paymentMethodError = null;
                      });
                    },
                  ),

                  // Error Message (kotak merah)
                  if (paymentMethodError != null) ...[
                    const SizedBox(height: 16),
                    _errorMessageBox(paymentMethodError!),
                  ],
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
                  color: Colors.black.withValues(alpha: 0.05),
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
                onPressed: isProcessing ? null : _handlePayment,
                child: isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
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
