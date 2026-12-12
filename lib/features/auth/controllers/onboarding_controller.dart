import 'package:flutter/material.dart';
import 'package:ironpulse/core/database/hive_service.dart';
import 'package:ironpulse/core/routes/app_routes.dart';

// Onboarding-ile oro slide-um kaanikkanulla data model.
class OnboardingSlide {
  final IconData icon;
  final String title;
  final String subtitle;

  const OnboardingSlide({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

// Onboarding screen-inte page state, Skip, Next, Get Started logic handle cheyyunna controller.
class OnboardingController extends ChangeNotifier {
  final PageController pageController = PageController();

  final List<OnboardingSlide> slides = const [
    OnboardingSlide(
      icon: Icons.fitness_center_rounded,
      title: 'Manage Your Gym Effortlessly',
      subtitle:
          'Add members, assign trainers, and organize membership plans in one clean dashboard.',
    ),
    OnboardingSlide(
      icon: Icons.notifications_active_rounded,
      title: 'Never Miss a Fee or Renewal',
      subtitle:
          'Track pending dues, monitor 12-month revenue, and get instant alerts before plans expire.',
    ),
    OnboardingSlide(
      icon: Icons.verified_user_rounded,
      title: '100% Offline & Secure',
      subtitle:
          'All your gym data stays safely on your device—protected by Fingerprint, PIN, Pattern, or Password.',
    ),
  ];

  int currentPage = 0;

  // Ippol last slide (Get Started) aano enn check cheyyan.
  bool get isLastPage => currentPage == slides.length - 1;

  // Bottom button-il 'Next' aano 'Get Started' aano kaanikkendath enn decide cheyyan.
  String get primaryButtonText => isLastPage ? 'Get Started' : 'Next';

  // Page swipe cheyyumpol active dot indicator update cheyyan.
  void onPageChanged(int index) {
    if (currentPage == index) return;
    currentPage = index;
    notifyListeners();
  }

  // Next slide-ilekk pokan, allenkil last slide aanenkil onboarding finish cheyyan.
  Future<void> onPrimaryAction(BuildContext context) async {
    if (!isLastPage) {
      await pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }
    await completeOnboarding(context);
  }

  // isOnboardingDone = true Hive-il save cheythu GymSetupScreen-ilekk pokan.
  Future<void> completeOnboarding(BuildContext context) async {
    await HiveService.setOnboardingDone(true);
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.gymSetup);
    }
  }

  // Screen close aakumpol PageController dispose cheyyan.
  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
