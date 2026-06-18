class BookingStatusUtils {
  const BookingStatusUtils._();

  static const Set<String> reviewableStatuses = {
    'paid',
    'completed',
    'complete',
    'done',
    'finished',
  };

  static const Set<String> cancellableStatuses = {
    'pending',
    'pending_payment',
    'waiting',
    'waiting_payment',
    'awaiting_payment',
    'unpaid',
    'unsettled',
    'paid',
    'booked',
    'confirmed',
    'success',
    'settlement',
    'settled',
  };

  static const Set<String> cancelledStatuses = {
    'cancelled',
    'canceled',
    'cancel',
    'refunded',
  };

  static const Set<String> closedStatuses = {
    'completed',
    'complete',
    'done',
    'finished',
    'checked_in',
    'checked_out',
  };

  static bool canReview(dynamic status) {
    return reviewableStatuses.contains(normalize(status));
  }

  static bool canReviewAfterStay(dynamic status, {DateTime? checkOut}) {
    if (!canReview(status) || checkOut == null) return false;

    final today = _dateOnly(DateTime.now());
    final stayEndDate = _dateOnly(checkOut);
    return today.isAfter(stayEndDate);
  }

  static bool canReviewAfterPaidStay({
    dynamic bookingStatus,
    dynamic paymentStatus,
    DateTime? checkOut,
  }) {
    if (checkOut == null) return false;
    final hasReviewableStatus =
        canReview(bookingStatus) ||
        canReview(paymentStatus) ||
        isPaid(bookingStatus) ||
        isPaid(paymentStatus);
    if (!hasReviewableStatus) return false;

    final today = _dateOnly(DateTime.now());
    final stayEndDate = _dateOnly(checkOut);
    return today.isAfter(stayEndDate);
  }

  static bool canCancel(dynamic status, {DateTime? checkIn}) {
    final normalized = normalize(status);
    if (!cancellableStatuses.contains(normalized) || checkIn == null) {
      return false;
    }

    final today = _dateOnly(DateTime.now());
    final stayStartDate = _dateOnly(checkIn);
    return !today.isAfter(stayStartDate);
  }

  static bool canCancelBooking({
    dynamic bookingStatus,
    dynamic paymentStatus,
    DateTime? checkIn,
  }) {
    if (checkIn == null) return false;

    final normalizedBookingStatus = normalize(bookingStatus);
    final normalizedPaymentStatus = normalize(paymentStatus);
    final isClosed =
        isCancelled(normalizedBookingStatus) ||
        isCancelled(normalizedPaymentStatus) ||
        closedStatuses.contains(normalizedBookingStatus) ||
        closedStatuses.contains(normalizedPaymentStatus);
    if (isClosed) return false;

    final hasCancellableStatus =
        cancellableStatuses.contains(normalizedBookingStatus) ||
        cancellableStatuses.contains(normalizedPaymentStatus) ||
        isPaid(normalizedPaymentStatus);
    if (!hasCancellableStatus) return false;

    final today = _dateOnly(DateTime.now());
    final stayStartDate = _dateOnly(checkIn);
    return !today.isAfter(stayStartDate);
  }

  static bool isPaid(dynamic status) {
    return {
      'paid',
      'success',
      'completed',
      'complete',
      'settlement',
      'settled',
    }.contains(normalize(status));
  }

  static bool isCancelled(dynamic status) {
    return cancelledStatuses.contains(normalize(status));
  }

  static String normalize(dynamic status) {
    return status
            ?.toString()
            .trim()
            .toLowerCase()
            .replaceAll(RegExp(r'[\s-]+'), '_') ??
        '';
  }

  static DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
