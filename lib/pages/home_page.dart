import 'package:flutter/material.dart';

import 'hotel_detail_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.showLoginSuccess = false,
    this.loginSuccessMessage = 'Login successful',
  });

  final bool showLoginSuccess;
  final String loginSuccessMessage;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color darkBlueTop = Color(0xFF244FA8);
  static const Color darkBlueBottom = Color(0xFF10295A);
  static const Color successGreen = Color(0xFF39C777);
  static const Color buttonBlue = Color(0xFF315DBB);

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    if (widget.showLoginSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.loginSuccessMessage,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            backgroundColor: successGreen,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(18),
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: [
          const _HomeTabContent(),
          const _SimpleTabContent(title: 'My Booking'),
          const _SimpleTabContent(title: 'History'),
          ProfilePage(
            onBack: () {
              setState(() {
                selectedIndex = 0;
              });
            },
          ),
        ],
      ),
      bottomNavigationBar: SleepioBottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}

class _HomeTabContent extends StatelessWidget {
  const _HomeTabContent();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_HomePageState.darkBlueTop, _HomePageState.darkBlueBottom],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Home Page',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HotelDetailPage(hotelId: 1),
                  ),
                ),
                child: const Text('Test Profile Hotel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SimpleTabContent extends StatelessWidget {
  const _SimpleTabContent({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_HomePageState.darkBlueTop, _HomePageState.darkBlueBottom],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class SleepioBottomNavigationBar extends StatelessWidget {
  const SleepioBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    _SleepioNavItem(icon: Icons.home_outlined, label: 'Home'),
    _SleepioNavItem(icon: Icons.calendar_month_outlined, label: 'My Booking'),
    _SleepioNavItem(icon: Icons.history_rounded, label: 'History'),
    _SleepioNavItem(icon: Icons.person, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _HomePageState.buttonBlue,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              for (var index = 0; index < _items.length; index++)
                Expanded(
                  child: _SleepioBottomNavigationItem(
                    item: _items[index],
                    selected: currentIndex == index,
                    onTap: () => onTap(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SleepioBottomNavigationItem extends StatelessWidget {
  const _SleepioBottomNavigationItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _SleepioNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Colors.white.withValues(alpha: .72);

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: color, size: selected ? 18 : 17),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepioNavItem {
  const _SleepioNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}