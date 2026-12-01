import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 100),
          const SizedBox(height: 24),
          Text(
            'payment_successful',
            style: Get.textTheme.headlineMedium?.copyWith(color: Colors.green),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'payment_success_message',
              textAlign: TextAlign.center,
              style: Get.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              Get.offAllNamed(Routes.home); // Replace with your dashboard route
            },
            child: const Text('continue_to_dashboard'),
          ),
        ],
      ),
    ),
  );
}
