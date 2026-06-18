// Halaman ini menangani alur utama pemilihan tanggal, tamu, tipe kamar, add-on, lalu membuat booking.
import 'dart:convert'; // Mengimpor dependency yang dibutuhkan.
import 'package:flutter/material.dart'; // Mengimpor dependency yang dibutuhkan.
import 'package:intl/intl.dart'; // Mengimpor dependency yang dibutuhkan.
import 'package:table_calendar/table_calendar.dart'; // Mengimpor dependency yang dibutuhkan.

import '../../models/addon_model.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../models/hotel_model.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../models/room_type_model.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../theme/app_colors.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../widgets/addon_card.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../widgets/inline_error_box.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../widgets/room_type_card.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../client/addon_client.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../client/booking_client.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../client/hotel_client.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../client/room_type_client.dart'; // Mengimpor dependency yang dibutuhkan.

import 'checkout_page.dart'; // Mengimpor dependency yang dibutuhkan.

class BookingPage extends StatefulWidget {
  // Mendeklarasikan class.
  const BookingPage({
    // Mendeklarasikan nilai atau constructor konstan.
    super.key,
    required this.hotelId,
    this.initialRoomTypeId,
    this.initialGuestTotal,
  });

  final int hotelId; // Menyimpan nilai final.
  final int? initialRoomTypeId; // Menyimpan nilai final.
  final int? initialGuestTotal; // Menyimpan nilai final.

  @override // Menimpa method bawaan Flutter.
  State<BookingPage> createState() => _BookingPageState(); // Mengolah data booking.
} // Menutup blok kode.

class _BookingPageState extends State<BookingPage> {
  // Mendeklarasikan class.
  bool showMonthPicker = false;

  DateTime focusedDay = DateTime.now();
  static const Color primaryBlue =
      AppColors.primary; // Mendeklarasikan member static.
  static const Color secondaryBlue =
      AppColors.secondary; // Mendeklarasikan member static.
  static const Color orange = Color(
    0xffD96B2C,
  ); // Mendeklarasikan member static.

  int guestTotal = 2;

  DateTime? checkIn;
  DateTime? checkOut;

  List<RoomTypeModel> roomTypes = [];
  int selectedRoomType = 0;
  List<AddonModel> addons = [];
  HotelModel? currentHotel;
  bool isLoading = true;
  bool isBooking = false; // Mengolah data booking.
  String? bookingError; // Mengolah data booking.

  final currency = NumberFormat.currency(
    // Menyimpan nilai final.
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ); // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  void initState() {
    // Menjalankan aksi tanpa nilai balik.
    super.initState();
    final initialGuestTotal =
        widget.initialGuestTotal; // Menyimpan nilai final.
    if (initialGuestTotal != null) {
      // Mengecek kondisi tertentu.
      guestTotal = initialGuestTotal < 1
          ? 1
          : initialGuestTotal > 6
          ? 6
          : initialGuestTotal;
    } // Menutup blok kode.
    loadData();
  } // Menutup blok kode.

  Future<void> loadData() async {
    // Menjalankan proses asynchronous.
    setState(() {
      // Memperbarui state tampilan.
      isLoading = true;
    });

    try {
      // Memulai blok penanganan error.
      final results = await Future.wait([
        // Menyimpan nilai final.
        RoomTypeClient.getRoomTypesByHotel(widget.hotelId),
        AddonClient.fetchAll(),
        HotelClient.getHotel(widget.hotelId),
      ]);

      final roomTypesData =
          results[0] as List<RoomTypeModel>; // Menyimpan nilai final.
      final addonsData =
          results[1] as List<AddonModel>; // Menyimpan nilai final.
      final hotelData = results[2] as HotelModel?; // Menyimpan nilai final.

      final roomTypesForGuests = roomTypesData.where((rt) {
        // Menyimpan nilai final.
        return rt.capacity >= guestTotal; // Mengembalikan nilai dari fungsi.
      }).toList();

      final preferredIndex = roomTypesForGuests.indexWhere((roomType) {
        // Menyimpan nilai final.
        return roomType.id ==
                widget.initialRoomTypeId && // Mengembalikan nilai dari fungsi.
            roomType.availableRooms > 0 &&
            roomType.sampleRoomId != 0;
      });
      final firstAvailableIndex = roomTypesForGuests.indexWhere(
        // Menyimpan nilai final.
        (roomType) => roomType.availableRooms > 0 && roomType.sampleRoomId != 0,
      ); // Menutup blok kode.

      setState(() {
        // Memperbarui state tampilan.
        roomTypes = roomTypesForGuests;
        addons = addonsData;
        currentHotel = hotelData;
        selectedRoomType = preferredIndex >= 0
            ? preferredIndex
            : firstAvailableIndex >= 0
            ? firstAvailableIndex
            : 0;
        isLoading = false;
        bookingError =
            roomTypesForGuests
                .isEmpty // Mengolah data booking.
            ? "No rooms available for $guestTotal guests. Please reduce number of guests."
            : firstAvailableIndex == -1
            ? "All room types are sold out for this hotel."
            : null;
      });
    } catch (e) {
      setState(() {
        // Memperbarui state tampilan.
        isLoading = false;
        bookingError =
            "Failed to load booking data. Please try again."; // Mengolah data booking.
      });
    } // Menutup blok kode.
  } // Menutup blok kode.

  int get nights {
    if (checkIn == null || checkOut == null) {
      // Mengecek kondisi tertentu.
      return 0; // Mengembalikan nilai dari fungsi.
    } // Menutup blok kode.

    final diff = checkOut!
        .difference(checkIn!)
        .inDays; // Menyimpan nilai final.
    return diff < 1 ? 0 : diff; // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  int get addonTotal {
    int total = 0;
    for (final addon in addons) {
      // Melakukan perulangan data.
      total += addon.price * addon.qty;
    } // Menutup blok kode.
    return total; // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  int get totalPrice {
    if (roomTypes.isEmpty) return 0; // Mengecek kondisi tertentu.
    final roomTotal = // Menyimpan nilai final.
        roomTypes[selectedRoomType].minPrice * (nights == 0 ? 1 : nights);
    return roomTotal + addonTotal; // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  Future<void> pickDateRange() async {
    // Membuka dialog untuk memilih rentang tanggal booking.
    DateTime? tempCheckIn =
        checkIn; // Menyimpan sementara tanggal check-in saat dialog dibuka.
    DateTime? tempCheckOut =
        checkOut; // Menyimpan sementara tanggal check-out saat dialog dibuka.
    await showDialog(
      // Menampilkan dialog date picker.
      context: context, // Context halaman saat ini.
      builder: (context) {
        // Builder untuk isi dialog.
        return Dialog(
          // Dialog custom untuk memilih tanggal.
          backgroundColor: Colors.white, // Background dialog putih.
          shape: RoundedRectangleBorder(
            // Mengatur bentuk dialog.
            borderRadius: BorderRadius.circular(
              12,
            ), // Membuat sudut dialog membulat.
          ),
          child: StatefulBuilder(
            // State lokal agar pilihan tanggal bisa berubah tanpa menutup dialog.
            builder: (context, setModalState) {
              // Builder dengan setState khusus dialog.
              return Container(
                // Container isi date picker.
                padding: const EdgeInsets.all(16), // Padding isi dialog.
                height: 500, // Tinggi dialog date picker.
                child: Column(
                  // Menyusun header, kalender, dan tombol secara vertikal.
                  children: [
                    // Daftar isi date picker.
                    const Text(
                      // Mendeklarasikan nilai atau constructor konstan.
                      "Select Date",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 14,
                    ), // Mendeklarasikan nilai atau constructor konstan.
                    Expanded(
                      // Area utama kalender.
                      child: Theme(
                        // Theme khusus untuk tampilan date picker.
                        data: Theme.of(context).copyWith(
                          // Mengambil theme aplikasi lalu menyesuaikan bagian date picker.
                          appBarTheme: const AppBarTheme(
                            centerTitle: true,
                          ), // Judul app bar date picker dibuat tengah.
                          datePickerTheme: const DatePickerThemeData(
                            // Style bawaan date picker.
                            headerHeadlineStyle: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              // Header navigasi bulan/tahun.
                              mainAxisAlignment: MainAxisAlignment
                                  .spaceBetween, // Tombol kiri, judul, dan tombol kanan dipisahkan.
                              children: [
                                // Isi header date picker.
                                IconButton(
                                  // Tombol mundur bulan atau tahun.
                                  onPressed: () {
                                    // Aksi saat tombol kiri ditekan.
                                    setModalState(() {
                                      // Update tampilan dialog.
                                      if (showMonthPicker) {
                                        // Jika sedang pilih bulan, tombol kiri mundur satu tahun.
                                        focusedDay = DateTime(
                                          // Membuat tanggal fokus baru.
                                          focusedDay.year -
                                              1, // Mundur satu tahun.
                                          focusedDay
                                              .month, // Pertahankan bulan aktif.
                                        ); // Menutup blok kode.
                                      } else {
                                        // Jika sedang kalender harian, tombol kiri mundur satu bulan.
                                        focusedDay = DateTime(
                                          // Membuat tanggal fokus baru.
                                          focusedDay
                                              .year, // Pertahankan tahun aktif.
                                          focusedDay.month -
                                              1, // Mundur satu bulan.
                                        ); // Menutup blok kode.
                                      } // Menutup blok kode.
                                    });
                                  }, // Menutup blok kode.
                                  icon: const Icon(
                                    Icons.chevron_left,
                                  ), // Menampilkan ikon pada UI.
                                ),
                                GestureDetector(
                                  // Area judul bulan/tahun yang bisa ditekan.
                                  onTap: () {
                                    // Aksi saat judul ditekan.
                                    setModalState(() {
                                      // Update tampilan dialog.
                                      showMonthPicker =
                                          !showMonthPicker; // Toggle antara kalender harian dan picker bulan.
                                    });
                                  }, // Menutup blok kode.
                                  child: Text(
                                    // Menampilkan teks pada UI.
                                    showMonthPicker // Jika sedang memilih bulan.
                                        ? "${focusedDay.year}" // Tampilkan tahun saja.
                                        : DateFormat(
                                            // Memformat data untuk tampilan.
                                            'MMMM yyyy', // Format nama bulan dan tahun.
                                          ).format(
                                            focusedDay,
                                          ), // Tampilkan bulan dan tahun aktif.
                                    softWrap: false, // Cegah teks turun baris.
                                    overflow: TextOverflow
                                        .fade, // Pudarkan teks jika terlalu panjang.
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  // Tombol maju bulan atau tahun.
                                  onPressed: () {
                                    // Aksi saat tombol kanan ditekan.
                                    setModalState(() {
                                      // Update tampilan dialog.
                                      if (showMonthPicker) {
                                        // Jika sedang pilih bulan, tombol kanan maju satu tahun.
                                        focusedDay = DateTime(
                                          // Membuat tanggal fokus baru.
                                          focusedDay.year +
                                              1, // Maju satu tahun.
                                          focusedDay
                                              .month, // Pertahankan bulan aktif.
                                        ); // Menutup blok kode.
                                      } else {
                                        // Jika sedang kalender harian, tombol kanan maju satu bulan.
                                        focusedDay = DateTime(
                                          // Membuat tanggal fokus baru.
                                          focusedDay
                                              .year, // Pertahankan tahun aktif.
                                          focusedDay.month +
                                              1, // Maju satu bulan.
                                        ); // Menutup blok kode.
                                      } // Menutup blok kode.
                                    });
                                  }, // Menutup blok kode.
                                  icon: const Icon(
                                    Icons.chevron_right,
                                  ), // Menampilkan ikon pada UI.
                                ),
                              ], // Menutup blok kode.
                            ),
                            Expanded(
                              // Area untuk menampilkan picker bulan atau kalender harian.
                              child:
                                  showMonthPicker // Menentukan mode tampilan date picker.
                                  ? GridView.builder(
                                      // Mode pilih bulan dalam bentuk grid.
                                      itemCount:
                                          12, // Jumlah bulan dalam satu tahun.
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            // Mendeklarasikan nilai atau constructor konstan.
                                            crossAxisCount:
                                                3, // Grid bulan dibuat 3 kolom.
                                            mainAxisSpacing:
                                                8, // Jarak vertikal antar bulan.
                                            crossAxisSpacing:
                                                8, // Jarak horizontal antar bulan.
                                            childAspectRatio:
                                                2.2, // Rasio bentuk item bulan.
                                          ),
                                      itemBuilder: (context, index) {
                                        // Builder untuk setiap item bulan.
                                        final months = [
                                          // Daftar label bulan.
                                          "Jan",
                                          "Feb",
                                          "Mar",
                                          "Apr",
                                          "May",
                                          "Jun",
                                          "Jul",
                                          "Aug",
                                          "Sep",
                                          "Oct",
                                          "Nov",
                                          "Dec",
                                        ];
                                        return GestureDetector(
                                          // Item bulan yang bisa ditekan.
                                          onTap: () {
                                            // Aksi saat bulan dipilih.
                                            setModalState(() {
                                              // Update tampilan dialog.
                                              focusedDay = DateTime(
                                                // Ubah bulan fokus sesuai pilihan user.
                                                focusedDay
                                                    .year, // Tetap di tahun yang sedang aktif.
                                                index +
                                                    1, // Index 0 berarti Januari, jadi ditambah 1.
                                              ); // Menutup blok kode.
                                              showMonthPicker =
                                                  false; // Kembali ke kalender harian setelah bulan dipilih.
                                            });
                                          }, // Menutup blok kode.
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 0.5,
                                            ),
                                            constraints: const BoxConstraints(
                                              minHeight: 48,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  focusedDay.month ==
                                                      index +
                                                          1 // Cek apakah bulan ini sedang aktif.
                                                  ? primaryBlue // Warna aktif untuk bulan terpilih.
                                                  : Colors
                                                        .transparent, // Warna transparan untuk bulan lain.
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    3,
                                                  ), // Sudut item bulan.
                                            ),
                                            child: Center(
                                              child: Text(
                                                // Menampilkan teks pada UI.
                                                months[index], // Tampilkan nama bulan.
                                                style: TextStyle(
                                                  color:
                                                      focusedDay.month ==
                                                          index +
                                                              1 // Cek apakah bulan aktif.
                                                      ? Colors
                                                            .white // Teks putih untuk bulan aktif.
                                                      : Colors
                                                            .black, // Teks hitam untuk bulan lain.
                                                  fontWeight: FontWeight
                                                      .bold, // Teks bulan dibuat tebal.
                                                ),
                                              ),
                                            ),
                                          ),
                                        ); // Menutup blok kode.
                                      }, // Menutup blok kode.
                                    ) // Menutup blok kode.
                                  : TableCalendar(
                                      // Mode kalender harian untuk memilih check-in dan check-out.
                                      headerVisible:
                                          false, // Header bawaan disembunyikan karena sudah pakai header custom.
                                      firstDay: DateTime(
                                        2020,
                                      ), // Batas tanggal paling awal.
                                      lastDay: DateTime(
                                        2030,
                                      ), // Batas tanggal paling akhir.
                                      enabledDayPredicate: (day) {
                                        // Menentukan tanggal mana yang bisa dipilih.
                                        final today =
                                            DateTime.now(); // Ambil tanggal hari ini.
                                        final currentDate = DateTime(
                                          // Menyimpan nilai final.
                                          today.year,
                                          today.month,
                                          today.day,
                                        ); // Menutup blok kode.
                                        return !day.isBefore(
                                          currentDate,
                                        ); // Hanya tanggal hari ini dan masa depan yang aktif.
                                      }, // Menutup blok kode.
                                      focusedDay:
                                          focusedDay.isBefore(
                                            DateTime(2020),
                                          ) // Cek agar tanggal fokus tidak kurang dari batas awal.
                                          ? DateTime(
                                              2020,
                                            ) // Pakai batas awal jika focusedDay terlalu lama.
                                          : focusedDay, // Pakai tanggal fokus saat ini.
                                      rangeStartDay:
                                          tempCheckIn, // Tanggal awal range/check-in sementara.
                                      rangeEndDay:
                                          tempCheckOut, // Tanggal akhir range/check-out sementara.
                                      rangeSelectionMode: RangeSelectionMode
                                          .toggledOn, // Aktifkan mode range selection.
                                      selectedDayPredicate: (day) {
                                        // Tidak memakai selected day tunggal.
                                        return false; // Semua highlight dipakai dari rangeStart dan rangeEnd.
                                      }, // Menutup blok kode.
                                      calendarBuilders: CalendarBuilders(
                                        // Custom tampilan tanggal di kalender.
                                        defaultBuilder: (context, day, focusedDay) {
                                          return Center(
                                            // Mengembalikan nilai dari fungsi.
                                            child: SizedBox(
                                              width: 32,
                                              height: 32,
                                              child: Center(
                                                child: Text(
                                                  '${day.day}',
                                                ), // Menampilkan teks pada UI.
                                              ),
                                            ),
                                          ); // Menutup blok kode.
                                        }, // Menutup blok kode.
                                        selectedBuilder:
                                            (context, day, focusedDay) {
                                              return Center(
                                                // Mengembalikan nilai dari fungsi.
                                                child: Container(
                                                  width: 32,
                                                  height: 32,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: primaryBlue,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    // Menampilkan teks pada UI.
                                                    '${day.day}',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ); // Menutup blok kode.
                                            }, // Menutup blok kode.
                                        todayBuilder: (context, day, focusedDay) {
                                          return Center(
                                            // Mengembalikan nilai dari fungsi.
                                            child: Container(
                                              width: 32,
                                              height: 32,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: secondaryBlue,
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                              child: Text(
                                                // Menampilkan teks pada UI.
                                                '${day.day}',
                                                style: const TextStyle(
                                                  color: primaryBlue,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ); // Menutup blok kode.
                                        }, // Menutup blok kode.
                                        rangeStartBuilder:
                                            (context, day, focusedDay) {
                                              return Center(
                                                // Mengembalikan nilai dari fungsi.
                                                child: Container(
                                                  width: 32,
                                                  height: 32,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: primaryBlue,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    // Menampilkan teks pada UI.
                                                    '${day.day}',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ); // Menutup blok kode.
                                            }, // Menutup blok kode.
                                        rangeEndBuilder:
                                            (context, day, focusedDay) {
                                              return Center(
                                                // Mengembalikan nilai dari fungsi.
                                                child: Container(
                                                  width: 32,
                                                  height: 32,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: primaryBlue,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    // Menampilkan teks pada UI.
                                                    '${day.day}',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ); // Menutup blok kode.
                                            }, // Menutup blok kode.
                                      ),
                                      calendarStyle: CalendarStyle(
                                        disabledTextStyle: TextStyle(
                                          color: Colors.grey.shade400,
                                        ),
                                        rangeHighlightColor: secondaryBlue,
                                        rangeHighlightScale: 1.4,
                                        withinRangeDecoration: BoxDecoration(
                                          color: Colors.transparent,
                                        ),
                                        withinRangeTextStyle: const TextStyle(
                                          color: Colors.black,
                                        ),
                                        selectedDecoration: BoxDecoration(
                                          color: primaryBlue,
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        selectedTextStyle: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        todayDecoration: BoxDecoration(
                                          color: secondaryBlue,
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        todayTextStyle: const TextStyle(
                                          color: primaryBlue,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      onDaySelected: (selectedDay, focusedDay) {
                                        // Dipanggil saat user memilih tanggal.
                                        setModalState(() {
                                          // Update tanggal sementara di dalam dialog.
                                          if (tempCheckIn ==
                                                  null || // Jika belum ada check-in.
                                              tempCheckOut != null) {
                                            // Atau range sebelumnya sudah lengkap.
                                            tempCheckIn =
                                                selectedDay; // Jadikan tanggal yang dipilih sebagai check-in baru.
                                            tempCheckOut =
                                                null; // Kosongkan check-out agar user memilih akhir range lagi.
                                          } else {
                                            // Jika check-in sudah ada dan check-out belum dipilih.
                                            if (selectedDay.isAfter(
                                              // Cek apakah tanggal kedua setelah check-in.
                                              tempCheckIn!, // Tanggal check-in sementara.
                                            )) {
                                              // Jika tanggal valid sebagai check-out.
                                              tempCheckOut =
                                                  selectedDay; // Simpan sebagai check-out.
                                            } else {
                                              // Jika user memilih tanggal sebelum/sama dengan check-in.
                                              tempCheckIn =
                                                  selectedDay; // Reset check-in ke tanggal baru.
                                              tempCheckOut =
                                                  null; // Kosongkan check-out.
                                            } // Menutup blok kode.
                                          } // Menutup blok kode.
                                        });
                                      }, // Menutup blok kode.
                                    ),
                            ),
                          ], // Menutup blok kode.
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ), // Mendeklarasikan nilai atau constructor konstan.
                    Row(
                      // Baris tombol aksi date picker.
                      mainAxisAlignment: MainAxisAlignment
                          .center, // Tombol ditempatkan di tengah.
                      children: [
                        // Daftar tombol Cancel dan Apply.
                        SizedBox(
                          // Ukuran tetap untuk tombol Cancel.
                          width: 84, // Lebar tombol Cancel.
                          height: 42, // Tinggi tombol Cancel.
                          child: TextButton(
                            // Tombol untuk membatalkan pilihan tanggal.
                            onPressed: () {
                              // Aksi saat Cancel ditekan.
                              Navigator.pop(
                                context,
                              ); // Tutup dialog tanpa menyimpan tanggal sementara.
                            }, // Menutup blok kode.
                            child: const Text(
                              // Menampilkan teks pada UI.
                              "Cancel",
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 8,
                        ), // Spasi antara tombol Cancel dan Apply.
                        SizedBox(
                          // Ukuran tetap untuk tombol Apply.
                          width: 100, // Lebar tombol Apply.
                          height: 42, // Tinggi tombol Apply.
                          child: ElevatedButton(
                            // Tombol untuk menyimpan pilihan tanggal.
                            style: ElevatedButton.styleFrom(
                              // Style tombol Apply.
                              backgroundColor:
                                  primaryBlue, // Warna tombol Apply.
                              shape: RoundedRectangleBorder(
                                // Bentuk tombol Apply.
                                borderRadius: BorderRadius.circular(
                                  8,
                                ), // Sudut tombol membulat.
                              ),
                            ),
                            onPressed: () {
                              // Aksi saat Apply ditekan.
                              setState(() {
                                // Simpan pilihan tanggal ke state halaman booking.
                                checkIn =
                                    tempCheckIn; // Simpan check-in dari pilihan sementara.
                                checkOut =
                                    tempCheckOut; // Simpan check-out dari pilihan sementara.
                                bookingError =
                                    null; // Hapus pesan error booking setelah tanggal dipilih.
                              });
                              Navigator.pop(
                                context,
                              ); // Tutup dialog setelah pilihan disimpan.
                            }, // Menutup blok kode.
                            child: const Text(
                              // Menampilkan teks pada UI.
                              "Apply",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ], // Menutup blok kode.
                    ),
                  ], // Menutup blok kode.
                ),
              ); // Menutup blok kode.
            }, // Menutup blok kode.
          ),
        ); // Menutup blok kode.
      }, // Menutup blok kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  String formatDate(DateTime? date) {
    if (date == null) {
      // Mengecek kondisi tertentu.
      return ""; // Mengembalikan nilai dari fungsi.
    } // Menutup blok kode.
    return DateFormat(
      'dd MMM yyyy',
    ).format(date); // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  Widget _sectionHeader(IconData icon, String title) {
    // Membuat widget tampilan.
    return Row(
      // Mengembalikan nilai dari fungsi.
      children: [
        Icon(icon, size: 16, color: primaryBlue), // Menampilkan ikon pada UI.
        const SizedBox(
          width: 5,
        ), // Mendeklarasikan nilai atau constructor konstan.
        Text(
          // Menampilkan teks pada UI.
          title,
          style: const TextStyle(
            color: primaryBlue,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ], // Menutup blok kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  Future<void> handleBooking() async {
    // Menjalankan proses asynchronous booking.
    if (checkIn == null || checkOut == null) {
      // Mengecek kondisi tertentu.
      setState(() {
        // Memperbarui state tampilan.
        bookingError =
            "Please select check-in and check-out dates first."; // Mengolah data booking.
      });
      return;
    } // Menutup blok kode.

    if (roomTypes.isEmpty) {
      // Mengecek kondisi tertentu.
      setState(() {
        // Memperbarui state tampilan.
        bookingError =
            "No room types available for this selection."; // Mengolah data booking.
      });
      return;
    } // Menutup blok kode.

    setState(() {
      // Memperbarui state tampilan.
      isBooking = true; // Mengolah data booking.
      bookingError = null; // Mengolah data booking.
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    ); // Menutup blok kode.

    try {
      // Memulai blok penanganan error.
      final selectedAddons = addons
          .where((a) => a.qty > 0)
          .toList(); // Menyimpan nilai final.
      final selectedRoomTypeData =
          roomTypes[selectedRoomType]; // Menyimpan nilai final.

      if (selectedRoomTypeData.availableRooms <= 0) {
        // Mengecek kondisi tertentu.
        throw Exception("${selectedRoomTypeData.name} is sold out.");
      } // Menutup blok kode.

      if (selectedRoomTypeData.sampleRoomId == 0) {
        // Mengecek kondisi tertentu.
        throw Exception("No room available for ${selectedRoomTypeData.name}");
      } // Menutup blok kode.

      final response = await BookingClient.create(
        // Menyimpan nilai final.
        roomId: selectedRoomTypeData.sampleRoomId,
        checkIn: checkIn!,
        checkOut: checkOut!,
        guestTotal: guestTotal,
        selectedAddons: selectedAddons,
      ); // Menutup blok kode.

      if (mounted) Navigator.pop(context); // Mengecek kondisi tertentu.

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Mengecek kondisi tertentu.
        final data = json.decode(response.body); // Menyimpan nilai final.
        final bookingData = data['data']; // Menyimpan nilai final.

        if (mounted) {
          // Mengecek kondisi tertentu.
          Navigator.push(
            // Mengatur navigasi halaman.
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutPage(
                bookingId: bookingData['id'], // Mengolah data booking.
                bookingCode:
                    bookingData['booking_code'], // Mengolah data booking.
                roomName: selectedRoomTypeData.name,
                nights: nights,
                roomPrice: selectedRoomTypeData.minPrice * nights,
                addonPrice: addonTotal,
                totalPrice: totalPrice,
                checkIn: checkIn!,
                checkOut: checkOut!,
                selectedAddons: selectedAddons,
                hotelName: currentHotel?.name ?? "Hotel",
                hotelAddress: currentHotel?.address ?? "",
                hotelThumbnail: currentHotel?.thumbnail,
              ),
            ),
          ); // Menutup blok kode.
        } // Menutup blok kode.
      } else {
        if (mounted) {
          // Mengecek kondisi tertentu.
          setState(() {
            // Memperbarui state tampilan.
            bookingError = _messageFromResponse(
              response.body,
            ); // Mengolah data booking.
          });
        } // Menutup blok kode.
      } // Menutup blok kode.
    } catch (e) {
      if (mounted) Navigator.pop(context); // Mengecek kondisi tertentu.
      if (mounted) {
        // Mengecek kondisi tertentu.
        setState(() {
          // Memperbarui state tampilan.
          bookingError = _cleanErrorMessage(e); // Mengolah data booking.
        });
      } // Menutup blok kode.
    } finally {
      if (mounted) {
        // Mengecek kondisi tertentu.
        setState(() {
          // Memperbarui state tampilan.
          isBooking = false; // Mengolah data booking.
        });
      } // Menutup blok kode.
    } // Menutup blok kode.
  } // Menutup blok kode.

  String _messageFromResponse(String body) {
    try {
      // Memulai blok penanganan error.
      final decoded = json.decode(body); // Menyimpan nilai final.
      if (decoded is Map<String, dynamic>) {
        // Mengecek kondisi tertentu.
        final message = decoded['message']
            ?.toString(); // Menyimpan nilai final.
        if (message != null && message.isNotEmpty)
          return message; // Mengecek kondisi tertentu.

        final errors = decoded['errors']; // Menyimpan nilai final.
        if (errors is Map && errors.isNotEmpty) {
          // Mengecek kondisi tertentu.
          final firstError = errors.values.first; // Menyimpan nilai final.
          if (firstError is List && firstError.isNotEmpty) {
            // Mengecek kondisi tertentu.
            return firstError.first
                .toString(); // Mengembalikan nilai dari fungsi.
          } // Menutup blok kode.
          if (firstError is String && firstError.isNotEmpty)
            return firstError; // Mengecek kondisi tertentu.
        } // Menutup blok kode.
      } // Menutup blok kode.
    } catch (_) {
      // Fall through to generic text below.
    } // Menutup blok kode.

    return "Failed to create booking. Please try again."; // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  String _cleanErrorMessage(Object error) {
    final text = error.toString().replaceFirst(
      'Exception: ',
      '',
    ); // Menyimpan nilai final.
    if (text.trim().startsWith('{'))
      return _messageFromResponse(text); // Mengecek kondisi tertentu.
    return text.replaceFirst('Error: ', ''); // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  Widget build(BuildContext context) {
    // Membuat widget tampilan.
    return Scaffold(
      // Mengembalikan nilai dari fungsi.
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 48,
        title: const Text(
          // Menampilkan teks pada UI.
          "Request To Book",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            ) //DAFTAR ISI HOTEL SCROLL
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hotel Info
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child:
                                  currentHotel?.thumbnail != null &&
                                      currentHotel!.thumbnail!.isNotEmpty
                                  ? Image.network(
                                      currentHotel!.thumbnail!,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              // Mengembalikan nilai dari fungsi.
                                              width: 56,
                                              height: 56,
                                              color: Colors.grey.shade300,
                                              child: const Icon(
                                                // Menampilkan ikon pada UI.
                                                Icons.hotel,
                                                size: 26,
                                              ),
                                            ); // Menutup blok kode.
                                          }, // Menutup blok kode.
                                    ) // Menutup blok kode.
                                  : Container(
                                      width: 56,
                                      height: 56,
                                      color: Colors.grey.shade300,
                                      child: const Icon(
                                        Icons.hotel,
                                        size: 26,
                                      ), // Menampilkan ikon pada UI.
                                    ),
                            ),
                            const SizedBox(
                              width: 9,
                            ), // Mendeklarasikan nilai atau constructor konstan.
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    // Menampilkan teks pada UI.
                                    currentHotel?.name ?? "Loading hotel...",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 3,
                                  ), // Mendeklarasikan nilai atau constructor konstan.
                                  Row(
                                    children: [
                                      const Icon(
                                        // Mendeklarasikan nilai atau constructor konstan.
                                        Icons.location_on_outlined,
                                        size: 12,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(
                                        width: 2,
                                      ), // Mendeklarasikan nilai atau constructor konstan.
                                      Expanded(
                                        child: Text(
                                          // Menampilkan teks pada UI.
                                          currentHotel?.address ??
                                              "Loading address...",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ], // Menutup blok kode.
                                  ),
                                ], // Menutup blok kode.
                              ),
                            ),
                          ], // Menutup blok kode.
                        ),
                        const SizedBox(
                          height: 18,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        // Date Section
                        _sectionHeader(Icons.calendar_today_outlined, "Date"),
                        const SizedBox(
                          height: 10,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: pickDateRange,
                                child: Container(
                                  height: 66,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF5F5F5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Row(
                                        // Mendeklarasikan nilai atau constructor konstan.
                                        children: [
                                          Icon(
                                            // Menampilkan ikon pada UI.
                                            Icons.calendar_month_outlined,
                                            size: 14,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            // Menampilkan teks pada UI.
                                            "Check - In",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ], // Menutup blok kode.
                                      ),
                                      if (checkIn != null) ...[
                                        // Mengecek kondisi tertentu.
                                        const SizedBox(
                                          height: 6,
                                        ), // Mendeklarasikan nilai atau constructor konstan.
                                        Text(
                                          // Menampilkan teks pada UI.
                                          formatDate(checkIn),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ], // Menutup blok kode.
                                    ], // Menutup blok kode.
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 10,
                            ), // Mendeklarasikan nilai atau constructor konstan.
                            Expanded(
                              child: GestureDetector(
                                onTap: pickDateRange,
                                child: Container(
                                  height: 66,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF5F5F5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Row(
                                        // Mendeklarasikan nilai atau constructor konstan.
                                        children: [
                                          Icon(
                                            // Menampilkan ikon pada UI.
                                            Icons.calendar_month_outlined,
                                            size: 14,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            // Menampilkan teks pada UI.
                                            "Check - Out",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ], // Menutup blok kode.
                                      ),
                                      if (checkOut != null) ...[
                                        // Mengecek kondisi tertentu.
                                        const SizedBox(
                                          height: 6,
                                        ), // Mendeklarasikan nilai atau constructor konstan.
                                        Text(
                                          // Menampilkan teks pada UI.
                                          formatDate(checkOut),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ], // Menutup blok kode.
                                    ], // Menutup blok kode.
                                  ),
                                ),
                              ),
                            ),
                          ], // Menutup blok kode.
                        ),
                        const SizedBox(
                          height: 10,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: primaryBlue,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              // Menampilkan teks pada UI.
                              "$nights Nights Selected",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 16,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        if (bookingError != null) ...[
                          // Mengecek kondisi tertentu.
                          InlineErrorBox(
                            message: bookingError!,
                          ), // Mengolah data booking.
                          const SizedBox(
                            height: 16,
                          ), // Mendeklarasikan nilai atau constructor konstan.
                        ], // Menutup blok kode.
                        // Guest Section
                        _sectionHeader(Icons.people_outline, "Guest"),
                        const SizedBox(
                          height: 10,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xffF5F5F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: guestTotal,
                              isExpanded: true,
                              items: [1, 2, 3, 4, 5, 6].map((value) {
                                return DropdownMenuItem(
                                  // Mengembalikan nilai dari fungsi.
                                  value: value,
                                  child: Text(
                                    // Menampilkan teks pada UI.
                                    "$value Guest${value > 1 ? 's' : ''}",
                                  ),
                                ); // Menutup blok kode.
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  // Memperbarui state tampilan.
                                  guestTotal = value ?? 2;
                                  bookingError = null; // Mengolah data booking.
                                });
                                loadData();
                              }, // Menutup blok kode.
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 16,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        // Room Type Section
                        _sectionHeader(Icons.bed_outlined, "Room Type"),
                        const SizedBox(
                          height: 10,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        ListView.builder(
                          itemCount: roomTypes.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return RoomTypeCard(
                              // Mengembalikan nilai dari fungsi.
                              roomType: roomTypes[index],
                              isSelected: selectedRoomType == index,
                              onTap: () {
                                setState(() {
                                  // Memperbarui state tampilan.
                                  selectedRoomType = index;
                                  bookingError = null; // Mengolah data booking.
                                });
                              }, // Menutup blok kode.
                              onUnavailableTap: () {
                                final roomType =
                                    roomTypes[index]; // Menyimpan nilai final.
                                setState(() {
                                  // Memperbarui state tampilan.
                                  bookingError =
                                      roomType.availableRooms <=
                                          0 // Mengolah data booking.
                                      ? "${roomType.name} is sold out."
                                      : "${roomType.name} cannot fit $guestTotal guests.";
                                });
                              }, // Menutup blok kode.
                              guestTotal: guestTotal,
                            ); // Menutup blok kode.
                          }, // Menutup blok kode.
                        ),
                        const SizedBox(
                          height: 8,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        // Add-on Section
                        _sectionHeader(Icons.add_circle_outline, "Add-on"),
                        const SizedBox(
                          height: 10,
                        ), // Mendeklarasikan nilai atau constructor konstan.
                        ListView.builder(
                          itemCount: addons.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return AddonCard(
                              // Mengembalikan nilai dari fungsi.
                              addon: addons[index],
                              onAdd: () {
                                setState(() {
                                  // Memperbarui state tampilan.
                                  addons[index].qty++;
                                });
                              }, // Menutup blok kode.
                              onRemove: () {
                                if (addons[index].qty > 0) {
                                  // Mengecek kondisi tertentu.
                                  setState(() {
                                    // Memperbarui state tampilan.
                                    addons[index].qty--;
                                  });
                                } // Menutup blok kode.
                              }, // Menutup blok kode.
                            ); // Menutup blok kode.
                          }, // Menutup blok kode.
                        ),
                      ], // Menutup blok kode.
                    ),
                  ),
                ),
                // Bottom Bar
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 10,
                        color: Colors.black.withValues(alpha: 0.05),
                      ),
                    ], // Menutup blok kode.
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            // Mendeklarasikan nilai atau constructor konstan.
                            "Total Price",
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                          Text(
                            // Menampilkan teks pada UI.
                            currency.format(totalPrice),
                            style: const TextStyle(
                              color: orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ], // Menutup blok kode.
                      ),
                      SizedBox(
                        width: 124,
                        height: 42,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: isBooking
                              ? null
                              : handleBooking, // Mengolah data booking.
                          child:
                              isBooking // Mengolah data booking.
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ) // Menutup blok kode.
                              : const Text(
                                  // Menampilkan teks pada UI.
                                  "Booking", // Mengolah data booking.
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                        ),
                      ),
                    ], // Menutup blok kode.
                  ),
                ),
              ], // Menutup blok kode.
            ),
    ); // Menutup blok kode.
  } // Menutup blok kode.
} // Menutup blok kode.
