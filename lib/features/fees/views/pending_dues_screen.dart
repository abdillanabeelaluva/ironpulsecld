import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';

class PendingDuesScreen extends StatelessWidget {
  const PendingDuesScreen({super.key});

  // Pending dues screen placeholder UI build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(
          'Pending Dues',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: const Center(
        child: AppText(
          'Pending Dues Screen',
          fontSize: 16,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
