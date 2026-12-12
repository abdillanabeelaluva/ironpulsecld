import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';

class FeeRenewalScreen extends StatelessWidget {
  const FeeRenewalScreen({super.key});

  // Fee renewal screen placeholder UI build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(
          'Fee Renewal',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: const Center(
        child: AppText(
          'Fee Renewal Screen',
          fontSize: 16,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
