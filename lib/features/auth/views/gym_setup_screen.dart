import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';
import 'package:ironpulse/features/auth/controllers/auth_controller.dart';

class GymSetupScreen extends StatelessWidget {
  GymSetupScreen({super.key});

  final AuthController _controller = AuthController();

  // Quick first-time setup UI (Gym Name, Owner Name, Monthly Fee, App Lock) build cheyyan.
  @override
  Widget build(BuildContext context) {
    _controller.initSetup(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 88,
                  height: 88,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 12),
                const AppText(
                  'Gym Setup',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const AppText(
                  'Set up your gym profile and device lock',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Gym Name',
                  hint: 'IRON PULSE GYM',
                  controller: _controller.gymNameController,
                  prefixIcon: Icons.fitness_center,
                  validator: _controller.validateGymName,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Owner Name',
                  hint: 'Enter owner name',
                  controller: _controller.ownerNameController,
                  prefixIcon: Icons.person_outline,
                  validator: _controller.validateOwnerName,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Default Monthly Fee',
                  hint: '1000',
                  controller: _controller.monthlyRateController,
                  prefixIcon: Icons.payments_outlined,
                  suffixText: '/ month',
                  keyboardType: TextInputType.number,
                  validator: _controller.validateMonthlyRate,
                ),
                const SizedBox(height: 18),
                ValueListenableBuilder<bool>(
                  valueListenable: _controller.hasDeviceLock,
                  builder: (context, hasLock, _) {
                    if (hasLock) {
                      return ValueListenableBuilder<bool>(
                        valueListenable: _controller.isLockEnabled,
                        builder: (context, lockEnabled, _) {
                          return AppCard(
                            color: lockEnabled
                                ? AppColors.successGreen.withValues(alpha: 0.1)
                                : AppColors.cardSurface,
                            borderColor: lockEnabled
                                ? AppColors.successGreen.withValues(alpha: 0.4)
                                : AppColors.border,
                            child: Row(
                              children: [
                                Icon(
                                  lockEnabled
                                      ? Icons.verified_user_outlined
                                      : Icons.lock_outline,
                                  color: lockEnabled
                                      ? AppColors.successGreen
                                      : AppColors.primaryOrange,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText(
                                        'App Lock Active',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: lockEnabled
                                            ? AppColors.successGreen
                                            : AppColors.textPrimary,
                                      ),
                                      const SizedBox(height: 2),
                                      const AppText(
                                        'Protect with Fingerprint, PIN, Pattern, or Password',
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Switch(
                                  value: lockEnabled,
                                  onChanged: _controller.toggleAppLock,
                                  activeThumbColor: AppColors.textPrimary,
                                  activeTrackColor: AppColors.successGreen,
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }

                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.lock_open_outlined,
                                color: AppColors.primaryOrange,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: AppText(
                                  'App Lock Security (Optional)',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const AppText(
                            'Secure your app with your phone Fingerprint, PIN, Pattern, or Password.',
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          TextButton.icon(
                            onPressed: _controller.openPhoneLockSettings,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: AppColors.primaryOrange,
                            ),
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: const AppText(
                              'Set Phone Screen Lock',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Launch Gym Dashboard',
                  trailingIcon: Icons.arrow_forward,
                  borderRadius: 25,
                  onPressed: () => _controller.saveSetupAndLaunch(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
