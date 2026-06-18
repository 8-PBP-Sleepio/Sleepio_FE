class BookingStatusUtils { // Kumpulan helper untuk status booking.
  const BookingStatusUtils._(); // Constructor private agar class tidak dibuat instance.

  static const Set<String> reviewableStatuses = { // Status yang boleh diberi review.
    'paid', // Sudah dibayar.
    'completed', // Booking selesai.
    'complete', // Variasi status selesai.
    'done', // Variasi status selesai.
    'finished', // Variasi status selesai.
  };

  static const Set<String> cancellableStatuses = { // Status yang masih bisa dibatalkan.
    'pending', // Booking masih pending.
    'pending_payment', // Menunggu pembayaran.
    'waiting', // Status menunggu.
    'waiting_payment', // Menunggu pembayaran.
    'awaiting_payment', // Menunggu pembayaran.
    'unpaid', // Belum dibayar.
    'unsettled', // Belum settlement.
    'paid', // Sudah dibayar tetapi belum lewat tanggal.
    'booked', // Booking sudah tercatat.
    'confirmed', // Booking terkonfirmasi.
    'success', // Pembayaran sukses.
    'settlement', // Status settlement.
    'settled', // Sudah settlement.
  };

  static const Set<String> cancelledStatuses = { // Status yang dianggap batal.
    'cancelled', // Ejaan cancelled.
    'canceled', // Ejaan canceled.
    'cancel', // Status cancel.
    'refunded', // Dana sudah dikembalikan.
  };

  static const Set<String> closedStatuses = { // Status yang sudah tertutup.
    'completed', // Booking selesai.
    'complete', // Variasi status selesai.
    'done', // Variasi status selesai.
    'finished', // Variasi status selesai.
    'checked_in', // User sudah check-in.
    'checked_out', // User sudah check-out.
  };

  static bool canReview(dynamic status) { // Mengecek apakah status boleh review.
    return reviewableStatuses.contains(normalize(status)); // Cocokkan status setelah dinormalisasi.
  }

  static bool canReviewAfterStay(dynamic status, {DateTime? checkOut}) { // Cek review setelah tanggal stay.
    if (!canReview(status) || checkOut == null) return false; // Tolak jika status tidak valid atau tanggal kosong.

    final today = _dateOnly(DateTime.now()); // Ambil tanggal hari ini tanpa jam.
    final stayEndDate = _dateOnly(checkOut); // Ambil tanggal check-out tanpa jam.
    return today.isAfter(stayEndDate); // Review boleh jika hari ini setelah check-out.
  }

  static bool canReviewAfterPaidStay({ // Cek review untuk booking yang sudah dibayar dan selesai.
    dynamic bookingStatus, // Status booking.
    dynamic paymentStatus, // Status pembayaran.
    DateTime? checkOut, // Tanggal check-out.
  }) { // Mengembalikan true jika boleh review.
    if (checkOut == null) return false; // Tolak jika tanggal check-out kosong.
    final hasReviewableStatus = // Status booking atau payment sudah layak untuk review.
        canReview(bookingStatus) ||
        canReview(paymentStatus) ||
        isPaid(bookingStatus) ||
        isPaid(paymentStatus);
    if (!hasReviewableStatus) return false; // Tolak jika belum layak review atau belum dibayar.

    final today = _dateOnly(DateTime.now()); // Ambil tanggal hari ini tanpa jam.
    final stayEndDate = _dateOnly(checkOut); // Ambil tanggal check-out tanpa jam.
    return today.isAfter(stayEndDate); // Review boleh setelah tanggal check-out.
  }

  static bool canCancel(dynamic status, {DateTime? checkIn}) { // Cek apakah status bisa dibatalkan.
    final normalized = normalize(status); // Normalisasi status input.
    if (!cancellableStatuses.contains(normalized) || checkIn == null) { // Tolak jika status tidak bisa cancel atau tanggal kosong.
      return false; // Booking tidak bisa dibatalkan.
    }

    final today = _dateOnly(DateTime.now()); // Ambil tanggal hari ini tanpa jam.
    final stayStartDate = _dateOnly(checkIn); // Ambil tanggal check-in tanpa jam.
    return !today.isAfter(stayStartDate); // Cancel boleh sampai hari check-in.
  }

  static bool canCancelBooking({ // Cek aturan cancel lengkap dari status booking dan payment.
    dynamic bookingStatus, // Status booking.
    dynamic paymentStatus, // Status pembayaran.
    DateTime? checkIn, // Tanggal check-in.
  }) { // Mengembalikan true jika booking bisa dibatalkan.
    if (checkIn == null) return false; // Tolak jika tanggal check-in kosong.

    final normalizedBookingStatus = normalize(bookingStatus); // Normalisasi status booking.
    final normalizedPaymentStatus = normalize(paymentStatus); // Normalisasi status pembayaran.
    final isClosed = // Cek apakah booking sudah tertutup.
        isCancelled(normalizedBookingStatus) || // True jika booking sudah batal.
        isCancelled(normalizedPaymentStatus) || // True jika pembayaran sudah batal.
        closedStatuses.contains(normalizedBookingStatus) || // True jika booking sudah selesai.
        closedStatuses.contains(normalizedPaymentStatus); // True jika payment sudah selesai.
    if (isClosed) return false; // Tidak bisa cancel jika sudah tertutup.

    final hasCancellableStatus = // Cek apakah ada status yang mendukung cancel.
        cancellableStatuses.contains(normalizedBookingStatus) || // Booking status bisa cancel.
        cancellableStatuses.contains(normalizedPaymentStatus) || // Payment status bisa cancel.
        isPaid(normalizedPaymentStatus); // Payment paid masih bisa cancel sebelum tanggal.
    if (!hasCancellableStatus) return false; // Tolak jika tidak ada status yang valid.

    final today = _dateOnly(DateTime.now()); // Ambil tanggal hari ini tanpa jam.
    final stayStartDate = _dateOnly(checkIn); // Ambil tanggal check-in tanpa jam.
    return !today.isAfter(stayStartDate); // Cancel boleh sampai hari check-in.
  }

  static bool isPaid(dynamic status) { // Mengecek apakah status berarti sudah dibayar.
    return { // Daftar variasi status paid.
      'paid', // Sudah dibayar.
      'success', // Pembayaran sukses.
      'completed', // Selesai.
      'complete', // Variasi selesai.
      'settlement', // Settlement.
      'settled', // Sudah settlement.
    }.contains(normalize(status)); // Cocokkan status setelah normalisasi.
  }

  static bool isCancelled(dynamic status) { // Mengecek apakah status berarti batal.
    return cancelledStatuses.contains(normalize(status)); // Cocokkan dengan daftar status batal.
  }

  static String normalize(dynamic status) { // Menyeragamkan format status.
    return status // Ambil nilai status.
            ?.toString() // Ubah status menjadi string.
            .trim() // Hapus spasi depan belakang.
            .toLowerCase() // Ubah menjadi huruf kecil.
            .replaceAll(RegExp(r'[\s-]+'), '_') ?? // Ubah spasi atau strip menjadi underscore.
        ''; // Default kosong jika status null.
  }

  static DateTime _dateOnly(DateTime date) { // Menghapus bagian jam dari DateTime.
    return DateTime(date.year, date.month, date.day); // Buat DateTime hanya dari tahun, bulan, hari.
  }
}
