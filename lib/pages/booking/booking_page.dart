// Halaman ini menangani alur utama pemilihan tanggal, tamu, tipe kamar, add-on, lalu membuat booking.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/addon_model.dart';
import '../../models/hotel_model.dart';
import '../../models/room_type_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/addon_card.dart';
import '../../widgets/inline_error_box.dart';
import '../../widgets/room_type_card.dart';
import '../../client/addon_client.dart';
import '../../client/booking_client.dart';
import '../../client/hotel_client.dart';
import '../../client/room_type_client.dart';

import 'checkout_page.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({
    super.key,
    required this.hotelId,
    this.initialRoomTypeId,
    this.initialGuestTotal,
  });

  final int hotelId; // Hotel yang sedang dipesan dan menjadi sumber room type.
  final int? initialRoomTypeId; // Tipe kamar awal saat user datang dari RoomDetailPage.
  final int? initialGuestTotal; // Jumlah tamu awal berdasarkan kapasitas kamar dari RoomDetailPage.

  // Membuat state untuk menyimpan dan mengatur perubahan data di halaman booking.
  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  bool showMonthPicker = false; // Menentukan dialog tanggal sedang menampilkan kalender harian atau picker bulan.

  DateTime focusedDay = DateTime.now(); // Bulan/tahun yang sedang aktif di kalender.
  static const Color primaryBlue =
      AppColors.primary;
  static const Color secondaryBlue =
      AppColors.secondary;
  static const Color orange = Color(
    0xffD96B2C,
  );

  int guestTotal = 2; // Jumlah tamu yang dipakai untuk memfilter kapasitas room type.

  DateTime? checkIn; // Tanggal mulai menginap yang dipilih user.
  DateTime? checkOut; // Tanggal selesai menginap yang dipilih user.

  List<RoomTypeModel> roomTypes = []; // Room type hotel yang cocok dengan jumlah tamu.
  int selectedRoomType = 0; // Index room type yang sedang dipilih di list.
  List<AddonModel> addons = []; // Add-on yang bisa ditambahkan ke booking.
  HotelModel? currentHotel; // Detail hotel untuk header halaman booking.
  bool isLoading = true; // Status loading data hotel, room type, dan add-on.
  bool isBooking = false; // Status submit booking agar tombol tidak diklik berulang.
  String? bookingError; // Pesan validasi atau error API yang ditampilkan ke user.

  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Mengatur nilai awal halaman saat pertama kali dibuka.
  @override
  void initState() {
    super.initState();
    final initialGuestTotal =
        widget.initialGuestTotal;
    if (initialGuestTotal != null) {
      // Kapasitas dari RoomDetailPage dibatasi ke rentang pilihan guest yang tersedia di dropdown.
      guestTotal = initialGuestTotal < 1
          ? 1
          : initialGuestTotal > 6
          ? 6
          : initialGuestTotal;
    }
    loadData();
  }

  // Mengambil data hotel, tipe kamar, dan add-on dari backend.
  Future<void> loadData() async {
    // Mengambil data utama halaman booking secara paralel supaya halaman cepat siap dipakai.
    setState(() {
      isLoading = true;
    });

    try {
      final results = await Future.wait([
        RoomTypeClient.getRoomTypesByHotel(widget.hotelId),
        AddonClient.fetchAll(),
        HotelClient.getHotel(widget.hotelId),
      ]);

      final roomTypesData =
          results[0] as List<RoomTypeModel>;
      final addonsData =
          results[1] as List<AddonModel>;
      final hotelData = results[2] as HotelModel?;

      final roomTypesForGuests = roomTypesData.where((rt) {
        // User hanya boleh memilih room type yang kapasitasnya cukup untuk jumlah tamu.
        return rt.capacity >= guestTotal;
      }).toList();

      final preferredIndex = roomTypesForGuests.indexWhere((roomType) {
        // Jika datang dari RoomDetailPage, pilih room type yang sama selama masih tersedia.
        return roomType.id ==
                widget.initialRoomTypeId &&
            roomType.availableRooms > 0 &&
            roomType.sampleRoomId != 0;
      });
      final firstAvailableIndex = roomTypesForGuests.indexWhere(
        // Fallback jika room type awal tidak tersedia: pilih room type tersedia pertama.
        (roomType) => roomType.availableRooms > 0 && roomType.sampleRoomId != 0,
      );

      setState(() {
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
                .isEmpty
            ? "No rooms available for $guestTotal guests. Please reduce number of guests."
            : firstAvailableIndex == -1
            ? "All room types are sold out for this hotel."
            : null;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        bookingError =
            "Failed to load booking data. Please try again.";
      });
    }
  }

  // Menghitung jumlah malam berdasarkan tanggal check-in dan check-out.
  int get nights {
    // Jumlah malam hanya valid jika check-in dan check-out sudah lengkap.
    if (checkIn == null || checkOut == null) {
      return 0;
    }

    final diff = checkOut!
        .difference(checkIn!)
        .inDays;
    return diff < 1 ? 0 : diff;
  }

  // Menghitung total harga add-on yang dipilih user.
  int get addonTotal {
    // Total add-on dihitung dari harga tiap add-on dikali quantity yang dipilih user.
    int total = 0;
    for (final addon in addons) {
      total += addon.price * addon.qty;
    }
    return total;
  }

  // Menghitung total harga kamar dan add-on sebelum masuk checkout.
  int get totalPrice {
    // Total sementara dipakai di bottom bar sebelum booking dikirim ke backend.
    if (roomTypes.isEmpty) return 0;
    final roomTotal =
        roomTypes[selectedRoomType].minPrice * (nights == 0 ? 1 : nights);
    return roomTotal + addonTotal;
  }

  // Menampilkan dialog kalender untuk memilih rentang tanggal booking.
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
                      "Select Date",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 14,
                    ),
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
                                        );
                                      } else {
                                        // Jika sedang kalender harian, tombol kiri mundur satu bulan.
                                        focusedDay = DateTime(
                                          // Membuat tanggal fokus baru.
                                          focusedDay
                                              .year, // Pertahankan tahun aktif.
                                          focusedDay.month -
                                              1, // Mundur satu bulan.
                                        );
                                      }
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.chevron_left,
                                  ),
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
                                  },
                                  child: Text(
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
                                        );
                                      } else {
                                        // Jika sedang kalender harian, tombol kanan maju satu bulan.
                                        focusedDay = DateTime(
                                          // Membuat tanggal fokus baru.
                                          focusedDay
                                              .year, // Pertahankan tahun aktif.
                                          focusedDay.month +
                                              1, // Maju satu bulan.
                                        );
                                      }
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.chevron_right,
                                  ),
                                ),
                              ],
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
                                              );
                                              showMonthPicker =
                                                  false; // Kembali ke kalender harian setelah bulan dipilih.
                                            });
                                          },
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
                                        );
                                      },
                                    )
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
                                          today.year,
                                          today.month,
                                          today.day,
                                        );
                                        return !day.isBefore(
                                          currentDate,
                                        ); // Hanya tanggal hari ini dan masa depan yang aktif.
                                      },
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
                                      },
                                      calendarBuilders: CalendarBuilders(
                                        // Custom tampilan tanggal di kalender.
                                        defaultBuilder: (context, day, focusedDay) {
                                          // Tampilan default untuk tanggal biasa yang tidak dipilih.
                                          return Center(
                                            child: SizedBox(
                                              width: 32,
                                              height: 32,
                                              child: Center(
                                                child: Text(
                                                  '${day.day}',
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        selectedBuilder:
                                            (context, day, focusedDay) {
                                              // Tampilan tanggal yang sedang dipilih.
                                              return Center(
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
                                                    '${day.day}',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                        todayBuilder: (context, day, focusedDay) {
                                          // Tampilan khusus untuk tanggal hari ini.
                                          return Center(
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
                                                '${day.day}',
                                                style: const TextStyle(
                                                  color: primaryBlue,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        rangeStartBuilder:
                                            (context, day, focusedDay) {
                                              // Tampilan tanggal awal menginap/check-in.
                                              return Center(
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
                                                    '${day.day}',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                        rangeEndBuilder:
                                            (context, day, focusedDay) {
                                              // Tampilan tanggal akhir menginap/check-out.
                                              return Center(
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
                                                    '${day.day}',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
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
                                        // Saat user menekan tanggal, simpan dulu ke state sementara dialog.
                                        // Tanggal baru benar-benar masuk ke halaman booking setelah tombol Apply ditekan.
                                        setModalState(() {
                                          if (tempCheckIn ==
                                                  null || // Kalau check-in belum dipilih, tanggal ini menjadi awal menginap.
                                              tempCheckOut != null) {
                                            // Kalau check-in dan check-out sebelumnya sudah lengkap,
                                            // pilihan baru dianggap memulai rentang booking baru dari awal.
                                            tempCheckIn =
                                                selectedDay; // Simpan tanggal yang dipilih sebagai check-in sementara.
                                            tempCheckOut =
                                                null; // Hapus check-out lama agar user memilih tanggal selesai menginap lagi.
                                          } else {
                                            // Kalau check-in sudah dipilih dan check-out belum dipilih,
                                            // tanggal kedua diproses sebagai kandidat check-out.
                                            if (selectedDay.isAfter(
                                              // Check-out harus berada setelah tanggal check-in.
                                              tempCheckIn!, // Tanggal check-in sementara yang sedang dipakai sebagai pembanding.
                                            )) {
                                              tempCheckOut =
                                                  selectedDay; // Karena tanggalnya valid, simpan sebagai check-out sementara.
                                            } else {
                                              // Kalau user memilih tanggal yang sama atau sebelum check-in,
                                              // pilihan itu dianggap sebagai koreksi check-in, bukan check-out.
                                              tempCheckIn =
                                                  selectedDay; // Reset check-in ke tanggal baru yang dipilih user.
                                              tempCheckOut =
                                                  null; // Check-out dikosongkan supaya user memilih akhir rentang lagi.
                                            }
                                          }
                                        });
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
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
                            // Tombol Cancel hanya menutup dialog dan membuang perubahan tanggal sementara.
                            onPressed: () {
                              Navigator.pop(
                                context,
                              ); // Tutup dialog tanpa menyimpan tanggal sementara.
                            },
                            child: const Text(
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
                            // Tombol Apply memindahkan pilihan sementara ke state utama halaman booking.
                            style: ElevatedButton.styleFrom(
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
                              setState(() {
                                // Simpan check-in dan check-out yang dipilih di dialog ke halaman booking.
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
                            },
                            child: const Text(
                              "Apply",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Mengubah DateTime menjadi teks tanggal yang mudah dibaca user.
  String formatDate(DateTime? date) {
    // Helper tampilan tanggal di kartu check-in/check-out.
    if (date == null) {
      return "";
    }
    return DateFormat(
      'dd MMM yyyy',
    ).format(date);
  }

  // Membuat header kecil untuk setiap bagian form booking.
  Widget _sectionHeader(IconData icon, String title) {
    // Header kecil untuk memisahkan section Date, Guest, Room Type, dan Add-on.
    return Row(
      children: [
        Icon(icon, size: 16, color: primaryBlue),
        const SizedBox(
          width: 5,
        ),
        Text(
          title,
          style: const TextStyle(
            color: primaryBlue,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // Memvalidasi input lalu mengirim data booking ke backend.
  Future<void> handleBooking() async {
    // Submit booking setelah user memilih tanggal, tamu, room type, dan add-on.
    if (checkIn == null || checkOut == null) {
      setState(() {
        bookingError =
            "Please select check-in and check-out dates first.";
      });
      return;
    }

    if (roomTypes.isEmpty) {
      // Booking tidak bisa dibuat jika filter tamu membuat semua room type tidak tersedia.
      setState(() {
        bookingError =
            "No room types available for this selection.";
      });
      return;
    }

    setState(() {
      // Kunci tombol booking dan bersihkan error lama selama request berjalan.
      isBooking = true;
      bookingError = null;
    });

    showDialog(
      // Loading modal menjaga user tetap di halaman saat booking dikirim ke API.
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final selectedAddons = addons
          .where((a) => a.qty > 0)
          .toList();
      final selectedRoomTypeData =
          roomTypes[selectedRoomType];

      if (selectedRoomTypeData.availableRooms <= 0) {
        // Guard tambahan kalau stok berubah setelah data halaman pertama kali dimuat.
        throw Exception("${selectedRoomTypeData.name} is sold out.");
      }

      if (selectedRoomTypeData.sampleRoomId == 0) {
        // Backend membutuhkan room_id nyata, bukan hanya room_type_id.
        throw Exception("No room available for ${selectedRoomTypeData.name}");
      }

      final response = await BookingClient.create(
        roomId: selectedRoomTypeData.sampleRoomId,
        checkIn: checkIn!,
        checkOut: checkOut!,
        guestTotal: guestTotal,
        selectedAddons: selectedAddons,
      );

      if (mounted) Navigator.pop(context);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Booking berhasil dibuat, lanjutkan ke checkout untuk memilih metode pembayaran.
        final data = json.decode(response.body);
        final bookingData = data['data'];

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutPage(
                bookingId: bookingData['id'],
                bookingCode:
                    bookingData['booking_code'],
                pdfReceipt: bookingData['pdf_receipt']?.toString(),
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
          );
        }
      } else {
        // Respons gagal dari backend diterjemahkan menjadi pesan yang bisa dibaca user.
        if (mounted) {
          setState(() {
            bookingError = _messageFromResponse(
              response.body,
            );
          });
        }
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        setState(() {
          bookingError = _cleanErrorMessage(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
        });
      }
    }
  }

  // Mengambil pesan error dari response backend agar bisa ditampilkan ke user.
  String _messageFromResponse(String body) {
    // Mengambil pesan error backend dari format message atau errors[field].
    try {
      final decoded = json.decode(body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']
            ?.toString();
        if (message != null && message.isNotEmpty)
          return message;

        final errors = decoded['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first
                .toString();
          }
          if (firstError is String && firstError.isNotEmpty)
            return firstError;
        }
      }
    } catch (_) {
      // Fall through to generic text below.
    }

    return "Failed to create booking. Please try again.";
  }

  // Membersihkan format error lokal sebelum ditampilkan di halaman.
  String _cleanErrorMessage(Object error) {
    // Error lokal dan error JSON backend dibuat seragam sebelum ditampilkan.
    final text = error.toString().replaceFirst(
      'Exception: ',
      '',
    );
    if (text.trim().startsWith('{'))
      return _messageFromResponse(text);
    return text.replaceFirst('Error: ', '');
  }

  // Menyusun seluruh tampilan halaman booking.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // AppBar menampilkan judul halaman proses booking.
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 48,
        title: const Text(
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
            ) // LOADING SAAT DATA HOTEL, ROOM TYPE, DAN ADD-ON SEDANG DIAMBIL
          : Column( // DAFTAR ISI HALAMAN BOOKING SETELAH DATA BERHASIL DIMUAT
              children: [
                Expanded(
                  child: SingleChildScrollView( // AREA SCROLL UNTUK ISI BOOKING AGAR SEMUA SECTION BISA DIBACA
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Menampilkan ringkasan hotel yang sedang dipesan.
                        Row( // BAGIAN INFORMASI HOTEL YANG SEDANG DIBOOKING
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child:
                                  currentHotel?.thumbnail != null &&
                                      currentHotel!.thumbnail!.isNotEmpty
                                  // Gambar hotel dari backend jika thumbnail tersedia.
                                  ? Image.network(
                                      currentHotel!.thumbnail!,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            // Fallback jika gambar hotel gagal dimuat dari URL.
                                            return Container(
                                              width: 56,
                                              height: 56,
                                              color: Colors.grey.shade300,
                                              child: const Icon(
                                                Icons.hotel,
                                                size: 26,
                                              ),
                                            );
                                          },
                                    )
                                  // Fallback jika hotel tidak memiliki thumbnail.
                                  : Container(
                                      width: 56,
                                      height: 56,
                                      color: Colors.grey.shade300,
                                      child: const Icon(
                                        Icons.hotel,
                                        size: 26,
                                      ),
                                    ),
                            ),
                            const SizedBox(
                              width: 9,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentHotel?.name ?? "Loading hotel...",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 3,
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 12,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(
                                        width: 2,
                                      ),
                                      Expanded(
                                        child: Text(
                                          currentHotel?.address ??
                                              "Loading address...",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 18,
                        ),
                        _sectionHeader(Icons.calendar_today_outlined, "Date"), // BAGIAN UNTUK MENENTUKAN TANGGAL CHECK-IN DAN CHECK-OUT
                        const SizedBox(
                          height: 10, // Memberi jarak antara judul Date dan kartu tanggal.
                        ),
                        Row( // BAGIAN KARTU TANGGAL UNTUK MEMBUKA DIALOG DATE PICKER
                          children: [
                            Expanded(
                              child: GestureDetector( // KARTU CHECK-IN UNTUK MEMILIH TANGGAL MULAI MENGINAP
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
                                      const Row( // LABEL CHECK-IN DI DALAM KARTU TANGGAL
                                        children: [
                                          Icon(
                                            Icons.calendar_month_outlined,
                                            size: 14,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            "Check - In",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (checkIn != null) ...[
                                        const SizedBox(
                                          height: 6,
                                        ),
                                        Text(
                                          formatDate(checkIn),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Expanded(
                              child: GestureDetector( // KARTU CHECK-OUT UNTUK MEMILIH TANGGAL SELESAI MENGINAP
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
                                        children: [
                                          Icon(
                                            Icons.calendar_month_outlined,
                                            size: 14,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            "Check - Out",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (checkOut != null) ...[
                                        const SizedBox(
                                          height: 6,
                                        ),
                                        Text(
                                          formatDate(checkOut),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Center( // BAGIAN INFORMASI JUMLAH MALAM DARI CHECK-IN SAMPAI CHECK-OUT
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
                        ),
                        if (bookingError != null) ...[
                          // Menampilkan pesan error validasi atau error dari backend.
                          InlineErrorBox(
                            message: bookingError!,
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                        ],
                        _sectionHeader(Icons.people_outline, "Guest"), // BAGIAN UNTUK MENENTUKAN JUMLAH GUEST YANG AKAN MENGINAP
                        const SizedBox(
                          height: 10, // Memberi jarak antara judul Guest dan dropdown jumlah tamu.
                        ),
                        Container( // KOTAK DROPDOWN UNTUK MEMILIH JUMLAH GUEST
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xffF5F5F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: guestTotal,
                              isExpanded: true,
                              // Daftar pilihan jumlah tamu yang tersedia di booking.
                              items: [1, 2, 3, 4, 5, 6].map((value) {
                                return DropdownMenuItem(
                                  value: value,
                                  child: Text(
                                    "$value Guest${value > 1 ? 's' : ''}",
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                // Saat jumlah tamu berubah, room type difilter ulang sesuai kapasitas.
                                setState(() {
                                  guestTotal = value ?? 2;
                                  bookingError = null;
                                });
                                loadData(); // FILTER ULANG ROOM TYPE BERDASARKAN JUMLAH GUEST TERBARU
                              },
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 16,
                        ),
                        _sectionHeader(Icons.bed_outlined, "Room Type"), // BAGIAN UNTUK MEMILIH TIPE KAMAR YANG SESUAI JUMLAH GUEST
                        const SizedBox(
                          height: 10, // Memberi jarak antara judul Room Type dan daftar kartu kamar.
                        ),
                        ListView.builder( // DAFTAR TIPE KAMAR YANG SUDAH DIFILTER BERDASARKAN GUEST
                          itemCount: roomTypes.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            // Membuat kartu untuk setiap tipe kamar yang lolos filter jumlah tamu.
                            return RoomTypeCard(
                              roomType: roomTypes[index],
                              isSelected: selectedRoomType == index,
                              onTap: () {
                                // Memilih room type yang akan dipakai untuk booking.
                                setState(() {
                                  selectedRoomType = index;
                                  bookingError = null;
                                });
                              },
                              onUnavailableTap: () {
                                // Menampilkan alasan room type tidak bisa dipilih.
                                final roomType =
                                    roomTypes[index];
                                setState(() {
                                  bookingError =
                                      roomType.availableRooms <=
                                          0
                                      ? "${roomType.name} is sold out."
                                      : "${roomType.name} cannot fit $guestTotal guests.";
                                });
                              },
                              guestTotal: guestTotal,
                            );
                          },
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        _sectionHeader(Icons.add_circle_outline, "Add-on"), // BAGIAN UNTUK MENAMBAH LAYANAN TAMBAHAN BOOKING
                        const SizedBox(
                          height: 10, // Memberi jarak antara judul Add-on dan daftar add-on.
                        ),
                        ListView.builder( // DAFTAR ADD-ON DENGAN TOMBOL TAMBAH DAN KURANG JUMLAH
                          itemCount: addons.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            // Membuat kartu add-on dan mengatur jumlah yang dipilih user.
                            return AddonCard(
                              addon: addons[index],
                              onAdd: () {
                                // Menambah quantity add-on.
                                setState(() {
                                  addons[index].qty++;
                                });
                              },
                              onRemove: () {
                                // Mengurangi quantity add-on jika masih lebih dari nol.
                                if (addons[index].qty > 0) {
                                  setState(() {
                                    addons[index].qty--;
                                  });
                                }
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Container( // BOTTOM BAR UNTUK MENAMPILKAN TOTAL HARGA DAN TOMBOL BOOKING
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 10,
                        color: Colors.black.withValues(alpha: 0.05),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Total Price",
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                          Text(
                            currency.format(totalPrice),
                            style: const TextStyle(
                              color: orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                      SizedBox( // TOMBOL UNTUK MENGIRIM DATA BOOKING KE BACKEND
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
                              // Tombol dikunci saat request booking sedang berjalan.
                              ? null
                              : handleBooking,
                          child:
                              isBooking
                              // Loading kecil di tombol saat booking sedang dikirim.
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Booking",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
