import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';
import 'package:ironpulse/features/auth/controllers/onboarding_controller.dart';

class OnboardingScreen extends StatelessWidget {
  final OnboardingController controller;

  const OnboardingScreen({super.key, required this.controller});

  // 3-slide onboarding PageView, Skip button, animated dots, Next/Get Started UI build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => controller.completeOnboarding(context),
                    child: const AppText(
                      'Skip',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: controller.pageController,
                  itemCount: controller.slides.length,
                  onPageChanged: controller.onPageChanged,
                  itemBuilder: (context, index) {
                    return _OnboardingSlideView(
                      slide: controller.slides[index],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  controller.slides.length,
                  (index) => _PageDotIndicator(
                    isActive: controller.currentPage == index,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: controller.primaryButtonText,
                trailingIcon: Icons.arrow_forward,
                borderRadius: 28,
                height: 52,
                textColor: AppColors.background,
                iconColor: AppColors.background,
                onPressed: () => controller.onPrimaryAction(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlideView extends StatelessWidget {
  final OnboardingSlide slide;

  const _OnboardingSlideView({required this.slide});

  // Oro onboarding slide-inteyum icon, title, subtitle centered aayi build cheyyan.
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryOrange.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryOrange.withValues(alpha: 0.16),
                          blurRadius: 28,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      slide.icon,
                      size: 52,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 36),
                  AppText(
                    slide.title,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  AppText(
                    slide.subtitle,
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PageDotIndicator extends StatelessWidget {
  final bool isActive;

  const _PageDotIndicator({required this.isActive});

  // Active page kaanikkunna animated dot indicator build cheyyan.
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 26 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryOrange : AppColors.border,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
