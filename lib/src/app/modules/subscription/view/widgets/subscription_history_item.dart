import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:argiot/src/app/modules/subscription/model/subscription_model.dart';
import 'subscription_date_format.dart';

class SubscriptionHistoryItem extends StatelessWidget {
  final SubscriptionModel entry;

  const SubscriptionHistoryItem({super.key, required this.entry});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0x4DBCCAC0)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 4,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatSubscriptionDate(entry.startDate),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                    Text(
                      entry.packageName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6D7A72),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${entry.packagePrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: entry.isActive
                        ? AppColors.primary.withAlpha(30)
                        : const Color(0xFFFFF5F5),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: entry.isActive
                          ? AppColors.primary
                          : const Color(0x33FF6B6B),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        entry.isActive ? Icons.check_circle : Icons.cancel,
                        size: 10,
                        color: entry.isActive
                            ? AppColors.primary
                            : const Color(0xFFFF6B6B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        entry.subscriptionStatus,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: entry.isActive
                              ? AppColors.primary
                              : const Color(0xFFFF6B6B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Divider(height: 1, color: Color(0x33BCCAC0)),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Plan',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.05,
                    color: Color(0xFF6D7A72),
                  ),
                ),
                Text(
                  entry.packageName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF545F73),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Land Limit',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.05,
                    color: Color(0xFF6D7A72),
                  ),
                ),
                Text(
                  '${entry.balanceLandLimit} / ${entry.maxLandLimit}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF545F73),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
