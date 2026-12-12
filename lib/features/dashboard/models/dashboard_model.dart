// Dashboard screen-il kaanikkanulla ella counts, amounts, lists enniva orotta packet aayi vekkunnna model.
class DashboardModel {
  // Settings-il save cheytha gym name (set cheythittillel null aayirikkum).
  final String? gymName;

  // Hive members_box-il store cheytha motham members-inte ennam (active + removed).
  final int totalMembersCount;

  // Removed allatha total active members-inte ennam.
  final int activeMembersCount;

  // Trainers box-il ninnu edutha active trainers-inte ennam.
  final int activeTrainersCount;

  // Active members-il ninnu kittanulla total unpaid / remaining balance due thuka.
  final double pendingDuesAmount;

  // Ee masam ithuvare collect cheytha total revenue.
  final double thisMonthRevenue;

  // Kazhinja masam collect cheytha total revenue.
  final double lastMonthRevenue;

  // Kazhinja 12 masathil collect cheytha motham revenue thuka.
  final double twelveMonthRevenueTotal;

  // Kazhinja 12 masathe oro masavum ulla revenue breakdown list.
  final List<MonthlyRevenueItem> monthlyRevenue;

  // Kazhinja masathekkal ethra % kooduthalo kuravo aanenn kaanikkunna text (e.g., '+12.5% vs last mo').
  final String revenueComparisonText;

  // Adutha 3 divasathinullil fee expire aakunna members-inte ennam.
  final int expiringIn3DaysCount;

  // Plan ithuvare expire aay kazhinja active members-inte ennam.
  final int expiredMembersCount;

  // 90 divasathil kooduthal fee mudangi re-admission vendi varunnavarude ennam.
  final int reAdmissionCount;

  // Unpaid / balance due ulla total members-inte ennam.
  final int pendingCount;

  // Thazhe 'Fees Expiring in 3 Days' list-il kaanikkanulla members list.
  final List<ExpiringMemberItem> expiringMembers;

  // Already expired aaya members-inte list.
  final List<ExpiringMemberItem> expiredMembers;

  // Ella values-inum default aayi 0-um empty list-um kodukkunna constructor.
  const DashboardModel({
    this.gymName,
    this.totalMembersCount = 0,
    this.activeMembersCount = 0,
    this.activeTrainersCount = 0,
    this.pendingDuesAmount = 0.0,
    this.thisMonthRevenue = 0.0,
    this.lastMonthRevenue = 0.0,
    this.twelveMonthRevenueTotal = 0.0,
    this.monthlyRevenue = const [],
    this.revenueComparisonText = '0% vs last mo',
    this.expiringIn3DaysCount = 0,
    this.expiredMembersCount = 0,
    this.reAdmissionCount = 0,
    this.pendingCount = 0,
    this.expiringMembers = const [],
    this.expiredMembers = const [],
  });

  // Database empty aayirikkumpol ella values-um 0 / null aayi thudanganulla factory.
  factory DashboardModel.empty() => const DashboardModel();
}

// Expiring allengil expired list-ile oro member card-ilum kaanikkanulla cheriya model.
class ExpiringMemberItem {
  // Member-inte unique ID (detail screen, renewal screen ennivayilekk pass cheyyan).
  final String id;

  // Member-inte full name.
  final String name;

  // Member-inte phone number.
  final String phone;

  // Plan type + PT + expiry/overdue status chertha text (e.g., 'Monthly • PT • Expires Tomorrow').
  final String subtitle;

  // CircleAvatar-il kaanikkanulla perinte aadyathe 2 aksharangal (e.g., 'RK').
  final String initials;

  // Plan already expired aano enn UI color differentiate cheyyan.
  final bool isExpired;

  // Expiry date-um today-um thammilulla days difference (negative aanel expired).
  final int daysDifference;

  const ExpiringMemberItem({
    required this.id,
    required this.name,
    required this.phone,
    required this.subtitle,
    required this.initials,
    this.isExpired = false,
    this.daysDifference = 0,
  });
}

// Kazhinja 12 masathile oro masathinteyum revenue total hold cheyyunna model.
class MonthlyRevenueItem {
  // Calendar year (e.g., 2026).
  final int year;

  // Calendar month number 1..12.
  final int month;

  // Short month label (e.g., 'Dec 26').
  final String label;

  // Aa masam collect cheytha total payment thuka.
  final double amount;

  const MonthlyRevenueItem({
    required this.year,
    required this.month,
    required this.label,
    required this.amount,
  });
}
