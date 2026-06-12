import 'package:flutter/material.dart';

class SleepioBottomNavigationBar extends StatelessWidget {
  const SleepioBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const Color buttonBlue = Color(0xFF315DBB);

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    _SleepioNavItem(icon: Icons.home_outlined, label: 'Home'),
    _SleepioNavItem(icon: Icons.article_outlined, label: 'My Booking'),
    _SleepioNavItem(icon: Icons.favorite_border, label: 'Wishlist'),
    _SleepioNavItem(icon: Icons.person_outline, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: buttonBlue,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(
              _items.length,
              (index) => Expanded(
                child: _SleepioBottomNavigationItem(
                  item: _items[index],
                  selected: currentIndex == index,
                  onTap: () => onTap(index),
                ),
              ),
            ),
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
    final color = selected
        ? Colors.white
        : Colors.white.withValues(alpha: 0.72);

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: color, size: selected ? 22 : 20),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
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
