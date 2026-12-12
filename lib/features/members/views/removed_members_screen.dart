import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';

class RemovedMembersScreen extends StatelessWidget {
  const RemovedMembersScreen({super.key});

  // Removed members screen placeholder UI build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(
          'Removed Members',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: const Center(
        child: AppText(
          'Removed Members Screen',
          fontSize: 16,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
