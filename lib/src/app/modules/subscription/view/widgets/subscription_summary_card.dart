import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:argiot/src/app/modules/subscription/model/subscription_model.dart';
import 'subscription_date_format.dart';

class SubscriptionSummaryCard extends StatelessWidget {
  final SubscriptionModel subscription;

  const SubscriptionSummaryCard({super.key, required this.subscription});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.textSecondary.withAlpha(50)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 4,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Subscription Status',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.05,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: subscription.isActive
                    ? AppColors.primary.withAlpha(50)
                    : AppColors.textSecondary.withAlpha(50),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                subscription.subscriptionStatus,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: subscription.isActive
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Active: ${subscription.packageName}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0B1C30),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Payment: ${subscription.paymentStatus}',
          style: const TextStyle(fontSize: 10, color: Color(0xFF6D7A72)),
        ),
        Text(
          'Valid: ${formatSubscriptionDate(subscription.startDate)} - '
          '${formatSubscriptionDate(subscription.endDate)}',
          style: const TextStyle(fontSize: 10, color: Color(0xFF6D7A72)),
        ),
      ],
    ),
  );
}
