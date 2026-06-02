import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/addon_model.dart';
import '../../models/hotel_model.dart';
import '../../models/room_type_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/addon_card.dart';
import '../../widgets/room_type_card.dart';
import '../../client/addon_client.dart';
import '../../client/booking_client.dart';
import '../../client/hotel_client.dart';
import '../../client/room_type_client.dart';
import '../../client/room_client.dart';
import '../../models/room_model.dart';
import 'checkout_page.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  bool showMonthPicker = false;
  DateTime focusedDay = DateTime.now();
  static const Color primaryBlue = AppColors.primary;
  static const Color secondaryBlue = AppColors.secondary;
  static const Color orange = Color(0xffD96B2C);
  static const Color errorRed = Color(0xFFFF5C5C);
  static const Color errorBg = Color(0xFFFFDCDC);
  static const Color errorText = Color(0xFFFF3B3B);

  int guestTotal = 2;
  DateTime? checkIn;
  DateTime? checkOut;

  // State untuk data dari API
  List<RoomTypeModel> roomTypes = [];
  int selectedRoomType = 0;
  List<AddonModel> addons = [];
  HotelModel? currentHotel;
  bool isLoading = true;
  bool isBooking = false;

  // Error states
  String? dateError;
  String? roomError;
  String? bookingError;

  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      roomError = null;
    });

    try {
      final int selectedHotelId = 4;

      final results = await Future.wait([
        RoomTypeClient.getRoomTypesByHotel(selectedHotelId),
        AddonClient.fetchAll(),
        HotelClient.getHotel(selectedHotelId),
      ]);

      final roomTypesData = results[0] as List<RoomTypeModel>;
      final addonsData = results[1] as List<AddonModel>;
      final hotelData = results[2] as HotelModel?;

      final availableRoomTypes = roomTypesData.where((rt) {
        return rt.capacity >= guestTotal && rt.availableRooms > 0;
      }).toList();

      setState(() {
        roomTypes = availableRoomTypes;
        addons = addonsData;
        currentHotel = hotelData;
        isLoading = false;

        if (availableRoomTypes.isEmpty) {
          roomError =
              "No rooms available for $guestTotal guests. Please reduce number of guests.";
        }
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        roomError = "Failed to load room data. Please check your connection.";
      });
    }
  }

  int get nights {
    if (checkIn == null || checkOut == null) {
      return 0;
    }
    final diff = checkOut!.difference(checkIn!).inDays;
    return diff < 1 ? 0 : diff;
  }

  int get addonTotal {
    int total = 0;
    for (final addon in addons) {
      total += addon.price * addon.qty;
    }
    return total;
  }

  int get totalPrice {
    if (roomTypes.isEmpty) return 0;
    final roomTotal =
        roomTypes[selectedRoomType].minPrice * (nights == 0 ? 1 : nights);
    return roomTotal + addonTotal;
  }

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

  Future<void> pickDateRange() async {
    DateTime tempCheckIn = checkIn ?? DateTime.now();
    DateTime? tempCheckOut = checkOut;

    setState(() {
      dateError = null;
    });

    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Container(
                padding: const EdgeInsets.all(16),
                height: 500,
                child: Column(
                  children: [
                    const Text(
                      "Select Date",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          appBarTheme: const AppBarTheme(centerTitle: true),
                          datePickerTheme: const DatePickerThemeData(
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    setModalState(() {
                                      if (showMonthPicker) {
                                        focusedDay = DateTime(
                                          focusedDay.year - 1,
                                          focusedDay.month,
                                        );
                                      } else {
                                        focusedDay = DateTime(
                                          focusedDay.year,
                                          focusedDay.month - 1,
                                        );
                                      }
                                    });
                                  },
                                  icon: const Icon(Icons.chevron_left),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setModalState(() {
                                      showMonthPicker = !showMonthPicker;
                                    });
                                  },
                                  child: Text(
                                    showMonthPicker
                                        ? "${focusedDay.year}"
                                        : DateFormat(
                                            'MMMM yyyy',
                                          ).format(focusedDay),
                                    softWrap: false,
                                    overflow: TextOverflow.fade,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setModalState(() {
                                      if (showMonthPicker) {
                                        focusedDay = DateTime(
                                          focusedDay.year + 1,
                                          focusedDay.month,
                                        );
                                      } else {
                                        focusedDay = DateTime(
                                          focusedDay.year,
                                          focusedDay.month + 1,
                                        );
                                      }
                                    });
                                  },
                                  icon: const Icon(Icons.chevron_right),
                                ),
                              ],
                            ),
                            Expanded(
                              child: showMonthPicker
                                  ? GridView.builder(
                                      itemCount: 12,
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 3,
                                            mainAxisSpacing: 8,
                                            crossAxisSpacing: 8,
                                            childAspectRatio: 2.2,
                                          ),
                                      itemBuilder: (context, index) {
                                        final months = [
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
                                          onTap: () {
                                            setModalState(() {
                                              focusedDay = DateTime(
                                                focusedDay.year,
                                                index + 1,
                                              );
                                              showMonthPicker = false;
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
                                                  focusedDay.month == index + 1
                                                  ? primaryBlue
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            child: Center(
                                              child: Text(
                                                months[index],
                                                style: TextStyle(
                                                  color:
                                                      focusedDay.month ==
                                                          index + 1
                                                      ? Colors.white
                                                      : Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : TableCalendar(
                                      headerVisible: false,
                                      firstDay: DateTime(2020),
                                      lastDay: DateTime(2030),
                                      enabledDayPredicate: (day) {
                                        final today = DateTime.now();
                                        final currentDate = DateTime(
                                          today.year,
                                          today.month,
                                          today.day,
                                        );
                                        return !day.isBefore(currentDate);
                                      },
                                      focusedDay:
                                          focusedDay.isBefore(DateTime(2020))
                                          ? DateTime(2020)
                                          : focusedDay,
                                      rangeStartDay: tempCheckIn,
                                      rangeEndDay: tempCheckOut,
                                      rangeSelectionMode:
                                          RangeSelectionMode.toggledOn,
                                      selectedDayPredicate: (day) {
                                        return false;
                                      },
                                      calendarBuilders: CalendarBuilders(
                                        defaultBuilder:
                                            (context, day, focusedDay) {
                                              return Center(
                                                child: SizedBox(
                                                  width: 32,
                                                  height: 32,
                                                  child: Center(
                                                    child: Text('${day.day}'),
                                                  ),
                                                ),
                                              );
                                            },
                                        selectedBuilder:
                                            (context, day, focusedDay) {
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
                                        todayBuilder:
                                            (context, day, focusedDay) {
                                              return Center(
                                                child: Container(
                                                  width: 32,
                                                  height: 32,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: secondaryBlue,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    '${day.day}',
                                                    style: const TextStyle(
                                                      color: primaryBlue,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                        rangeStartBuilder:
                                            (context, day, focusedDay) {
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
                                        rangeHighlightScale: 0.8,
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
                                        setModalState(() {
                                          if (tempCheckIn == null ||
                                              tempCheckOut != null) {
                                            tempCheckIn = selectedDay;
                                            tempCheckOut = null;
                                          } else {
                                            if (selectedDay.isAfter(
                                              tempCheckIn,
                                            )) {
                                              tempCheckOut = selectedDay;
                                            } else {
                                              tempCheckIn = selectedDay;
                                              tempCheckOut = null;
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
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 84,
                          height: 42,
                          child: TextButton(
                            onPressed: () {
                              Navigator.pop(context);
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
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 100,
                          height: 42,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                checkIn = tempCheckIn;
                                checkOut = tempCheckOut;

                                // Validasi tanggal setelah apply
                                if (checkIn != null && checkOut != null) {
                                  if (nights < 1) {
                                    dateError = "Minimum stay is 1 night.";
                                  } else {
                                    dateError = null;
                                  }
                                }
                              });
                              Navigator.pop(context);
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

  String formatDate(DateTime? date) {
    if (date == null) return "";
    return DateFormat('dd MMM yyyy').format(date);
  }

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 16, color: primaryBlue),
        const SizedBox(width: 5),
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

  Future<void> handleBooking() async {
    // Reset error
    setState(() {
      dateError = null;
      roomError = null;
      bookingError = null;
    });

    // Validasi tanggal
    if (checkIn == null || checkOut == null) {
      setState(() {
        dateError = "Please select check-in and check-out dates first.";
      });
      return;
    }

    // Validasi minimal 1 malam
    if (nights < 1) {
      setState(() {
        dateError = "Minimum stay is 1 night.";
      });
      return;
    }

    // Validasi room types tidak kosong
    if (roomTypes.isEmpty) {
      setState(() {
        roomError = "No room types available for selected date.";
      });
      return;
    }

    setState(() {
      isBooking = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final selectedAddons = addons.where((a) => a.qty > 0).toList();
      final selectedRoomTypeData = roomTypes[selectedRoomType];

      if (selectedRoomTypeData.sampleRoomId == 0) {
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
        final data = json.decode(response.body);
        final bookingData = data['data'];

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutPage(
                bookingId: bookingData['id'],
                bookingCode: bookingData['booking_code'],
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
              ),
            ),
          );
        }
      } else {
        final errorData = json.decode(response.body);
        String errorMessage =
            errorData['message'] ?? "Failed to create booking";

        if (errorMessage.contains("Room not available")) {
          errorMessage =
              "Room is fully booked for selected dates. Please choose different dates.";
        } else if (errorMessage.contains("guest capacity")) {
          errorMessage = "Number of guests exceeds room capacity.";
        } else if (errorMessage.contains("check_out")) {
          errorMessage = "Check-out date must be after check-in date.";
        }

        setState(() {
          bookingError = errorMessage;
        });
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);

      String errorMessage = e.toString();
      if (errorMessage.contains("SocketException")) {
        errorMessage =
            "Connection error. Please check your internet connection.";
      } else if (errorMessage.contains("Timeout")) {
        errorMessage = "Connection timeout. Please try again.";
      }

      setState(() {
        bookingError = errorMessage;
      });
    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
          ? const Center(child: CircularProgressIndicator())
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
                              child: currentHotel?.thumbnail != null
                                  ? Image.network(
                                      currentHotel!.thumbnail!,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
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
                                  : Container(
                                      width: 56,
                                      height: 56,
                                      color: Colors.grey.shade300,
                                      child: const Icon(Icons.hotel, size: 26),
                                    ),
                            ),
                            const SizedBox(width: 9),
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
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 12,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 2),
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
                        const SizedBox(height: 18),

                        // Date Section
                        _sectionHeader(Icons.calendar_today_outlined, "Date"),
                        const SizedBox(height: 10),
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
                                    border: dateError != null
                                        ? Border.all(
                                            color: errorRed,
                                            width: 1.4,
                                          )
                                        : null,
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
                                            "Check - In",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (checkIn != null) ...[
                                        const SizedBox(height: 6),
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
                            const SizedBox(width: 10),
                            Expanded(
                              child: GestureDetector(
                                onTap: pickDateRange,
                                child: Container(
                                  height: 66,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF5F5F5),
                                    borderRadius: BorderRadius.circular(8),
                                    border: dateError != null
                                        ? Border.all(
                                            color: errorRed,
                                            width: 1.4,
                                          )
                                        : null,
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
                                        const SizedBox(height: 6),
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
                        const SizedBox(height: 10),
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
                              "$nights Nights Selected",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),

                        // Date Error Message (kotak merah)
                        if (dateError != null) ...[
                          const SizedBox(height: 8),
                          _errorMessageBox(dateError!),
                        ],

                        const SizedBox(height: 16),

                        // Guest Section
                        _sectionHeader(Icons.people_outline, "Guest"),
                        const SizedBox(height: 10),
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
                                  value: value,
                                  child: Text(
                                    "$value Guest${value > 1 ? 's' : ''}",
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  guestTotal = value ?? 2;
                                });
                                loadData();
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Room Type Section
                        _sectionHeader(Icons.bed_outlined, "Room Type"),
                        const SizedBox(height: 10),
                        ListView.builder(
                          itemCount: roomTypes.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return RoomTypeCard(
                              roomType: roomTypes[index],
                              isSelected: selectedRoomType == index,
                              onTap: () {
                                setState(() {
                                  selectedRoomType = index;
                                  roomError =
                                      null; // Reset error saat pilih room
                                });
                              },
                              guestTotal: guestTotal,
                            );
                          },
                        ),

                        // Room Error Message (kotak merah)
                        if (roomError != null) ...[
                          const SizedBox(height: 8),
                          _errorMessageBox(roomError!),
                        ],

                        const SizedBox(height: 8),

                        // Add-on Section
                        _sectionHeader(Icons.add_circle_outline, "Add-on"),
                        const SizedBox(height: 10),
                        ListView.builder(
                          itemCount: addons.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return AddonCard(
                              addon: addons[index],
                              onAdd: () {
                                setState(() {
                                  addons[index].qty++;
                                });
                              },
                              onRemove: () {
                                if (addons[index].qty > 0) {
                                  setState(() {
                                    addons[index].qty--;
                                  });
                                }
                              },
                            );
                          },
                        ),

                        // Booking Error Message (kotak merah)
                        if (bookingError != null) ...[
                          const SizedBox(height: 16),
                          _errorMessageBox(bookingError!),
                        ],
                      ],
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
                        color: Colors.black.withOpacity(0.05),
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
                          onPressed: isBooking ? null : handleBooking,
                          child: isBooking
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
