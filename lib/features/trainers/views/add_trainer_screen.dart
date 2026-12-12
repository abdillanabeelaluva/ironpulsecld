import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';

class AddEditTrainerScreen extends StatelessWidget {
  // Header & Photo Options
  final String title;
  final String? subtitle;
  final String? photoPath;
  final VoidCallback? onBackTap;
  final VoidCallback? onPickPhotoTap;

  // Text Controllers
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController shiftTimingController;

  // Role & Shift Options
  final bool isPersonalTrainer;
  final ValueChanged<bool>? onRoleChanged;
  final bool readOnlyShift;
  final VoidCallback? onShiftTap;

  // Submit Action
  final String saveButtonText;
  final bool isSaving;
  final VoidCallback? onSaveTap;

  const AddEditTrainerScreen({
    super.key,
    this.title = 'Add / Edit Trainer',
    this.subtitle,
    this.photoPath,
    this.onBackTap,
    this.onPickPhotoTap,
    required this.nameController,
    required this.phoneController,
    required this.shiftTimingController,
    this.isPersonalTrainer = true,
    this.onRoleChanged,
    this.readOnlyShift = false,
    this.onShiftTap,
    this.saveButtonText = 'Save Trainer',
    this.isSaving = false,
    this.onSaveTap,
  });

  // Add/Edit trainer screeninte full UI form build cheyyan.
  @override
  Widget build(BuildContext context) {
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
              subtitle ?? 'IRON PULSE GYM • Staff Roster',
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
                color: AppColors.primaryOrange.withValues(alpha: 0.12),
                borderColor: AppColors.primaryOrange.withValues(alpha: 0.45),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: const AppText(
                  'TRAINER',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryOrange,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                                  Icons.fitness_center,
                                  color: AppColors.primaryOrange,
                                  size: 30,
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
                      'Upload Trainer Photo',
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: 'Trainer Name',
              hint: 'Enter trainer name',
              controller: nameController,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Phone Number',
              hint: '+91 97654 32108',
              controller: phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            const AppText(
              'Trainer Role',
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
                      child: _TrainerRoleOption(
                        label: 'Personal Trainer',
                        isSelected: isPersonalTrainer,
                        onTap: () => onRoleChanged?.call(true),
                      ),
                    ),
                    Expanded(
                      child: _TrainerRoleOption(
                        label: 'Normal Trainer',
                        isSelected: !isPersonalTrainer,
                        onTap: () => onRoleChanged?.call(false),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Shift Timing',
              hint: '06:00 AM - 02:00 PM',
              controller: shiftTimingController,
              prefixIcon: Icons.access_time,
              readOnly: readOnlyShift,
              onTap: onShiftTap,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: AppButton(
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
        ),
      ),
    );
  }
}

class _TrainerRoleOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _TrainerRoleOption({
    required this.label,
    required this.isSelected,
    this.onTap,
  });

  // Personal Trainer / Normal Trainer segmented option tab build cheyyan.
  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 9,
      color: isSelected ? AppColors.primaryOrange : Colors.transparent,
      borderColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
      onTap: onTap,
      child: Center(
        child: AppText(
          label,
          fontSize: 12.5,
          textAlign: TextAlign.center,
          maxLines: 2,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: isSelected ? AppColors.background : AppColors.textSecondary,
        ),
      ),
    );
  }
}
