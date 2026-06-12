import 'package:flutter/material.dart';

import '../models/room_type_model.dart';
import '../theme/app_colors.dart';

class RoomTypeCard extends StatelessWidget {
  const RoomTypeCard({
    super.key,
    required this.roomType,
    required this.isSelected,
    required this.onTap,
    required this.guestTotal,
    this.onUnavailableTap,
  });

  final RoomTypeModel roomType;
  final bool isSelected;
  final VoidCallback onTap;
  final int guestTotal;
  final VoidCallback? onUnavailableTap;

  @override
  Widget build(BuildContext context) {
    final hasEnoughCapacity = roomType.capacity >= guestTotal;
    final hasStock = roomType.availableRooms > 0 && roomType.sampleRoomId != 0;
    final isAvailable = hasEnoughCapacity && hasStock;
    final unavailableText = !hasEnoughCapacity
        ? "Max ${roomType.capacity} persons"
        : "Sold out";

    return GestureDetector(
      onTap: isAvailable ? onTap : onUnavailableTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected && isAvailable
                ? AppColors.primary
                : Colors.grey.shade300,
          ),
          color: isSelected && isAvailable
              ? AppColors.secondary
              : !isAvailable
              ? Colors.grey.shade100
              : Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomType.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: !isAvailable ? Colors.grey : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    roomType.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: !isAvailable
                          ? Colors.grey.shade500
                          : Colors.black54,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 12,
                        color: hasEnoughCapacity ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hasEnoughCapacity
                            ? "Max ${roomType.capacity} persons"
                            : unavailableText,
                        style: TextStyle(
                          fontSize: 11,
                          color: hasEnoughCapacity ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  roomType.priceRange,
                  style: TextStyle(
                    color: !isAvailable ? Colors.grey : AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const Text("/ Night", style: TextStyle(fontSize: 12)),
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isAvailable
                        ? Colors.green.shade100
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isAvailable
                        ? "${roomType.availableRooms} left"
                        : unavailableText,
                    style: TextStyle(
                      color: isAvailable
                          ? Colors.green.shade700
                          : Colors.red.shade600,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
