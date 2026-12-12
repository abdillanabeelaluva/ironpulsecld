import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ironpulse/core/database/hive_service.dart';
import 'package:ironpulse/core/routes/app_routes.dart';
import 'package:ironpulse/features/dashboard/models/dashboard_model.dart';
import 'package:ironpulse/features/members/models/member_model.dart';

// DashboardScreen-ile ella Hive data reading, calculations, navigation enniva nadathunna controller.
class DashboardController {
  // Search bar-il type cheyyunna text edukkanulla controller.
  final TextEditingController searchController = TextEditingController();

  // Top-ile search bar open aano closed aano enn UI-ye ariyikkanulla notifier.
  final ValueNotifier<bool> isSearchOpen = ValueNotifier<bool>(false);

  // Hive boxes-ilum (settings, members, payments, trainers) search bar-ilum undakunna mattangal listen cheyyan.
  Listenable get dashboardListenable => Listenable.merge([
        HiveService.settingsBox.listenable(),
        HiveService.membersBox.listenable(),
        HiveService.paymentsBox.listenable(),
        HiveService.trainersBox.listenable(),
        searchController,
        isSearchOpen,
      ]);

  // DateTime-il ninnum time ozhivakki Year, Month, Day mathram edukkan.
  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  // Hive field (String allenkil DateTime) safe aayi local DateTime aakki maattan.
  DateTime? _parseLocalDate(dynamic raw) {
    if (raw is DateTime) return raw.toLocal();
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString().trim())?.toLocal();
  }

  // Hive field (num allenkil numeric String) safe aayi double aakki maattan.
  double _parseDouble(dynamic raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim()) ?? 0.0;
    return 0.0;
  }

  // Hive box-il ninnum varunna raw value safe aayi Map aakki maattan.
  Map<dynamic, dynamic>? _asRecordMap(dynamic raw) {
    if (raw is Map<dynamic, dynamic>) return raw;
    if (raw is MemberModel) return raw.toMap();
    return null;
  }

  // Hive boxes-il ninnu data eduthu complete DashboardModel build cheyyunna main getter.
  DashboardModel get data {
    // Settings box-il ninnu gym name edukkunnu (set cheythittillel null aakum).
    final rawName = HiveService.settingsBox.get('gym_name');
    final String? gymName =
        (rawName is String && rawName.trim().isNotEmpty) ? rawName : null;

    final today = _dateOnly(DateTime.now());
    final ninetyDaysAgo = today.subtract(const Duration(days: 90));
    final query = searchController.text.trim().toLowerCase();

    // Members box-il store cheytha ella records-um edukkunnu.
    final allMembers = HiveService.membersBox.values
        .map(_asRecordMap)
        .whereType<Map<dynamic, dynamic>>()
        .toList();

    // Removed allatha active members-ine mathram filter cheyyunnu.
    final activeMembers = allMembers.where((m) {
      final status = (m['status'] ?? 'Active').toString().trim().toLowerCase();
      return status != 'removed';
    }).toList();

    // Trainers box-il ninnu active trainers-inte ennam kanakkakkunnu.
    final activeTrainersCount = HiveService.trainersBox.values
        .whereType<Map<dynamic, dynamic>>()
        .where((t) {
      final status = (t['status'] ?? 'Active').toString().trim().toLowerCase();
      return status != 'removed' && status != 'inactive';
    }).length;

    // Calculations-nu vendiya counters & lists.
    int pendingCount = 0;
    double pendingDuesAmount = 0.0;
    int reAdmissionCount = 0;
    int expiringTotalCount = 0;
    int expiredTotalCount = 0;
    final List<ExpiringMemberItem> expiringList = [];
    final List<ExpiringMemberItem> expiredList = [];

    // Oro active member-inteyum remaining balance-um expiry date-um check cheyyunnu.
    for (final m in activeMembers) {
      final parsedDue = _parseLocalDate(m['expiryDate'] ?? m['nextDueDate']);
      final dueDate = parsedDue != null ? _dateOnly(parsedDue) : null;

      // Actual unpaid / remaining balance sum cheyyunnu (partial payment & overdue fallback sahitham).
      final remainingBalance = _resolveRemainingBalance(m, dueDate, today);
      if (remainingBalance > 0) {
        pendingCount++;
        pendingDuesAmount += remainingBalance;
      }

      if (dueDate != null) {
        final daysDifference = dueDate.difference(today).inDays;
        final name = m['name']?.toString() ?? '';
        final phone = m['phone']?.toString() ?? '';

        if (daysDifference < 0) {
          expiredTotalCount++;

          // Re-admission rule ON aanenkilum 90 divasathil kooduthal overdue aanenkilum count koottunnu.
          if (HiveService.reAdmissionRule && dueDate.isBefore(ninetyDaysAgo)) {
            reAdmissionCount++;
          }

          if (_matchesSearch(name, phone, query)) {
            expiredList.add(
              ExpiringMemberItem(
                id: m['id']?.toString() ?? '',
                name: name,
                phone: phone,
                subtitle: _formatExpiredSubtitle(m, -daysDifference),
                initials: _buildInitials(name),
                isExpired: true,
                daysDifference: daysDifference,
              ),
            );
          }
        } else if (daysDifference <= 3) {
          expiringTotalCount++;

          if (_matchesSearch(name, phone, query)) {
            expiringList.add(
              ExpiringMemberItem(
                id: m['id']?.toString() ?? '',
                name: name,
                phone: phone,
                subtitle: _formatExpirySubtitle(m, daysDifference),
                initials: _buildInitials(name),
                isExpired: false,
                daysDifference: daysDifference,
              ),
            );
          }
        }
      }
    }

    // Nearest expiry aadyam kaanikkan sort cheyyunnu.
    expiringList.sort((a, b) => a.daysDifference.compareTo(b.daysDifference));
    // Most recently expired aadyam kaanikkan sort cheyyunnu.
    expiredList.sort((a, b) => b.daysDifference.compareTo(a.daysDifference));

    // Kazhinja 12 calendar masathe monthly revenue buckets build cheyyunnu.
    final now = DateTime.now();
    final List<DateTime> monthsWindow = List.generate(
      12,
      (index) => DateTime(now.year, now.month - (11 - index), 1),
    );
    final Map<String, double> monthlyTotals = {
      for (final m in monthsWindow) _monthKey(m.year, m.month): 0.0,
    };

    // Payments box-ile oro payment-um nokki 12-month buckets-il add cheyyunnu.
    final Set<String> paidMemberIds = <String>{};
    bool hasUnlinkedPaymentRecord = false;
    for (final p
        in HiveService.paymentsBox.values.whereType<Map<dynamic, dynamic>>()) {
      final d = _parseLocalDate(
        p['date'] ?? p['paymentDate'] ?? p['paidDate'] ?? p['createdAt'],
      );
      final amount = _parseDouble(
        p['amount'] ?? p['amountPaid'] ?? p['paidAmount'],
      );
      final memberId = p['memberId']?.toString().trim() ?? '';
      if (memberId.isNotEmpty) {
        paidMemberIds.add(memberId);
      } else {
        hasUnlinkedPaymentRecord = true;
      }
      if (d != null && amount > 0) {
        final key = _monthKey(d.year, d.month);
        if (monthlyTotals.containsKey(key)) {
          monthlyTotals[key] = (monthlyTotals[key] ?? 0.0) + amount;
        }
      }
    }

    // Payments box-il entry illatha pazhaya/direct member records-il amountPaid undel athum include cheyyan.
    if (!hasUnlinkedPaymentRecord) {
      for (final m in allMembers) {
        final memberId = m['id']?.toString().trim() ?? '';
        if (memberId.isNotEmpty && paidMemberIds.contains(memberId)) continue;
        final paid = _parseDouble(m['amountPaid']);
        final joinDate = _parseLocalDate(m['joinDate'] ?? m['createdAt']);
        if (paid > 0 && joinDate != null) {
          final key = _monthKey(joinDate.year, joinDate.month);
          if (monthlyTotals.containsKey(key)) {
            monthlyTotals[key] = (monthlyTotals[key] ?? 0.0) + paid;
          }
        }
      }
    }

    final List<MonthlyRevenueItem> monthlyRevenue = monthsWindow.map((m) {
      final key = _monthKey(m.year, m.month);
      return MonthlyRevenueItem(
        year: m.year,
        month: m.month,
        label: _formatMonthLabel(m),
        amount: monthlyTotals[key] ?? 0.0,
      );
    }).toList();

    final double thisMonthRev =
        monthlyRevenue.isNotEmpty ? monthlyRevenue.last.amount : 0.0;
    final double lastMonthRev = monthlyRevenue.length >= 2
        ? monthlyRevenue[monthlyRevenue.length - 2].amount
        : 0.0;
    final double twelveMonthTotal = monthlyRevenue.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );

    // Kanakkakkiya ella real Hive values-um cherthu DashboardModel return cheyyunnu.
    return DashboardModel(
      gymName: gymName,
      totalMembersCount: allMembers.length,
      activeMembersCount: activeMembers.length,
      activeTrainersCount: activeTrainersCount,
      pendingDuesAmount: pendingDuesAmount,
      thisMonthRevenue: thisMonthRev,
      lastMonthRevenue: lastMonthRev,
      twelveMonthRevenueTotal: twelveMonthTotal,
      monthlyRevenue: monthlyRevenue,
      revenueComparisonText: _comparisonText(thisMonthRev, lastMonthRev),
      expiringIn3DaysCount: expiringTotalCount,
      expiredMembersCount: expiredTotalCount,
      reAdmissionCount: reAdmissionCount,
      pendingCount: pendingCount,
      expiringMembers: expiringList,
      expiredMembers: expiredList,
    );
  }

  // Member-inte unpaid / remaining balance Hive fields-il ninnu safe aayi calculate cheyyan.
  double _resolveRemainingBalance(
    Map<dynamic, dynamic> m,
    DateTime? dueDate,
    DateTime today,
  ) {
    final rawBalance = m['balanceDue'];
    if (rawBalance != null) {
      final balance = _parseDouble(rawBalance);
      return balance > 0 ? balance : 0.0;
    }

    final rawTotalFee = m['totalFee'];
    if (rawTotalFee != null) {
      final paid = _parseDouble(m['amountPaid']);
      final balance = _parseDouble(rawTotalFee) - paid;
      return balance > 0 ? balance : 0.0;
    }

    // Legacy records-il balanceDue/totalFee illengil due date kazhinjaal monthlyFee edukkunnu.
    if (dueDate != null && dueDate.isBefore(today)) {
      final fee = _parseDouble(m['monthlyFee']);
      return fee > 0 ? fee : 0.0;
    }

    return 0.0;
  }

  // Search query empty aanengilum name/phone match cheyyunnuvenkilum true tharan.
  bool _matchesSearch(String name, String phone, String query) {
    if (query.isEmpty) return true;
    return name.toLowerCase().contains(query) ||
        phone.toLowerCase().contains(query);
  }

  // Member map-il ninnum plan tag-um PT tag-um edukkan.
  String _planAndPtPrefix(Map<dynamic, dynamic> m) {
    final rawPlanType = m['planType']?.toString().trim();
    final int? planMonths = (m['planMonths'] as num?)?.toInt();
    final String plan = (rawPlanType != null && rawPlanType.isNotEmpty)
        ? rawPlanType
        : (planMonths != null
            ? (planMonths == 1 ? 'Monthly' : '$planMonths Months')
            : 'Monthly');
    final hasPt =
        m['hasPersonalTrainer'] == true || m['isPersonalTraining'] == true;
    final ptTag = hasPt ? ' • PT' : '';
    return '$plan$ptTag';
  }

  // Plan type, PT status, bakki divasangal enniva cherthu subtitle string undakkan.
  String _formatExpirySubtitle(Map<dynamic, dynamic> m, int daysLeft) {
    final prefix = _planAndPtPrefix(m);
    final status = daysLeft == 0
        ? 'Expires Today'
        : daysLeft == 1
            ? 'Expires Tomorrow'
            : '$daysLeft Days Left';
    return '$prefix • $status';
  }

  // Expired member-inte overdue divasangal cherthu subtitle string undakkan.
  String _formatExpiredSubtitle(Map<dynamic, dynamic> m, int daysOverdue) {
    final prefix = _planAndPtPrefix(m);
    final status =
        daysOverdue == 1 ? 'Expired 1 Day Ago' : 'Expired $daysOverdue Days Ago';
    return '$prefix • $status';
  }

  // Revenue monthly map lookup key undakkan (e.g., '2026-12').
  String _monthKey(int year, int month) => '$year-$month';

  // Month index-il ninnum short label undakkan (e.g., 'Dec 26').
  String _formatMonthLabel(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final shortYear = (date.year % 100).toString().padLeft(2, '0');
    return '${months[date.month - 1]} $shortYear';
  }

  // Member-inte perinte aadyathe 2 aksharangal eduthu initials undakkan (e.g., 'Rohan Nair' -> 'RN').
  String _buildInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  // Kazhinja masavum ee masavum thammilulla revenue difference percentage-il calculate cheyyan.
  String _comparisonText(double current, double previous) {
    if (previous <= 0 && current <= 0) return '0% vs last mo';
    if (previous <= 0) return '+100% vs last mo';
    final diff = ((current - previous) / previous) * 100;
    final sign = diff >= 0 ? '+' : '';
    return '$sign${diff.toStringAsFixed(1)}% vs last mo';
  }

  // Top search icon click cheyyumpol search box open/close cheyyan.
  void toggleSearch() {
    isSearchOpen.value = !isSearchOpen.value;
    if (!isSearchOpen.value) searchController.clear();
  }

  // Settings screen-ilekk pokan.
  void openSettings(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.settings);

  // Add Member screen-ilekk pokan.
  void openAddMember(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.addMember);

  // Pending Dues screen-ilekk pokan.
  void openPendingDues(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.pendingDues);

  // 12-Month Revenue History screen-ilekk pokan.
  void openRevenueHistory(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.revenue);

  // Expiring Soon screen-ilekk pokan.
  void openExpiringSoon(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.expiringSoon);

  // Removed Members / Re-Admission screen-ilekk pokan.
  void openRemovedMembers(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.removedMembers);

  // Full Members List screen-ilekk pokan.
  void openMembersList(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.membersList);

  // Daily Attendance screen-ilekk pokan.
  void openAttendance(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.attendance);

  // Trainers List screen-ilekk pokan.
  void openTrainersList(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.trainersList);

  // Fee Renewal screen-ilekk pokan (optional memberId pass cheyyam).
  void openFeeRenewal(BuildContext context, [String? memberId]) =>
      Navigator.pushNamed(context, AppRoutes.feeRenewal, arguments: memberId);

  // Member Detail profile screen-ilekk pokan.
  void openMemberDetail(BuildContext context, String memberId) =>
      Navigator.pushNamed(context, AppRoutes.memberDetail, arguments: memberId);

  // Screen close aakumpol controllers dispose cheythu memory leak ozhivakkan.
  void dispose() {
    searchController.dispose();
    isSearchOpen.dispose();
  }
}
