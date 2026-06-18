import 'package:flutter/material.dart';
import '../../widgets/booking_summary.dart';
import '../../widgets/payment_method_tile.dart';
import 'bank_transfer_page.dart';
import 'qris_payment_page.dart';
import '../../models/addon_model.dart';
import '../../client/payment_client.dart';
import '../../widgets/inline_error_box.dart';
import '../../utils/error_message_utils.dart';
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
  final String? hotelThumbnail;
  final List<AddonModel> selectedAddons;
  final String? receiptDataUrl;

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
    this.hotelThumbnail,
    required this.selectedAddons,
    this.receiptDataUrl,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color primaryBlue = Color(0xff4054B2);
  String selectedPayment = "";
  bool isProcessing = false;
  String? paymentError;

  Widget _hotelImageFallback() {
    return Container(
      width: 72,
      height: 72,
      color: Colors.grey.shade300,
      child: const Icon(Icons.hotel, size: 36),
    );
  }

  Future<void> _processPayment() async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
      paymentError = null;
    });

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
                receiptDataUrl: widget.receiptDataUrl,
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
                receiptDataUrl: widget.receiptDataUrl,
              ),
            ),
          );
        }
      } else {
        setState(() {
          paymentError = _messageFromPayload(data, fallback: "Payment failed");
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        paymentError = _cleanErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  String _messageFromPayload(dynamic payload, {required String fallback}) {
    if (payload is Map<String, dynamic>) {
      final message = payload['message']?.toString();
      if (message != null && message.isNotEmpty) {
        return toEnglishMessage(message, fallback: fallback);
      }

      final errors = payload['errors'];
      final firstError = firstValidationMessage(errors);
      if (firstError != null) return firstError;
    }

    return fallback;
  }

  String _cleanErrorMessage(Object error) {
    final text = error.toString().replaceFirst('Exception: ', '');
    if (text.trim().startsWith('{')) {
      try {
        return _messageFromPayload(
          json.decode(text),
          fallback: "Payment failed. Please try again.",
        );
      } catch (_) {
        return "Payment failed. Please try again.";
      }
    }

    return toEnglishMessage(text, fallback: "Payment failed. Please try again.");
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
                        child:
                            widget.hotelThumbnail != null &&
                                widget.hotelThumbnail!.isNotEmpty
                            ? Image.network(
                                widget.hotelThumbnail!,
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                                errorBuilder: (context, _, _) =>
                                    _hotelImageFallback(),
                              )
                            : _hotelImageFallback(),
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
                    onTap: () => setState(() {
                      selectedPayment = "BCA";
                      paymentError = null;
                    }),
                  ),
                  PaymentMethodTile(
                    title: "Bank Rakyat Indonesia (BRI)",
                    isSelected: selectedPayment == "BRI",
                    onTap: () => setState(() {
                      selectedPayment = "BRI";
                      paymentError = null;
                    }),
                  ),
                  PaymentMethodTile(
                    title: "Bank Negara Indonesia (BNI)",
                    isSelected: selectedPayment == "BNI",
                    onTap: () => setState(() {
                      selectedPayment = "BNI";
                      paymentError = null;
                    }),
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
                    onTap: () => setState(() {
                      selectedPayment = "QRIS";
                      paymentError = null;
                    }),
                  ),
                  if (paymentError != null) ...[
                    const SizedBox(height: 12),
                    InlineErrorBox(message: paymentError!),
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
                onPressed: () {
                  if (selectedPayment.isEmpty) {
                    setState(() {
                      paymentError = "Please select a payment method.";
                    });
                    return;
                  }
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
