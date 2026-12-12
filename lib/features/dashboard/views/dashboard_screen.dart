import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/widgets.dart';
import 'package:ironpulse/features/dashboard/controllers/dashboard_controller.dart';
import 'package:ironpulse/features/dashboard/models/dashboard_model.dart';
import 'package:ironpulse/features/dashboard/views/add_new_person_sheet.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  final DashboardController _controller = DashboardController();

  // Amount Indian Rupee format-il (e.g., 14,500) format cheythu UI-il kaanikkan.
  String _formatAmount(double amount) =>
      NumberFormat('#,##0', 'en_IN').format(amount.round());

  // Home dashboard screeninte full UI (Hive data listen cheythu) build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller.dashboardListenable,
          builder: (context, _) {
            final DashboardModel data = _controller.data;
            final String gymName = data.gymName ?? 'IRON PULSE GYM';

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DashboardHeader(
                    gymName: gymName,
                    totalMembersCount: data.totalMembersCount,
                    activeMembersCount: data.activeMembersCount,
                    activeTrainersCount: data.activeTrainersCount,
                    onSearchTap: _controller.toggleSearch,
                    onSettingsTap: () => _controller.openSettings(context),
                  ),
                  if (_controller.isSearchOpen.value) ...[
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Search Expiring & Expired',
                      hint: 'Search by name or phone...',
                      controller: _controller.searchController,
                      prefixIcon: Icons.search,
                      suffixIcon: IconButton(
                        onPressed: _controller.toggleSearch,
                        icon: const Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  AppButton(
                    text: 'Add Member',
                    icon: Icons.add,
                    onPressed: () => _controller.openAddMember(context),
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    onTap: () => _controller.openPendingDues(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                'Pending Dues',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 6),
                              AppText(
                                '₹${_formatAmount(data.pendingDuesAmount)}',
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.errorRed,
                              ),
                            ],
                          ),
                        ),
                        AppButton(
                          text: 'Collect',
                          trailingIcon: Icons.arrow_forward,
                          width: null,
                          height: 36,
                          borderRadius: 20,
                          fontSize: 12,
                          iconSize: 14,
                          color: AppColors.border,
                          iconColor: AppColors.errorRed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          onPressed: () => _controller.openPendingDues(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: AppCard(
                            onTap: () => _controller.openRevenueHistory(context),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const AppText(
                                  'This Month Revenue',
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                  maxLines: 2,
                                ),
                                const SizedBox(height: 8),
                                AppText(
                                  '₹${_formatAmount(data.thisMonthRevenue)}',
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryOrange,
                                ),
                                const SizedBox(height: 6),
                                AppText(
                                  data.revenueComparisonText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: data.revenueComparisonText
                                          .startsWith('-')
                                      ? AppColors.errorRed
                                      : AppColors.successGreen,
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppCard(
                            onTap: () => _controller.openRevenueHistory(context),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const AppText(
                                  'Last Month',
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                  maxLines: 2,
                                ),
                                const SizedBox(height: 8),
                                AppText(
                                  '₹${_formatAmount(data.lastMonthRevenue)}',
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                                const SizedBox(height: 6),
                                AppText(
                                  '12-Mo: ₹${_formatAmount(data.twelveMonthRevenueTotal)} ›',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primaryOrange,
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatSummaryCard(
                            value: '${data.expiringIn3DaysCount}',
                            label: 'Expiring\nin 3 Days',
                            valueColor: AppColors.primaryOrange,
                            onTap: () => _controller.openExpiringSoon(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatSummaryCard(
                            value: '${data.reAdmissionCount}',
                            label: '3-Mo\nRe-Admission',
                            valueColor: AppColors.textPrimary,
                            onTap: () =>
                                _controller.openRemovedMembers(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatSummaryCard(
                            value: '${data.pendingCount}',
                            label: 'Pending',
                            valueColor: AppColors.errorRed,
                            onTap: () => _controller.openPendingDues(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _MemberAlertSection(
                    title: 'Fees Expiring in 3 Days',
                    countText: '${data.expiringIn3DaysCount} Members',
                    countColor: AppColors.primaryOrange,
                    emptyText: 'No fees expiring in the next 3 days',
                    items: data.expiringMembers,
                    onHeaderActionTap: () =>
                        _controller.openExpiringSoon(context),
                    onMemberTap: (id) =>
                        _controller.openMemberDetail(context, id),
                    onRenewTap: (id) =>
                        _controller.openFeeRenewal(context, id),
                  ),
                  const SizedBox(height: 22),
                  _MemberAlertSection(
                    title: 'Expired Members',
                    countText: '${data.expiredMembersCount} Members',
                    countColor: AppColors.errorRed,
                    emptyText: 'No expired memberships',
                    items: data.expiredMembers,
                    onHeaderActionTap: () =>
                        _controller.openPendingDues(context),
                    onMemberTap: (id) =>
                        _controller.openMemberDetail(context, id),
                    onRenewTap: (id) =>
                        _controller.openFeeRenewal(context, id),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final gymName = _controller.data.gymName ?? 'IRON PULSE GYM';
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => AddNewPersonSheet(gymName: gymName),
          );
        },
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: AppColors.textPrimary,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: _DashboardBottomBar(
        onMembersTap: () => _controller.openMembersList(context),
        onAttendanceTap: () => _controller.openAttendance(context),
        onTrainersTap: () => _controller.openTrainersList(context),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final String gymName;
  final int totalMembersCount;
  final int activeMembersCount;
  final int activeTrainersCount;
  final VoidCallback onSearchTap;
  final VoidCallback onSettingsTap;

  const _DashboardHeader({
    required this.gymName,
    required this.totalMembersCount,
    required this.activeMembersCount,
    required this.activeTrainersCount,
    required this.onSearchTap,
    required this.onSettingsTap,
  });

  // Active members, total members, trainers count cherthu header status line undakkan.
  String get _statusText {
    final memberText = totalMembersCount > activeMembersCount
        ? '$activeMembersCount Active / $totalMembersCount Total'
        : '$activeMembersCount Active Members';
    final trainerText =
        activeTrainersCount > 0 ? ' • $activeTrainersCount Trainers' : ' • Offline';
    return '$memberText$trainerText';
  }

  // Top header-il gym logo, peru, active count, search/settings buttons build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 40,
          height: 40,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                gymName,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                maxLines: 1,
              ),
              const SizedBox(height: 2),
              AppText(
                _statusText,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.successGreen,
                maxLines: 2,
              ),
            ],
          ),
        ),
        _HeaderIconButton(
          icon: Icons.search,
          onTap: onSearchTap,
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          icon: Icons.settings_outlined,
          onTap: onSettingsTap,
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  // Header-ile circular search/settings icon button build cheyyan.
  @override
  Widget build(BuildContext context) {
    return AppCard(
      width: 40,
      height: 40,
      borderRadius: 20,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Center(
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}

class _StatSummaryCard extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final VoidCallback onTap;

  const _StatSummaryCard({
    required this.value,
    required this.label,
    required this.valueColor,
    required this.onTap,
  });

  // Dashboard-ile 3 small summary stat cards (count + label) build cheyyan.
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppText(
            value,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
          const SizedBox(height: 6),
          AppText(
            label,
            fontSize: 11,
            color: AppColors.textSecondary,
            textAlign: TextAlign.center,
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}

class _MemberAlertSection extends StatelessWidget {
  final String title;
  final String countText;
  final Color countColor;
  final String emptyText;
  final List<ExpiringMemberItem> items;
  final VoidCallback onHeaderActionTap;
  final ValueChanged<String> onMemberTap;
  final ValueChanged<String> onRenewTap;

  const _MemberAlertSection({
    required this.title,
    required this.countText,
    required this.countColor,
    required this.emptyText,
    required this.items,
    required this.onHeaderActionTap,
    required this.onMemberTap,
    required this.onRenewTap,
  });

  // Expiring allengil expired members alert list-um empty state card-um build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: AppText(
                title,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                maxLines: 2,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onHeaderActionTap,
              child: AppText(
                countText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: countColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          AppCard(
            width: double.infinity,
            child: Center(
              child: AppText(
                emptyText,
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          )
        else
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _ExpiringMemberCard(
              item: items[i],
              onCardTap: () => onMemberTap(items[i].id),
              onRenewTap: () => onRenewTap(items[i].id),
            ),
          ],
      ],
    );
  }
}

class _ExpiringMemberCard extends StatelessWidget {
  final ExpiringMemberItem item;
  final VoidCallback onCardTap;
  final VoidCallback onRenewTap;

  const _ExpiringMemberCard({
    required this.item,
    required this.onCardTap,
    required this.onRenewTap,
  });

  // Fee expire aakan pokunna allengil expired aaya oro member card-um build cheyyan.
  @override
  Widget build(BuildContext context) {
    final Color accentColor =
        item.isExpired ? AppColors.errorRed : AppColors.primaryOrange;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      onTap: onCardTap,
      child: Row(
        children: [
          AppCard(
            width: 40,
            height: 40,
            borderRadius: 20,
            padding: EdgeInsets.zero,
            color: accentColor.withValues(alpha: 0.14),
            borderColor: accentColor.withValues(alpha: 0.35),
            child: Center(
              child: AppText(
                item.initials,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  item.name,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                ),
                const SizedBox(height: 3),
                AppText(
                  item.subtitle,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: accentColor,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppCard(
            width: 34,
            height: 34,
            borderRadius: 17,
            padding: EdgeInsets.zero,
            color: AppColors.successGreen.withValues(alpha: 0.12),
            borderColor: AppColors.successGreen.withValues(alpha: 0.35),
            child: const Center(
              child: Icon(
                Icons.call,
                size: 16,
                color: AppColors.successGreen,
              ),
            ),
          ),
          const SizedBox(width: 8),
          AppButton(
            text: 'Renew',
            width: null,
            height: 34,
            borderRadius: 18,
            fontSize: 12,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            onPressed: onRenewTap,
          ),
        ],
      ),
    );
  }
}

class _DashboardBottomBar extends StatelessWidget {
  final VoidCallback onMembersTap;
  final VoidCallback onAttendanceTap;
  final VoidCallback onTrainersTap;

  const _DashboardBottomBar({
    required this.onMembersTap,
    required this.onAttendanceTap,
    required this.onTrainersTap,
  });

  // Members, Attendance, Trainers navigation ullla bottom bar build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardSurface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 62),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.people_outline,
                    label: 'Members',
                    onTap: onMembersTap,
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.event_available_outlined,
                    label: 'Attendance',
                    onTap: onAttendanceTap,
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.groups_outlined,
                    label: 'Trainers',
                    onTap: onTrainersTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  // Bottom bar-ile oro icon + label tab item build cheyyan.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: AppColors.textSecondary),
            const SizedBox(height: 4),
            AppText(
              label,
              fontSize: 11,
              color: AppColors.textSecondary,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
