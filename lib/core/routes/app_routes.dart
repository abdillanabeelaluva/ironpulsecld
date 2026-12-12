import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';
import 'package:ironpulse/features/attendance/views/attendance_screen.dart';
import 'package:ironpulse/features/auth/controllers/onboarding_controller.dart';
import 'package:ironpulse/features/auth/views/gym_setup_screen.dart';
import 'package:ironpulse/features/auth/views/lock_screen.dart';
import 'package:ironpulse/features/auth/views/onboarding_screen.dart';
import 'package:ironpulse/features/auth/views/select_role_screen.dart';
import 'package:ironpulse/features/auth/views/splash_screen.dart';
import 'package:ironpulse/features/dashboard/views/dashboard_screen.dart';
import 'package:ironpulse/features/fees/views/expiring_soon_screen.dart';
import 'package:ironpulse/features/fees/views/fee_renewal_screen.dart';
import 'package:ironpulse/features/fees/views/pending_dues_screen.dart';
import 'package:ironpulse/features/fees/views/revenue_screen.dart';
import 'package:ironpulse/features/members/controllers/member_controller.dart';
import 'package:ironpulse/features/members/views/add_member_screen.dart';
import 'package:ironpulse/features/members/views/member_detail_screen.dart';
import 'package:ironpulse/features/members/views/members_list_screen.dart';
import 'package:ironpulse/features/members/views/removed_members_screen.dart';
import 'package:ironpulse/features/settings/views/settings_screen.dart';
import 'package:ironpulse/features/trainers/views/add_trainer_screen.dart';
import 'package:ironpulse/features/trainers/views/trainer_detail_screen.dart';
import 'package:ironpulse/features/trainers/views/trainers_list_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String gymSetup = '/gym-setup';
  static const String selectRole = '/select-role';
  static const String lock = '/lock';
  static const String dashboard = '/dashboard';
  static const String membersList = '/members-list';
  static const String addMember = '/add-member';
  static const String memberDetail = '/member-detail';
  static const String removedMembers = '/removed-members';
  static const String trainersList = '/trainers-list';
  static const String addTrainer = '/add-trainer';
  static const String trainerDetail = '/trainer-detail';
  static const String feeRenewal = '/fee-renewal';
  static const String pendingDues = '/pending-dues';
  static const String expiringSoon = '/expiring-soon';
  static const String revenue = '/revenue';
  static const String attendance = '/attendance';
  static const String settings = '/settings';

  // Appile ella named routes-um athinte screens-um map cheyyanulla getter.
  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => SplashScreen(),
        onboarding: (_) => const _OnboardingRoute(),
        gymSetup: (_) => GymSetupScreen(),
        selectRole: (_) => const SelectRoleScreen(),
        lock: (_) => const LockScreen(),
        dashboard: (_) => DashboardScreen(),
        membersList: (_) => const MembersListScreen(),
        addMember: (_) => const _AddMemberRoute(),
        memberDetail: (_) => const MemberDetailScreen(),
        removedMembers: (_) => const RemovedMembersScreen(),
        trainersList: (_) => const TrainersListScreen(),
        addTrainer: (_) => const _AddTrainerRoute(),
        trainerDetail: (_) => const TrainerDetailScreen(),
        feeRenewal: (_) => const FeeRenewalScreen(),
        pendingDues: (_) => const PendingDuesScreen(),
        expiringSoon: (_) => const ExpiringSoonScreen(),
        revenue: (_) => const RevenueScreen(),
        attendance: (_) => const AttendanceScreen(),
        settings: (_) => const SettingsScreen(),
      };
}

class _AddMemberRoute extends StatefulWidget {
  const _AddMemberRoute();

  // AddMemberRoute-inu state object create cheyyan.
  @override
  State<_AddMemberRoute> createState() => _AddMemberRouteState();
}

class _AddMemberRouteState extends State<_AddMemberRoute> {
  late final MemberController _controller;

  // Screen open aakumpol MemberController initialize cheyyan.
  @override
  void initState() {
    super.initState();
    _controller = MemberController();
  }

  // Screen close aakumpol MemberController dispose cheyyan.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Save button click cheyyumpol member save cheythu result snackbar kaanikkan.
  Future<void> _handleSave() async {
    final error = await _controller.addMember();
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.errorRed,
          content: AppText(error),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.successGreen,
        content: AppText('Member saved successfully'),
      ),
    );
    Navigator.pop(context, true);
  }

  // Optional member photo edukkan Camera / Gallery sheet open cheyyan.
  Future<void> _showPhotoPickerSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final hasPhoto =
            _controller.photoPath != null && _controller.photoPath!.isNotEmpty;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Member Photo (Optional)',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 12),
                AppCard(
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _controller.pickPhotoFromCamera();
                  },
                  child: const Row(
                    children: [
                      Icon(
                        Icons.camera_alt_outlined,
                        color: AppColors.primaryOrange,
                      ),
                      SizedBox(width: 12),
                      AppText('Take Photo with Camera', fontSize: 14),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                AppCard(
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _controller.pickPhotoFromGallery();
                  },
                  child: const Row(
                    children: [
                      Icon(
                        Icons.photo_library_outlined,
                        color: AppColors.primaryOrange,
                      ),
                      SizedBox(width: 12),
                      AppText('Choose from Gallery', fontSize: 14),
                    ],
                  ),
                ),
                if (hasPhoto) ...[
                  const SizedBox(height: 10),
                  AppCard(
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _controller.clearPhoto();
                    },
                    child: const Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: AppColors.errorRed,
                        ),
                        SizedBox(width: 12),
                        AppText(
                          'Remove Photo',
                          fontSize: 14,
                          color: AppColors.errorRed,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // MemberController-ne AddEditMemberScreen UI-umayi connect cheyyan.
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return AddEditMemberScreen(
          photoPath: _controller.photoPath,
          onPickPhotoTap: _showPhotoPickerSheet,
          nameController: _controller.nameController,
          phoneController: _controller.phoneController,
          weightController: _controller.weightController,
          heightController: _controller.heightController,
          allergiesController: _controller.allergiesController,
          injuryController: _controller.injuryController,
          amountPaidController: _controller.amountPaidController,
          selectedBloodGroup: _controller.selectedBloodGroup,
          onBloodGroupChanged: (group) =>
              _controller.selectBloodGroup(group.label),
          selectedFitnessGoal: _controller.selectedFitnessGoal?.label,
          onFitnessGoalChanged: _controller.selectFitnessGoal,
          planOptions: _controller.planOptions,
          selectedPlan: _controller.selectedPlanLabel,
          onPlanChanged: _controller.selectPlanByLabel,
          selectedPaymentMode: _controller.selectedPaymentMode?.label,
          onPaymentModeChanged: _controller.selectPaymentMode,
          planFeeLabel: _controller.planFeeLabel,
          totalPlanFeeText: _controller.totalPlanFeeText,
          validityText: _controller.validityText,
          balanceDueText: _controller.balanceDueText,
          paymentBreakdownText: _controller.paymentBreakdownText,
          onAmountPaidChanged: _controller.onAmountPaidChanged,
          isPersonalTraining: _controller.isPersonalTraining,
          onTrainingTypeChanged: _controller.setTrainingType,
          trainerOptions: _controller.trainerOptions,
          selectedTrainer: _controller.selectedTrainer,
          onTrainerChanged: _controller.selectTrainer,
          isSaving: _controller.isSaving,
          onSaveTap: _handleSave,
        );
      },
    );
  }
}

class _AddTrainerRoute extends StatefulWidget {
  const _AddTrainerRoute();

  // AddTrainerRoute-inu state object create cheyyan.
  @override
  State<_AddTrainerRoute> createState() => _AddTrainerRouteState();
}

class _AddTrainerRouteState extends State<_AddTrainerRoute> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _shiftTimingController = TextEditingController();
  bool _isPersonalTrainer = true;

  // Screen close aakumpol text controllers dispose cheyyan.
  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _shiftTimingController.dispose();
    super.dispose();
  }

  // AddEditTrainerScreen UI-umayi local UI controllers connect cheyyan.
  @override
  Widget build(BuildContext context) {
    return AddEditTrainerScreen(
      nameController: _nameController,
      phoneController: _phoneController,
      shiftTimingController: _shiftTimingController,
      isPersonalTrainer: _isPersonalTrainer,
      onRoleChanged: (isPt) => setState(() => _isPersonalTrainer = isPt),
    );
  }
}

class _OnboardingRoute extends StatefulWidget {
  const _OnboardingRoute();

  // OnboardingRoute-inu state object create cheyyan.
  @override
  State<_OnboardingRoute> createState() => _OnboardingRouteState();
}

class _OnboardingRouteState extends State<_OnboardingRoute> {
  late final OnboardingController _controller;

  // Screen open aakumpol OnboardingController initialize cheyyan.
  @override
  void initState() {
    super.initState();
    _controller = OnboardingController();
  }

  // Screen close aakumpol OnboardingController dispose cheyyan.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // OnboardingController-ne OnboardingScreen UI-umayi connect cheyyan.
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return OnboardingScreen(controller: _controller);
      },
    );
  }
}
