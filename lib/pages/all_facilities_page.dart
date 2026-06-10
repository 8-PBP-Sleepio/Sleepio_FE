import 'package:flutter/material.dart';
import '../models/facility_model.dart';

class AllFacilitiesPage extends StatefulWidget {
  const AllFacilitiesPage({super.key, required this.facilities});
  final List<FacilityModel> facilities;

  @override
  State<AllFacilitiesPage> createState() => _AllFacilitiesPageState();
}

class _AllFacilitiesPageState extends State<AllFacilitiesPage> {
  static const Color primaryBlue = Color(0xFF1B4FBE);
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textGrey = Color(0xFF8A8A8A);

  final Map<String, bool> _expanded = {
    'Food and Drink': true,
    'Transportation': false,
    'General': false,
    'Hotel Service': false,
    'Business Facilities': false,
    'Nearby Facilities': false,
    'Kids': false,
    'Connectivity': false,
    'Public Facilities': false,
  };

  final Map<String, List<String>> _categoryFacilities = {
    'Food and Drink': [
      'A la carte dinner',
      'A la carte lunch',
      'Breakfast',
      'Vegetarian meal',
    ],
    'Transportation': [
      'Airport transfer',
      'Car rental',
      'Parking Area',
      'Shuttle service',
      'Taxi service',
    ],
    'General': [
      'AC',
      'Bathtub',
      'Fitness Center',
      'Free WiFi',
      'Mini Bar',
      'Smart TV',
      'Swimming Pool',
      'Workspace',
    ],
    'Hotel Service': ['24-Hour', 'Concierge'],
    'Business Facilities': [
      'Business center',
      'Conference room',
      'Meeting room',
      'Projector',
      'Whiteboard',
      'Workspace',
    ],
    'Nearby Facilities': [
      'ATM',
      'Bank',
      'Hospital',
      'Mall',
      'Pharmacy',
      'Restaurant',
      'Supermarket',
      'Temple',
    ],
    'Kids': ['Kids club', 'Kids pool', 'Playground'],
    'Connectivity': ['Free WiFi', 'High-speed internet'],
    'Public Facilities': [
      'Elevator',
      'Garden',
      'Laundry',
      'Library',
      'Lounge',
      'Parking Area',
      'Restaurant',
      'Rooftop',
      'Smoking area',
      'Spa',
      'Swimming Pool',
      'Gym',
      'Bar',
      'Gift shop',
      'ATM',
      'Currency exchange',
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: textDark),
        ),
        title: const Text(
          'All Facilities',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _expanded.keys.map((category) {
          final isExpanded = _expanded[category] ?? false;
          final items = _categoryFacilities[category] ?? [];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[200]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () =>
                      setState(() => _expanded[category] = !isExpanded),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _categoryIcon(category),
                          size: 18,
                          color: textDark,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: category,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textDark,
                                  ),
                                ),
                                TextSpan(
                                  text: ' (${items.length} facilities)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: textGrey,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Icon(
                          isExpanded ? Icons.remove : Icons.add,
                          color: primaryBlue,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isExpanded)
                  Container(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: items
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: textGrey,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    item,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 60,
      color: const Color(0xFF315DBB),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.home_outlined, color: Colors.white, size: 20),
                  SizedBox(height: 2),
                  Text(
                    'Home',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {},
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(height: 2),
                  Text(
                    'My Booking',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {},
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person, color: Colors.white, size: 20),
                  SizedBox(height: 2),
                  Text(
                    'Profile',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Food and Drink':
        return Icons.restaurant;
      case 'Transportation':
        return Icons.directions_car;
      case 'General':
        return Icons.settings;
      case 'Hotel Service':
        return Icons.room_service;
      case 'Business Facilities':
        return Icons.business_center;
      case 'Nearby Facilities':
        return Icons.location_on;
      case 'Kids':
        return Icons.child_care;
      case 'Connectivity':
        return Icons.wifi;
      case 'Public Facilities':
        return Icons.apartment;
      default:
        return Icons.star;
    }
  }
}
