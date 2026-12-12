import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';
import 'package:ironpulse/features/auth/controllers/auth_controller.dart';

class SplashScreen extends StatelessWidget {
  SplashScreen({super.key});

  final AuthController _controller = AuthController();

  // Splash logo UI-um 1 second kazhinju varunna unlock retry option-um build cheyyan.
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _controller.startSplashFlow(context),
    );

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const Spacer(),
                  Image.asset(
                    'assets/images/logo.png',
                    width: 130,
                    height: 130,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  AppText(
                    _controller.gymName,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: 1.5,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const AppText(
                    '100% Offline Gym Management',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  ValueListenableBuilder<bool>(
                    valueListenable: _controller.showUnlockRetry,
                    builder: (context, showRetry, _) {
                      if (!showRetry) {
                        return const AppText(
                          'v1.0.0',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          textAlign: TextAlign.center,
                        );
                      }

                      return AppCard(
                        width: double.infinity,
                        borderRadius: 16,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ValueListenableBuilder<String>(
                              valueListenable: _controller.authStatus,
                              builder: (context, status, _) {
                                return AppText(
                                  status,
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  textAlign: TextAlign.center,
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            AppButton(
                              text: 'Unlock with Screen Lock',
                              icon: Icons.fingerprint,
                              onPressed: () =>
                                  _controller.authenticateUser(context),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
