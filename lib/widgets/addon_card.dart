import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/addon_model.dart';
import '../theme/app_colors.dart';

class AddonCard extends StatelessWidget {
  final AddonModel addon;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const AddonCard({
    super.key,
    required this.addon,
    required this.onAdd,
    required this.onRemove,
  });

  IconData get _icon {
    final title = addon.title.toLowerCase();

    // 🔥 MAPPING BERDASARKAN NAMA DARI DATABASE
    if (title.contains('breakfast')) {
      return Icons.restaurant;
    }
    if (title.contains('airport') || title.contains('pickup')) {
      return Icons.flight_takeoff;
    }
    if (title.contains('extra bed')) {
      return Icons.bed;
    }
    if (title.contains('late checkout')) {
      return Icons.timer_outlined;
    }
    if (title.contains('romantic')) {
      return Icons.favorite_border;
    }
    if (title.contains('laundry')) {
      return Icons.local_laundry_service;
    }
    if (title.contains('massage')) {
      return Icons.spa_outlined;
    }

    return Icons.add_circle_outline;
  }

  String _priceLabel(NumberFormat currency) {
    final title = addon.title.toLowerCase();
    final price = currency.format(addon.price);

    // 🔥 FORMAT LABEL BERDASARKAN TIPE ADDON
    if (title.contains('breakfast')) {
      return '$price / person';
    }
    if (title.contains('airport') || title.contains('pickup')) {
      return '$price / car';
    }
    if (title.contains('extra bed')) {
      return '$price / night';
    }
    if (title.contains('late checkout')) {
      return '$price (until 4 PM)';
    }
    if (title.contains('romantic')) {
      return '$price / room';
    }
    if (title.contains('laundry')) {
      return '$price / kg';
    }

    return price;
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 34,
            child: Icon(_icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  addon.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _priceLabel(currency),
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.remove, size: 14),
                  ),
                ),
                SizedBox(
                  width: 26,
                  child: Center(
                    child: Text(
                      "${addon.qty}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onAdd,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 14),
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
