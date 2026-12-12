import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';

class RevenueScreen extends StatelessWidget {
  const RevenueScreen({super.key});

  // Revenue screen placeholder UI build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(
          'Revenue',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: const Center(
        child: AppText(
          'Revenue Screen',
          fontSize: 16,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
