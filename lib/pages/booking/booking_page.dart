import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/addon_model.dart';
import '../../models/room_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/addon_card.dart';
import '../../widgets/room_card.dart';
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

  int selectedRoom = 0;

  DateTime? checkIn;
  DateTime? checkOut;

  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final List<RoomModel> rooms = [
    RoomModel(
      title: "Standard",
      description: "Essential comfort with city views",
      price: 1984000,
    ),
    RoomModel(
      title: "Deluxe Vista",
      description: "Spacious balcony & ocean view",
      price: 2300000,
    ),
    RoomModel(
      title: "The Grand Suite",
      description: "Private lounge & butler service",
      price: 3000000,
    ),
  ];

  final List<AddonModel> addons = [
    AddonModel(title: "Breakfast", price: 50000),
    AddonModel(title: "Massage", price: 100000),
    AddonModel(title: "Late Checkout", price: 75000),
  ];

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
    final roomTotal = rooms[selectedRoom].price * (nights == 0 ? 1 : nights);

    return roomTotal + addonTotal;
  }

  Future<void> pickDateRange() async {
    DateTime tempCheckIn = checkIn ?? DateTime.now();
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

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 56,
                          height: 56,
                          color: Colors.grey.shade300,

                          child: const Icon(Icons.hotel, size: 26),
                        ),
                      ),

                      const SizedBox(width: 9),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              "The Langham, Jakarta",

                              style: TextStyle(
                                fontWeight: FontWeight.bold,

                                fontSize: 15,
                              ),
                            ),

                            SizedBox(height: 3),

                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 12,
                                  color: Colors.grey,
                                ),
                                SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                    "Thamrin, Central Jakarta",
                                    style: TextStyle(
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
                              crossAxisAlignment: CrossAxisAlignment.start,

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
                              crossAxisAlignment: CrossAxisAlignment.start,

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

                  _sectionHeader(Icons.bed_outlined, "Room Type"),

                  const SizedBox(height: 10),

                  ListView.builder(
                    itemCount: rooms.length,

                    shrinkWrap: true,

                    physics: const NeverScrollableScrollPhysics(),

                    itemBuilder: (context, index) {
                      return RoomCard(
                        room: rooms[index],

                        isSelected: selectedRoom == index,

                        onTap: () {
                          setState(() {
                            selectedRoom = index;
                          });
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 8),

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
                      "Price per night",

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

                    onPressed: () {
                      if (checkIn == null || checkOut == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Please select check-in and check-out dates first.",
                            ),

                            backgroundColor: Colors.red,
                          ),
                        );

                        return;
                      }

                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder: (_) => CheckoutPage(
                            roomName: rooms[selectedRoom].title,
                            nights: nights,
                            roomPrice: rooms[selectedRoom].price * nights,
                            addonPrice: addonTotal,
                            totalPrice: totalPrice,
                            checkIn: checkIn!,
                            checkOut: checkOut!,
                            selectedAddons: addons
                                .where((a) => a.qty > 0)
                                .toList(),
                          ),
                        ),
                      );
                    },

                    child: const Text(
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
