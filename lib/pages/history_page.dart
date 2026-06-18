import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../client/api_config.dart';
import '../client/booking_client.dart';
import '../client/hotel_client.dart';
import '../client/review_interaction_client.dart';
import '../client/room_client.dart';
import '../models/addon_model.dart';
import '../models/hotel_model.dart';
import '../models/room_model.dart';
import '../services/auth_service.dart';
import '../services/receipt_pdf_service.dart';
import '../utils/booking_status_utils.dart';
import '../utils/error_message_utils.dart';
import 'booking/qr_page.dart';
import 'booking/receipt_pdf_preview_page.dart';
import 'review/add_review_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, this.initialTab = 1});

  final int initialTab;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const Color buttonBlue = Color(0xFF315DBB);
  late Future<List<_BookingHistoryItem>> _historyFuture;
  final Set<int> _cancellingBookingIds = <int>{};
  final Set<int> _deletingReviewIds = <int>{};
  final Set<String> _removingAddonKeys = <String>{};

  @override
  void initState() {
    super.initState();
    _historyFuture = _fetchBookings();
  }

  Future<void> _refreshHistory() async {
    setState(() {
      _historyFuture = _fetchBookings();
    });

    await _historyFuture;
  }

  Future<void> _confirmCancelBooking(_BookingHistoryItem item) async {
    final message = item.wasPaid
        ? 'This booking will be canceled. Your payment will be refunded.'
        : 'This booking will be canceled.';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancel Booking?'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Cancel Booking'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _cancelBooking(item);
    }
  }

  Future<void> _cancelBooking(_BookingHistoryItem item) async {
    if (_cancellingBookingIds.contains(item.id)) return;

    setState(() {
      _cancellingBookingIds.add(item.id);
    });

    try {
      final response = await BookingClient.cancel(bookingId: item.id);
      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await _refreshHistory();
        if (!mounted) return;

        _showSuccessMessage(
          item.wasPaid
              ? 'Booking canceled. Your payment will be refunded.'
              : 'Booking canceled.',
        );
      } else {
        _showErrorMessage(_messageFromResponse(response));
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorMessage(toEnglishMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          _cancellingBookingIds.remove(item.id);
        });
      }
    }
  }

  Future<void> _confirmDeleteReview(_BookingHistoryItem item) async {
    final review = item.review;
    if (review == null || review.id == 0) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Review?'),
          content: const Text('Deleted reviews cannot be restored.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _deleteReview(item);
    }
  }

  Future<void> _deleteReview(_BookingHistoryItem item) async {
    final review = item.review;
    if (review == null ||
        review.id == 0 ||
        _deletingReviewIds.contains(review.id)) {
      return;
    }

    setState(() {
      _deletingReviewIds.add(review.id);
    });

    try {
      await ReviewInteractionClient.deleteReview(review.id);
      if (!mounted) return;

      await _refreshHistory();
      if (!mounted) return;

      _showSuccessMessage('Review deleted successfully.');
    } catch (e) {
      if (!mounted) return;
      _showErrorMessage(toEnglishMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          _deletingReviewIds.remove(review.id);
        });
      }
    }
  }

  Future<void> _confirmRemoveAddon(
    _BookingHistoryItem item,
    AddonModel addon,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remove Add-on?'),
          content: Text(
            '${addon.title} will be removed from this booking. The add-on fee will be refunded.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _removeBookingAddon(item, addon);
    }
  }

  Future<void> _removeBookingAddon(
    _BookingHistoryItem item,
    AddonModel addon,
  ) async {
    final key = _addonLoadingKey(item.id, addon.id);
    if (_removingAddonKeys.contains(key)) return;

    setState(() {
      _removingAddonKeys.add(key);
    });

    try {
      final response = await BookingClient.removeAddon(
        bookingId: item.id,
        addonId: addon.id,
      );
      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await _refreshHistory();
        if (!mounted) return;

        _showSuccessMessage(
          'Add-on removed successfully. The add-on fee will be refunded.',
        );
      } else {
        _showErrorMessage(_messageFromResponse(response));
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorMessage(toEnglishMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          _removingAddonKeys.remove(key);
        });
      }
    }
  }

  String _addonLoadingKey(int bookingId, int addonId) {
    return '$bookingId:$addonId';
  }

  void _showSuccessMessage(String message) {
    _showStatusMessage(
      message,
      backgroundColor: const Color(0xFFDDF8E9),
      foregroundColor: const Color(0xFF179B56),
      icon: Icons.check_circle,
    );
  }

  void _showErrorMessage(String message) {
    _showStatusMessage(
      message,
      backgroundColor: const Color(0xFFFFDCDC),
      foregroundColor: const Color(0xFFFF3B3B),
      icon: Icons.error,
    );
  }

  void _showStatusMessage(
    String message, {
    required Color backgroundColor,
    required Color foregroundColor,
    required IconData icon,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          behavior: SnackBarBehavior.floating,
          content: _StatusMessageBox(
            message: message,
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            icon: icon,
          ),
        ),
      );
  }

  Future<List<_BookingHistoryItem>> _fetchBookings() async {
    await _refreshProfileForReceipt();

    final response = await http
        .get(ApiConfig.uri('my-bookings'), headers: AuthService.authHeaders)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_messageFromResponse(response));
    }

    final decoded = _decodeBody(response.body);
    final bookings = _readDataList(decoded['data']);
    final items = <_BookingHistoryItem>[];
    final hotelCache = <int, HotelModel?>{};
    final roomCache = <int, RoomModel>{};

    for (final item in bookings) {
      final booking = _asMap(item);
      if (booking == null) continue;

      final embeddedHotel = _extractEmbeddedHotel(booking);
      HotelModel? hotel;
      if (embeddedHotel != null) {
        hotel = HotelModel.fromJson(embeddedHotel);
      } else {
        final hotelId = await _resolveHotelId(booking, roomCache);
        if (hotelId != 0) {
          hotel = hotelCache.containsKey(hotelId)
              ? hotelCache[hotelId]
              : await HotelClient.getHotel(hotelId);
          hotelCache[hotelId] = hotel;
        }
      }

      if (hotel == null) continue;

      items.add(_BookingHistoryItem.fromBooking(booking, hotel));
    }

    items.removeWhere((item) => !item.shouldShowInHistory);

    items.sort((a, b) {
      final aDate =
          a.createdAt ?? a.checkIn ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          b.createdAt ?? b.checkIn ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return items;
  }

  Future<void> _refreshProfileForReceipt() async {
    if (AuthService.currentSession == null) return;

    try {
      await AuthService.fetchProfile();
    } catch (_) {
      // Keep booking history usable when the profile endpoint is unavailable.
    }
  }

  Future<int> _resolveHotelId(
    Map<String, dynamic> booking,
    Map<int, RoomModel> roomCache,
  ) async {
    final directHotelId = _parseInt(booking['hotel_id']);
    if (directHotelId != 0) return directHotelId;

    final room = _asMap(booking['room']);
    final roomHotelId = _parseInt(room?['hotel_id']);
    if (roomHotelId != 0) return roomHotelId;

    final nestedHotel = _asMap(room?['hotel']);
    final nestedHotelId = _parseInt(nestedHotel?['id']);
    if (nestedHotelId != 0) return nestedHotelId;

    final roomType = _asMap(room?['room_type']);
    final roomTypeHotel = _asMap(roomType?['hotel']);
    final roomTypeHotelId = _parseInt(roomTypeHotel?['id']);
    if (roomTypeHotelId != 0) return roomTypeHotelId;

    final roomId = _parseInt(booking['room_id']);
    if (roomId == 0) return 0;

    try {
      final roomData = roomCache.containsKey(roomId)
          ? roomCache[roomId]!
          : await RoomClient.getRoom(roomId);
      roomCache[roomId] = roomData;
      return roomData.hotelId;
    } catch (_) {
      return 0;
    }
  }

  Map<String, dynamic>? _extractEmbeddedHotel(Map<String, dynamic> booking) {
    final directHotel = _asMap(booking['hotel']);
    if (directHotel != null) return directHotel;

    final room = _asMap(booking['room']);
    final roomHotel = _asMap(room?['hotel']);
    if (roomHotel != null) return roomHotel;

    final roomType = _asMap(room?['room_type']);
    return _asMap(roomType?['hotel']);
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) return <String, dynamic>{};

    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  List<dynamic> _readDataList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>;
    }

    return const [];
  }

  Map<String, dynamic>? _asMap(dynamic value) {
    return value is Map<String, dynamic> ? value : null;
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  String _messageFromResponse(http.Response response) {
    try {
      final payload = _decodeBody(response.body);
      final message = payload['message']?.toString();
      if (message != null && message.isNotEmpty) {
        return toEnglishMessage(message);
      }
    } catch (_) {
      // Fall back to a generic status message below.
    }

    return 'Failed to load bookings (${response.statusCode}).';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        title: const Text(
          'My Booking',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<_BookingHistoryItem>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _HistoryMessage(
              icon: Icons.error_outline,
              message: toEnglishMessage(snapshot.error),
              actionLabel: 'Try Again',
              onAction: _refreshHistory,
            );
          }

          final bookings = snapshot.data ?? const <_BookingHistoryItem>[];
          final visibleBookings = bookings;

          return Column(
            children: [
              Expanded(
                child: visibleBookings.isEmpty
                    ? _HistoryMessage(
                        icon: Icons.event_available_outlined,
                        message: 'No bookings yet.',
                        actionLabel: 'Refresh',
                        onAction: _refreshHistory,
                      )
                    : RefreshIndicator(
                        onRefresh: _refreshHistory,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: visibleBookings.length,
                          itemBuilder: (context, index) {
                            return _HistoryCard(
                              item: visibleBookings[index],
                              showReviewButton:
                                  visibleBookings[index].canReview,
                              onReviewSubmitted: _refreshHistory,
                              onReviewChanged: _refreshHistory,
                              isCancelling: _cancellingBookingIds.contains(
                                visibleBookings[index].id,
                              ),
                              isDeletingReview: _deletingReviewIds.contains(
                                visibleBookings[index].review?.id,
                              ),
                              removingAddonIds: _removingAddonKeys
                                  .where(
                                    (key) => key.startsWith(
                                      '${visibleBookings[index].id}:',
                                    ),
                                  )
                                  .map((key) => _parseInt(key.split(':').last))
                                  .toSet(),
                              onCancel: _confirmCancelBooking,
                              onDeleteReview: _confirmDeleteReview,
                              onRemoveAddon: _confirmRemoveAddon,
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BookingHistoryItem {
  const _BookingHistoryItem({
    required this.id,
    required this.bookingCode,
    required this.hotel,
    required this.roomName,
    required this.statusLabel,
    required this.canReview,
    required this.canCancel,
    required this.wasPaid,
    required this.isCancelled,
    required this.hasSelectedPayment,
    required this.nights,
    required this.roomPrice,
    required this.addonPrice,
    required this.adminFee,
    required this.totalPrice,
    required this.selectedAddons,
    required this.paymentMethod,
    this.receiptDataUrl,
    this.checkIn,
    this.checkOut,
    this.createdAt,
    this.review,
  });

  final int id;
  final String bookingCode;
  final HotelModel hotel;
  final String roomName;
  final String statusLabel;
  final bool canReview;
  final bool canCancel;
  final bool wasPaid;
  final bool isCancelled;
  final bool hasSelectedPayment;
  final int nights;
  final int roomPrice;
  final int addonPrice;
  final int adminFee;
  final int totalPrice;
  final List<AddonModel> selectedAddons;
  final String paymentMethod;
  final String? receiptDataUrl;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final DateTime? createdAt;
  final _ReviewSummary? review;

  bool get shouldShowInHistory =>
      hasSelectedPayment || wasPaid || isCancelled || canCancel;

  bool get hasBookingDocument =>
      bookingCode.trim().isNotEmpty && wasPaid && !isCancelled;

  bool get canEditAddons {
    if (!wasPaid || isCancelled || selectedAddons.isEmpty || checkIn == null) {
      return false;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkInDate = DateTime(checkIn!.year, checkIn!.month, checkIn!.day);
    return checkInDate.isAfter(today);
  }

  DateTime get receiptCheckIn => checkIn ?? createdAt ?? DateTime.now();

  DateTime get receiptCheckOut {
    if (checkOut != null) return checkOut!;
    final fallbackNights = nights > 0 ? nights : 1;
    return receiptCheckIn.add(Duration(days: fallbackNights));
  }

  int get receiptNights {
    if (nights > 0) return nights;

    if (checkIn == null || checkOut == null) return 1;

    final diff = checkOut!.difference(checkIn!).inDays;
    return diff > 0 ? diff : 1;
  }

  String get hotelAddress {
    return [
      hotel.address,
      hotel.city,
    ].where((value) => value.trim().isNotEmpty).join(', ');
  }

  ReceiptPdfData get receiptData => ReceiptPdfData(
    bookingCode: bookingCode,
    hotelName: hotel.name,
    hotelAddress: hotelAddress,
    roomName: roomName,
    nights: receiptNights,
    roomPrice: roomPrice,
    adminFee: adminFee,
    addonPrice: addonPrice,
    totalPrice: totalPrice,
    checkIn: receiptCheckIn,
    checkOut: receiptCheckOut,
    selectedAddons: selectedAddons,
    bookingDate: createdAt,
    guestName: _currentUserValue(const ['name', 'username'], '-'),
    guestEmail: _currentUserValue(const ['email'], '-'),
    guestPhone: _currentUserValue(const [
      'phone',
      'phone_number',
      'no_hp',
    ], '-'),
    paymentMethod: paymentMethod,
  );

  factory _BookingHistoryItem.fromBooking(
    Map<String, dynamic> booking,
    HotelModel hotel,
  ) {
    final room = _map(booking['room']);
    final roomType = _map(room?['room_type']);
    final payment = _map(booking['payment']);
    final checkIn = _parseDate(booking['check_in']);
    final checkOut = _parseDate(booking['check_out']);
    final selectedAddons = _bookingAddons(booking);
    final addonPrice = _moneyValue(
      booking['addon_price'] ?? booking['addons_total'],
      fallback: selectedAddons.fold<int>(
        0,
        (total, addon) => total + (addon.price * addon.qty),
      ),
    );
    final adminFee = _moneyValue(booking['admin_fee']);
    final totalPrice = _moneyValue(booking['total_price']);
    final roomSubtotal = _moneyValue(booking['subtotal']);
    final roomPrice = roomSubtotal > 0
        ? roomSubtotal
        : _nonNegative(totalPrice - addonPrice - adminFee);
    final bookingStatus = _firstText([
      booking['status'],
      booking['booking_status'],
    ]);
    final paymentStatus = _firstText([
      payment?['payment_status'],
      booking['payment_status'],
    ]);
    final status = _firstText([bookingStatus, paymentStatus]);
    final wasPaid =
        BookingStatusUtils.isPaid(bookingStatus) ||
        BookingStatusUtils.isPaid(paymentStatus);
    final isCancelled =
        BookingStatusUtils.isCancelled(bookingStatus) ||
        BookingStatusUtils.isCancelled(paymentStatus);
    final paymentMethod = _firstText([
      payment?['payment_method'],
      booking['payment_method'],
      payment?['method'],
    ]);
    final hasSelectedPayment = paymentMethod.isNotEmpty;

    return _BookingHistoryItem(
      id: _intValue(booking['id']),
      bookingCode: _firstText([
        booking['booking_code'],
        booking['order_number'],
        booking['code'],
      ], fallback: 'BOOK-${_intValue(booking['id'])}'),
      hotel: hotel,
      roomName: _firstText([
        roomType?['name'],
        room?['title'],
        booking['room_name'],
      ], fallback: 'Room'),
      statusLabel: status.isEmpty ? 'Booked' : _titleCase(status),
      canReview: BookingStatusUtils.canReviewAfterPaidStay(
        bookingStatus: bookingStatus,
        paymentStatus: paymentStatus,
        checkOut: checkOut,
      ),
      canCancel: BookingStatusUtils.canCancelBooking(
        bookingStatus: bookingStatus,
        paymentStatus: paymentStatus,
        checkIn: checkIn,
      ),
      wasPaid: wasPaid,
      isCancelled: isCancelled,
      hasSelectedPayment: hasSelectedPayment,
      nights: _nightsValue(booking, checkIn, checkOut),
      roomPrice: roomPrice,
      addonPrice: addonPrice,
      adminFee: adminFee,
      totalPrice: totalPrice > 0
          ? totalPrice
          : roomPrice + addonPrice + adminFee,
      selectedAddons: selectedAddons,
      paymentMethod: paymentMethod.isEmpty ? 'Paid' : paymentMethod,
      receiptDataUrl: _firstText([
        booking['receipt_data_url'],
        booking['receipt_url'],
        booking['public_receipt_url'],
      ]),
      checkIn: checkIn,
      checkOut: checkOut,
      createdAt: _parseDate(booking['created_at']),
      review: _ReviewSummary.fromBooking(booking),
    );
  }
}

class _ReviewSummary {
  const _ReviewSummary({
    required this.id,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.images,
    required this.rawReview,
  });

  final int id;
  final String reviewerName;
  final double rating;
  final String comment;
  final List<String> images;
  final Map<String, dynamic> rawReview;

  factory _ReviewSummary.fromBooking(Map<String, dynamic> booking) {
    final review =
        _map(booking['review']) ??
        _map(booking['latest_review']) ??
        _firstMap(_list(booking['reviews']));

    if (review == null) {
      return const _ReviewSummary(
        id: 0,
        reviewerName: '',
        rating: 0,
        comment: '',
        images: [],
        rawReview: <String, dynamic>{},
      );
    }

    final user = _map(review['user']);
    return _ReviewSummary(
      id: _intValue(review['id']),
      reviewerName: _firstText([
        review['user_name'],
        user?['name'],
        AuthService.currentSession?.user['name'],
      ]),
      rating: _doubleValue(review['rating']),
      comment: _firstText([review['comment'], review['review']]),
      images: _reviewImages(review),
      rawReview: Map<String, dynamic>.from(review),
    );
  }

  bool get hasContent => comment.isNotEmpty || images.isNotEmpty || rating > 0;
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: _HistoryPageState.buttonBlue,
                foregroundColor: Colors.white,
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusMessageBox extends StatelessWidget {
  const _StatusMessageBox({
    required this.message,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
  });

  final String message;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          Icon(icon, color: foregroundColor, size: 15),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: foregroundColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.item,
    required this.showReviewButton,
    required this.onReviewSubmitted,
    required this.onReviewChanged,
    required this.isCancelling,
    required this.isDeletingReview,
    required this.removingAddonIds,
    required this.onCancel,
    required this.onDeleteReview,
    required this.onRemoveAddon,
  });

  final _BookingHistoryItem item;
  final bool showReviewButton;
  final Future<void> Function() onReviewSubmitted;
  final Future<void> Function() onReviewChanged;
  final bool isCancelling;
  final bool isDeletingReview;
  final Set<int> removingAddonIds;
  final Future<void> Function(_BookingHistoryItem item) onCancel;
  final Future<void> Function(_BookingHistoryItem item) onDeleteReview;
  final Future<void> Function(_BookingHistoryItem item, AddonModel addon)
  onRemoveAddon;

  void _openQr(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QrPage(
          bookingCode: item.bookingCode,
          hotelName: item.hotel.name,
          hotelAddress: item.hotelAddress,
          roomName: item.roomName,
          nights: item.receiptNights,
          roomPrice: item.roomPrice,
          addonPrice: item.addonPrice,
          adminFee: item.adminFee,
          totalPrice: item.totalPrice,
          checkIn: item.receiptCheckIn,
          checkOut: item.receiptCheckOut,
          selectedAddons: item.selectedAddons,
          paymentMethod: item.paymentMethod,
          receiptDataUrl: item.receiptDataUrl,
        ),
      ),
    );
  }

  void _openPdf(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReceiptPdfPreviewPage(receiptData: item.receiptData),
      ),
    );
  }

  Future<void> _openEditReview(BuildContext context) async {
    final review = item.review;
    if (review == null || review.id == 0) return;

    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddReviewPage(
          hotel: item.hotel,
          bookingId: item.id,
          reviewId: review.id,
          initialReview: review.rawReview,
        ),
      ),
    );

    if (updated == true) await onReviewChanged();
  }

  void _openEditAddons(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Add-ons',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Remove add-ons before check-in. Paid add-on fees will be refunded.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 12),
                ...item.selectedAddons.map((addon) {
                  final isRemoving = removingAddonIds.contains(addon.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                addon.title,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_formatCurrency(addon.price)} x${addon.qty}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: isRemoving
                              ? null
                              : () {
                                  Navigator.pop(context);
                                  onRemoveAddon(item, addon);
                                },
                          icon: isRemoving
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.delete_outline, size: 16),
                          label: Text(isRemoving ? 'Removing...' : 'Remove'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(blurRadius: 4, color: Colors.black12, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HotelImage(url: item.hotel.thumbnail),
              const SizedBox(width: 10),
              Expanded(child: _HotelBookingInfo(item: item)),
              if (showReviewButton &&
                  (item.review == null || !item.review!.hasContent))
                SizedBox(
                  height: 28,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _HistoryPageState.buttonBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      final submitted = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddReviewPage(
                            hotel: item.hotel,
                            bookingId: item.id,
                          ),
                        ),
                      );
                      if (submitted == true) await onReviewSubmitted();
                    },
                    child: const Text(
                      'Review',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (item.hasBookingDocument) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _BookingActionButton(
                    icon: Icons.qr_code_2_rounded,
                    label: 'QR',
                    onPressed: () => _openQr(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BookingActionButton(
                    icon: Icons.picture_as_pdf_outlined,
                    label: 'PDF',
                    onPressed: () => _openPdf(context),
                  ),
                ),
              ],
            ),
          ],
          if (item.canEditAddons || item.canCancel) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (item.canEditAddons)
                  Expanded(
                    child: _BookingActionButton(
                      icon: Icons.edit_outlined,
                      label: 'Edit Add-ons',
                      onPressed: () => _openEditAddons(context),
                    ),
                  ),
                if (item.canEditAddons && item.canCancel)
                  const SizedBox(width: 8),
                if (item.canCancel)
                  Expanded(
                    child: _BookingActionButton(
                      icon: Icons.cancel_outlined,
                      label: isCancelling ? 'Cancelling...' : 'Cancel Booking',
                      foregroundColor: Colors.red,
                      onPressed: isCancelling ? null : () => onCancel(item),
                    ),
                  ),
              ],
            ),
          ],
          if (item.review != null && item.review!.hasContent) ...[
            const SizedBox(height: 10),
            _ReviewBlock(review: item.review!),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _BookingActionButton(
                    icon: Icons.edit_outlined,
                    label: 'Edit Review',
                    onPressed: () => _openEditReview(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BookingActionButton(
                    icon: Icons.delete_outline,
                    label: isDeletingReview ? 'Deleting...' : 'Delete Review',
                    foregroundColor: Colors.red,
                    onPressed: isDeletingReview
                        ? null
                        : () => onDeleteReview(item),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingActionButton extends StatelessWidget {
  const _BookingActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: foregroundColor ?? _HistoryPageState.buttonBlue,
          side: BorderSide(
            color: foregroundColor ?? _HistoryPageState.buttonBlue,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
      ),
    );
  }
}

class _HotelImage extends StatelessWidget {
  const _HotelImage({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url?.trim() ?? '';
    if (imageUrl.isEmpty) return _fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        imageUrl,
        width: 76,
        height: 76,
        fit: BoxFit.cover,
        errorBuilder: (context, _, _) => _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(Icons.hotel, color: Colors.grey),
    );
  }
}

class _HotelBookingInfo extends StatelessWidget {
  const _HotelBookingInfo({required this.item});

  final _BookingHistoryItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.hotel.name,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          item.roomName,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            const Icon(Icons.location_on, color: Colors.grey, size: 11),
            const SizedBox(width: 2),
            Expanded(
              child: Text(
                _locationText(item.hotel),
                style: const TextStyle(color: Colors.grey, fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            _buildStars(item.hotel.averageRating),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                item.statusLabel,
                style: const TextStyle(
                  color: _HistoryPageState.buttonBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _locationText(HotelModel hotel) {
    final values = [
      hotel.city,
      hotel.address,
    ].where((value) => value.trim().isNotEmpty).toList();
    return values.join(', ');
  }
}

class _ReviewBlock extends StatelessWidget {
  const _ReviewBlock({required this.review});

  final _ReviewSummary review;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (review.reviewerName.isNotEmpty || review.rating > 0)
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFE6ECF7),
                child: Text(
                  review.reviewerName.isEmpty
                      ? 'U'
                      : review.reviewerName[0].toUpperCase(),
                  style: const TextStyle(
                    color: _HistoryPageState.buttonBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  review.reviewerName.isEmpty ? 'You' : review.reviewerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildStars(review.rating),
            ],
          ),
        if (review.comment.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: const TextStyle(fontSize: 11, color: Colors.black87),
          ),
        ],
        if (review.images.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 74,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: review.images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    review.images[index],
                    width: 74,
                    height: 74,
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, _) => Container(
                      width: 74,
                      height: 74,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

Widget _buildStars(double rating) {
  final fullStars = rating.floor();
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (index) {
      return Icon(
        index < fullStars ? Icons.star : Icons.star_border,
        color: const Color(0xFFF4C430),
        size: 12,
      );
    }),
  );
}

Map<String, dynamic>? _map(dynamic value) {
  return value is Map<String, dynamic> ? value : null;
}

List<dynamic> _list(dynamic value) {
  if (value is List<dynamic>) return value;
  return const [];
}

Map<String, dynamic>? _firstMap(List<dynamic> values) {
  for (final value in values) {
    final map = _map(value);
    if (map != null) return map;
  }
  return null;
}

String _firstText(List<dynamic> values, {String fallback = ''}) {
  for (final value in values) {
    final text = value?.toString().trim();
    if (text != null && text.isNotEmpty) return text;
  }
  return fallback;
}

String _titleCase(String value) {
  final words = value
      .replaceAll('_', ' ')
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}');
  return words.join(' ');
}

int _intValue(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

int _moneyValue(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is double) return value.round();

  final parsed = _parseMoneyString(value.toString());
  return parsed ?? fallback;
}

String _formatCurrency(int value) {
  final raw = value.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < raw.length; i++) {
    final remaining = raw.length - i;
    buffer.write(raw[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('.');
    }
  }

  return '${value < 0 ? '-' : ''}Rp ${buffer.toString()}';
}

int? _parseMoneyString(String value) {
  var clean = value.trim().replaceAll(RegExp(r'[^0-9,.\-]'), '');
  if (clean.isEmpty) return null;

  final dotCount = '.'.allMatches(clean).length;
  final commaCount = ','.allMatches(clean).length;

  if (dotCount > 0 && commaCount > 0) {
    final lastDot = clean.lastIndexOf('.');
    final lastComma = clean.lastIndexOf(',');
    clean = lastComma > lastDot
        ? clean.replaceAll('.', '').replaceAll(',', '.')
        : clean.replaceAll(',', '');
  } else if (dotCount > 1) {
    clean = clean.replaceAll('.', '');
  } else if (commaCount > 1) {
    clean = clean.replaceAll(',', '');
  } else if (dotCount == 1) {
    final fraction = clean.substring(clean.lastIndexOf('.') + 1);
    if (fraction.length == 3) clean = clean.replaceAll('.', '');
  } else if (commaCount == 1) {
    final fraction = clean.substring(clean.lastIndexOf(',') + 1);
    clean = fraction.length == 3
        ? clean.replaceAll(',', '')
        : clean.replaceAll(',', '.');
  }

  return double.tryParse(clean)?.round();
}

double _doubleValue(dynamic value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

int _nonNegative(int value) => value < 0 ? 0 : value;

int _nightsValue(
  Map<String, dynamic> booking,
  DateTime? checkIn,
  DateTime? checkOut,
) {
  final direct = _intValue(
    booking['total_night'] ?? booking['nights'] ?? booking['duration_nights'],
  );
  if (direct > 0) return direct;

  if (checkIn != null && checkOut != null) {
    final diff = checkOut.difference(checkIn).inDays;
    if (diff > 0) return diff;
  }

  return 1;
}

DateTime? _parseDate(dynamic value) {
  final text = value?.toString();
  if (text == null || text.isEmpty) return null;
  return DateTime.tryParse(text);
}

List<AddonModel> _bookingAddons(Map<String, dynamic> booking) {
  final rawAddons = _firstList([
    booking['booking_addons'],
    booking['bookingAddons'],
    booking['addons'],
  ]);

  return rawAddons
      .map(_addonFromRaw)
      .whereType<AddonModel>()
      .where((addon) => addon.qty > 0)
      .toList();
}

List<dynamic> _firstList(List<dynamic> values) {
  for (final value in values) {
    final list = _list(value);
    if (list.isNotEmpty) return list;
  }

  return const [];
}

AddonModel? _addonFromRaw(dynamic value) {
  final item = _map(value);
  if (item == null) return null;

  final addon = _map(item['addon']);
  final qty = _intValue(item['qty'] ?? item['quantity']);
  final subtotal = _moneyValue(item['subtotal'] ?? item['total']);
  final unitPrice = _moneyValue(
    addon?['price'] ?? item['price'],
    fallback: qty > 0 ? (subtotal / qty).round() : subtotal,
  );
  final effectiveQty = qty > 0 ? qty : (subtotal > 0 ? 1 : 0);
  if (effectiveQty <= 0) return null;

  return AddonModel(
    id: _intValue(item['addon_id'] ?? addon?['id'] ?? item['id']),
    title: _firstText([
      item['name'],
      item['addon_name'],
      item['title'],
      addon?['name'],
      addon?['title'],
    ], fallback: 'Addon'),
    price: unitPrice,
    qty: effectiveQty,
  );
}

String _currentUserValue(List<String> keys, String fallback) {
  final user = AuthService.currentSession?.user;
  if (user == null) return fallback;

  for (final key in keys) {
    final value = user[key]?.toString().trim();
    if (value != null && value.isNotEmpty) return value;
  }

  return fallback;
}

List<String> _reviewImages(Map<String, dynamic> review) {
  final images = <String>[];
  final rawImages = [
    ..._list(review['review_images']),
    ..._list(review['images']),
  ];

  for (final item in rawImages) {
    if (item is String && item.trim().isNotEmpty) {
      images.add(ApiConfig.assetUrl(_storagePath(item)));
      continue;
    }

    final image = _map(item);
    final url = _firstText([
      image?['image_url'],
      image?['url'],
      image?['path'],
    ]);
    if (url.isNotEmpty) images.add(ApiConfig.assetUrl(_storagePath(url)));
  }

  return images;
}

String _storagePath(String value) {
  final clean = value.trim();
  final uri = Uri.tryParse(clean);
  if (uri != null && uri.hasScheme) return clean;
  if (clean.startsWith('/storage/') || clean.startsWith('storage/')) {
    return clean;
  }
  return 'storage/${clean.replaceFirst(RegExp(r'^/+'), '')}';
}
