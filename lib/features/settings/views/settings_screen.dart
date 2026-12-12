import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Settings screen placeholder UI build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(
          'Settings',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: const Center(
        child: AppText(
          'Settings Screen',
          fontSize: 16,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
