class BookingStatusUtils {
  const BookingStatusUtils._();

  static const Set<String> reviewableStatuses = {
    'paid',
    'completed',
    'complete',
    'done',
    'finished',
  };

  static bool canReview(dynamic status) {
    return reviewableStatuses.contains(_normalize(status));
  }

  static String _normalize(dynamic status) {
    return status?.toString().trim().toLowerCase() ?? '';
  }
}
