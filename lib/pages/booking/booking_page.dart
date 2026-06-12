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

  final int hotelId;
  final int? initialRoomTypeId;
  final int? initialGuestTotal;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  bool showMonthPicker = false;

  DateTime focusedDay = DateTime.now();
  static const Color primaryBlue = AppColors.primary;
  static const Color secondaryBlue = AppColors.secondary;
  static const Color orange = Color(0xffD96B2C);

  int guestTotal = 2;

  DateTime? checkIn;
  DateTime? checkOut;

  List<RoomTypeModel> roomTypes = [];
  int selectedRoomType = 0;
  List<AddonModel> addons = [];
  HotelModel? currentHotel;
  bool isLoading = true;
  bool isBooking = false;
  String? bookingError;

  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    final initialGuestTotal = widget.initialGuestTotal;
    if (initialGuestTotal != null) {
      guestTotal = initialGuestTotal < 1
          ? 1
          : initialGuestTotal > 6
          ? 6
          : initialGuestTotal;
    }
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final results = await Future.wait([
        RoomTypeClient.getRoomTypesByHotel(widget.hotelId),
        AddonClient.fetchAll(),
        HotelClient.getHotel(widget.hotelId),
      ]);

      final roomTypesData = results[0] as List<RoomTypeModel>;
      final addonsData = results[1] as List<AddonModel>;
      final hotelData = results[2] as HotelModel?;

      final roomTypesForGuests = roomTypesData.where((rt) {
        return rt.capacity >= guestTotal;
      }).toList();

      final preferredIndex = roomTypesForGuests.indexWhere((roomType) {
        return roomType.id == widget.initialRoomTypeId &&
            roomType.availableRooms > 0 &&
            roomType.sampleRoomId != 0;
      });
      final firstAvailableIndex = roomTypesForGuests.indexWhere(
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
        bookingError = roomTypesForGuests.isEmpty
            ? "No rooms available for $guestTotal guests. Please reduce number of guests."
            : firstAvailableIndex == -1
            ? "All room types are sold out for this hotel."
            : null;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        bookingError = "Failed to load booking data. Please try again.";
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

  Future<void> pickDateRange() async {
    DateTime? tempCheckIn = checkIn;
    DateTime? tempCheckOut = checkOut;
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
                                        setModalState(() {
                                          if (tempCheckIn == null ||
                                              tempCheckOut != null) {
                                            tempCheckIn = selectedDay;
                                            tempCheckOut = null;
                                          } else {
                                            if (selectedDay.isAfter(
                                              tempCheckIn!,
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
                                bookingError = null;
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
    if (date == null) {
      return "";
    }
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
    if (checkIn == null || checkOut == null) {
      setState(() {
        bookingError = "Please select check-in and check-out dates first.";
      });
      return;
    }

    if (roomTypes.isEmpty) {
      setState(() {
        bookingError = "No room types available for this selection.";
      });
      return;
    }

    setState(() {
      isBooking = true;
      bookingError = null;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final selectedAddons = addons.where((a) => a.qty > 0).toList();
      final selectedRoomTypeData = roomTypes[selectedRoomType];

      if (selectedRoomTypeData.availableRooms <= 0) {
        throw Exception("${selectedRoomTypeData.name} is sold out.");
      }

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
                hotelThumbnail: currentHotel?.thumbnail,
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          setState(() {
            bookingError = _messageFromResponse(response.body);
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

  String _messageFromResponse(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString();
        if (message != null && message.isNotEmpty) return message;

        final errors = decoded['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
          if (firstError is String && firstError.isNotEmpty) return firstError;
        }
      }
    } catch (_) {
      // Fall through to generic text below.
    }

    return "Failed to create booking. Please try again.";
  }

  String _cleanErrorMessage(Object error) {
    final text = error.toString().replaceFirst('Exception: ', '');
    if (text.trim().startsWith('{')) return _messageFromResponse(text);
    return text.replaceFirst('Error: ', '');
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
                        const SizedBox(height: 16),
                        if (bookingError != null) ...[
                          InlineErrorBox(message: bookingError!),
                          const SizedBox(height: 16),
                        ],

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
                                  bookingError = null;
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
                                  bookingError = null;
                                });
                              },
                              onUnavailableTap: () {
                                final roomType = roomTypes[index];
                                setState(() {
                                  bookingError = roomType.availableRooms <= 0
                                      ? "${roomType.name} is sold out."
                                      : "${roomType.name} cannot fit $guestTotal guests.";
                                });
                              },
                              guestTotal: guestTotal,
                            );
                          },
                        ),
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
