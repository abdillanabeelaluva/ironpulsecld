import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ironpulse/core/constants/enums.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';

class AddEditMemberScreen extends StatelessWidget {
  // Header & Photo Options
  final String title;
  final String? subtitle;
  final String? photoPath;
  final VoidCallback? onBackTap;
  final VoidCallback? onPickPhotoTap;

  // Text Controllers (MemberController-il ninnu pass cheyyan)
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController weightController;
  final TextEditingController heightController;
  final TextEditingController allergiesController;
  final TextEditingController injuryController;
  final TextEditingController amountPaidController;

  // Health & Fitness Options
  final List<BloodGroup> bloodGroupOptions;
  final BloodGroup? selectedBloodGroup;
  final ValueChanged<BloodGroup>? onBloodGroupChanged;

  final List<String> fitnessGoalOptions;
  final String? selectedFitnessGoal;
  final ValueChanged<String>? onFitnessGoalChanged;

  // Plan Options (DB-il ninnu varunnath, default empty)
  final List<String> planOptions;
  final String? selectedPlan;
  final ValueChanged<String?>? onPlanChanged;

  // Payment Mode Options (Default null)
  final String? selectedPaymentMode;
  final ValueChanged<String>? onPaymentModeChanged;

  // Partial Payment Display Values (Default 0 & null message)
  final bool showPartialPaymentCard;
  final String planFeeLabel;
  final String totalPlanFeeText;
  final String? validityText;
  final String balanceDueText;
  final String paymentBreakdownText;
  final ValueChanged<String>? onAmountPaidChanged;

  // Training Type & Trainer Options (DB-il ninnu varunnath, default empty/null)
  final bool isPersonalTraining;
  final ValueChanged<bool>? onTrainingTypeChanged;
  final List<String> trainerOptions;
  final String? selectedTrainer;
  final ValueChanged<String?>? onTrainerChanged;

  // Submit Action
  final String saveButtonText;
  final bool isSaving;
  final VoidCallback? onSaveTap;

  const AddEditMemberScreen({
    super.key,
    this.title = 'Add Gym Member',
    this.subtitle,
    this.photoPath,
    this.onBackTap,
    this.onPickPhotoTap,
    required this.nameController,
    required this.phoneController,
    required this.weightController,
    required this.heightController,
    required this.allergiesController,
    required this.injuryController,
    required this.amountPaidController,
    this.bloodGroupOptions = BloodGroup.values,
    this.selectedBloodGroup,
    this.onBloodGroupChanged,
    this.fitnessGoalOptions = const [
      'Fat Loss',
      'Muscle Building',
      'General Fitness',
    ],
    this.selectedFitnessGoal,
    this.onFitnessGoalChanged,
    this.planOptions = const [],
    this.selectedPlan,
    this.onPlanChanged,
    this.selectedPaymentMode,
    this.onPaymentModeChanged,
    this.showPartialPaymentCard = true,
    this.planFeeLabel = 'Total Plan Fee',
    this.totalPlanFeeText = '₹0',
    this.validityText,
    this.balanceDueText = '₹0',
    this.paymentBreakdownText = '₹0 - ₹0 paid',
    this.onAmountPaidChanged,
    this.isPersonalTraining = false,
    this.onTrainingTypeChanged,
    this.trainerOptions = const [],
    this.selectedTrainer,
    this.onTrainerChanged,
    this.saveButtonText = 'Save Member',
    this.isSaving = false,
    this.onSaveTap,
  });

  // Add/Edit gym member screeninte full UI form build cheyyan.
  @override
  Widget build(BuildContext context) {
    final firstRowBloodGroups = bloodGroupOptions.take(4).toList();
    final secondRowBloodGroups = bloodGroupOptions.skip(4).take(4).toList();

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: AppCard(
              width: 36,
              height: 36,
              borderRadius: 18,
              padding: EdgeInsets.zero,
              onTap: onBackTap ?? () => Navigator.pop(context),
              child: const Center(
                child: Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                  size: 18,
                ),
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              title,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 2),
            AppText(
              subtitle ?? 'Auto-Validity',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: AppCard(
                borderRadius: 20,
                color: AppColors.successGreen.withValues(alpha: 0.12),
                borderColor: AppColors.successGreen.withValues(alpha: 0.45),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: const AppText(
                  'OFFLINE',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.successGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Photo Picker
            Center(
              child: GestureDetector(
                onTap: onPickPhotoTap,
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryOrange,
                              width: 1.8,
                            ),
                            image: (photoPath != null && photoPath!.isNotEmpty)
                                ? DecorationImage(
                                    image: FileImage(File(photoPath!)),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: (photoPath == null || photoPath!.isEmpty)
                              ? const Icon(
                                  Icons.person_outline,
                                  color: AppColors.primaryOrange,
                                  size: 32,
                                )
                              : null,
                        ),
                        Positioned(
                          right: -2,
                          bottom: 0,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: AppColors.background,
                              size: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const AppText(
                      'Tap to capture or choose from gallery',
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Basic Info
            AppTextField(
              label: 'Member Name',
              hint: 'Enter member name',
              controller: nameController,
            ),
            const SizedBox(height: 14),

            AppTextField(
              label: 'Phone Number',
              hint: 'Enter phone number',
              controller: phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 22),

            // Health & Fitness Section
            const AppText(
              'Health & Fitness',
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Weight (kg)',
                    hint: '0',
                    controller: weightController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Height (cm)',
                    hint: '0',
                    controller: heightController,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Blood Group Grid
            const AppText(
              'Blood Group',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (int i = 0; i < firstRowBloodGroups.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _ChoiceChipCard(
                      label: firstRowBloodGroups[i].label,
                      isSelected: selectedBloodGroup == firstRowBloodGroups[i],
                      onTap: () =>
                          onBloodGroupChanged?.call(firstRowBloodGroups[i]),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 0; i < secondRowBloodGroups.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _ChoiceChipCard(
                      label: secondRowBloodGroups[i].label,
                      isSelected: selectedBloodGroup == secondRowBloodGroups[i],
                      onTap: () =>
                          onBloodGroupChanged?.call(secondRowBloodGroups[i]),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            // Allergies & Injury History
            AppTextField(
              label: 'Allergies',
              hint: 'Enter allergies or "None"',
              controller: allergiesController,
              maxLines: 3,
            ),
            const SizedBox(height: 14),

            AppTextField(
              label: 'Injury History',
              hint: 'Enter past injuries or "None"',
              controller: injuryController,
              maxLines: 3,
            ),
            const SizedBox(height: 14),

            // Fitness Goal Options
            const AppText(
              'Fitness Goal',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < fitnessGoalOptions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _ChoiceChipCard(
                        label: fitnessGoalOptions[i],
                        isSelected:
                            selectedFitnessGoal == fitnessGoalOptions[i],
                        onTap: () =>
                            onFitnessGoalChanged?.call(fitnessGoalOptions[i]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            const AppText(
              'Optional health details · Update anytime',
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 18),

            // Plan Selector (Null / Empty State Safe)
            const AppText(
              'Plan',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            _DropdownCard(
              value: selectedPlan,
              items: planOptions,
              hintText: planOptions.isEmpty
                  ? 'No plans available'
                  : 'Select membership plan',
              onChanged: onPlanChanged,
            ),
            const SizedBox(height: 16),

            // Payment Mode Options
            const AppText(
              'Payment Mode',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _PaymentModeCard(
                    icon: Icons.smartphone,
                    label: 'UPI / GPay',
                    isSelected: selectedPaymentMode == 'UPI / GPay',
                    onTap: () => onPaymentModeChanged?.call('UPI / GPay'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PaymentModeCard(
                    icon: Icons.payments_outlined,
                    label: 'Cash',
                    isSelected: selectedPaymentMode == 'Cash',
                    onTap: () => onPaymentModeChanged?.call('Cash'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Partial Payment Card (Default ₹0 & Null Validity Message)
            if (showPartialPaymentCard) ...[
              AppCard(
                borderRadius: 14,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'Partial Payment',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: AppText(
                            planFeeLabel,
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppText(
                          totalPlanFeeText,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Amount Paid (₹)',
                      hint: '0',
                      controller: amountPaidController,
                      prefixIcon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                      onChanged: onAmountPaidChanged,
                    ),
                    const SizedBox(height: 12),
                    AppCard(
                      borderRadius: 10,
                      color: AppColors.primaryOrange.withValues(alpha: 0.1),
                      borderColor:
                          AppColors.primaryOrange.withValues(alpha: 0.3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_outlined,
                            color: AppColors.primaryOrange,
                            size: 15,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppText(
                              (validityText != null &&
                                      validityText!.trim().isNotEmpty)
                                  ? validityText!
                                  : 'No plan selected · Validity not set',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: AppText(
                            'Balance Due',
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppCard(
                          borderRadius: 8,
                          color:
                              AppColors.primaryOrange.withValues(alpha: 0.15),
                          borderColor:
                              AppColors.primaryOrange.withValues(alpha: 0.4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: AppText(
                            balanceDueText,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AppText(
                      paymentBreakdownText,
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],

            // Training Type Segmented Selector
            const AppText(
              'Training Type',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            AppCard(
              padding: const EdgeInsets.all(4),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: AppCard(
                        borderRadius: 9,
                        color: isPersonalTraining
                            ? AppColors.primaryOrange
                            : Colors.transparent,
                        borderColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 6,
                        ),
                        onTap: () => onTrainingTypeChanged?.call(true),
                        child: Center(
                          child: AppText(
                            'Personal Training (PT)',
                            fontSize: 12.5,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            fontWeight: isPersonalTraining
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: isPersonalTraining
                                ? AppColors.background
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: AppCard(
                        borderRadius: 9,
                        color: !isPersonalTraining
                            ? AppColors.primaryOrange
                            : Colors.transparent,
                        borderColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 6,
                        ),
                        onTap: () => onTrainingTypeChanged?.call(false),
                        child: Center(
                          child: AppText(
                            'Normal',
                            fontSize: 12.5,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            fontWeight: !isPersonalTraining
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: !isPersonalTraining
                                ? AppColors.background
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Assign Personal Trainer Dropdown (Null / Empty State Safe)
            if (isPersonalTraining) ...[
              const AppText(
                'Assign Personal Trainer',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 6),
              _DropdownCard(
                value: selectedTrainer,
                items: trainerOptions,
                hintText: trainerOptions.isEmpty
                    ? 'No trainers added yet'
                    : 'Select Personal Trainer',
                onChanged: onTrainerChanged,
              ),
              const SizedBox(height: 24),
            ] else
              const SizedBox(height: 8),

            // Save Member Button
            AppButton(
              text: saveButtonText,
              icon: Icons.check_circle_outline,
              textColor: AppColors.background,
              iconColor: AppColors.background,
              borderRadius: 28,
              height: 52,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              isLoading: isSaving,
              onPressed: onSaveTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceChipCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _ChoiceChipCard({
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  // Blood group / fitness goal select cheyyanulla chip card build cheyyan.
  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 10,
      color: isSelected
          ? AppColors.primaryOrange.withValues(alpha: 0.14)
          : AppColors.cardSurface,
      borderColor: isSelected ? AppColors.primaryOrange : AppColors.border,
      borderWidth: isSelected ? 1.4 : 1,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      onTap: onTap,
      child: Center(
        child: AppText(
          label,
          fontSize: 11.5,
          textAlign: TextAlign.center,
          maxLines: 2,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: isSelected ? AppColors.primaryOrange : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _DropdownCard extends StatelessWidget {
  final String? value;
  final List<String> items;
  final String hintText;
  final ValueChanged<String?>? onChanged;

  const _DropdownCard({
    required this.value,
    required this.items,
    required this.hintText,
    this.onChanged,
  });

  // Plan / trainer select cheyyanulla dark dropdown card build cheyyan.
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : null,
          hint: AppText(
            hintText,
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
          isExpanded: true,
          dropdownColor: AppColors.cardSurface,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textSecondary,
            size: 20,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: AppText(
                    item,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
              .toList(),
          onChanged: items.isEmpty ? null : onChanged,
        ),
      ),
    );
  }
}

class _PaymentModeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _PaymentModeCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.onTap,
  });

  // UPI / Cash payment mode select cheyyanulla card build cheyyan.
  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: isSelected
          ? AppColors.primaryOrange.withValues(alpha: 0.12)
          : AppColors.cardSurface,
      borderColor: isSelected ? AppColors.primaryOrange : AppColors.border,
      borderWidth: isSelected ? 1.5 : 1,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color:
                isSelected ? AppColors.primaryOrange : AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          AppText(
            label,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color:
                isSelected ? AppColors.primaryOrange : AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
