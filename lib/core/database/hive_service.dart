import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  HiveService._();

  static const String settingsBoxName = 'settings_box';
  static const String membersBoxName = 'members_box';
  static const String paymentsBoxName = 'payments_box';
  static const String trainersBoxName = 'trainers_box';
  static const String attendanceBoxName = 'attendance_box';
  static const String expensesBoxName = 'expenses_box';

  // Hive database initialize cheythu ella boxes um orumich open cheyyan.
  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<dynamic>(settingsBoxName),
      Hive.openBox<dynamic>(membersBoxName),
      Hive.openBox<dynamic>(paymentsBoxName),
      Hive.openBox<dynamic>(trainersBoxName),
      Hive.openBox<dynamic>(attendanceBoxName),
      Hive.openBox<dynamic>(expensesBoxName),
    ]);
  }

  // Settings data store/read cheyyanulla Hive box edukkan.
  static Box<dynamic> get settingsBox => Hive.box<dynamic>(settingsBoxName);
  // Members details store/read cheyyanulla Hive box edukkan.
  static Box<dynamic> get membersBox => Hive.box<dynamic>(membersBoxName);
  // Fee payments data store/read cheyyanulla Hive box edukkan.
  static Box<dynamic> get paymentsBox => Hive.box<dynamic>(paymentsBoxName);
  // Trainers details store/read cheyyanulla Hive box edukkan.
  static Box<dynamic> get trainersBox => Hive.box<dynamic>(trainersBoxName);
  // Daily attendance records store/read cheyyanulla Hive box edukkan.
  static Box<dynamic> get attendanceBox => Hive.box<dynamic>(attendanceBoxName);
  // Gym expenses data store/read cheyyanulla Hive box edukkan.
  static Box<dynamic> get expensesBox => Hive.box<dynamic>(expensesBoxName);

  // Onboarding screens user kandu kazhinjo enn check cheyyan ('is_onboarding_done').
  static bool get isOnboardingDone =>
      settingsBox.get('is_onboarding_done', defaultValue: false) == true;

  // Onboarding complete status Hive settingsBox-il save cheyyan.
  static Future<void> setOnboardingDone(bool value) async =>
      await settingsBox.put('is_onboarding_done', value);

  // Gym owner setup complete aayo enn check cheyyan ('is_registered' value edukkan).
  static bool get isRegistered =>
      settingsBox.get('is_registered', defaultValue: false) == true;

  // App lock enable cheythittundo enn check cheyyan (default true, user disable cheyyathidatholam).
  static bool get isLockEnabled =>
      settingsBox.get('is_lock_enabled', defaultValue: true) == true;

  // App lock on/off status Hive settingsBox-il save cheyyan.
  static Future<void> setLockEnabled(bool value) async =>
      await settingsBox.put('is_lock_enabled', value);

  // Save cheytha gym name edukkan (illel default 'IRON PULSE GYM' tharum).
  static String get gymName {
    final value = settingsBox.get('gym_name', defaultValue: 'IRON PULSE GYM');
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    return 'IRON PULSE GYM';
  }

  // Save cheytha owner name edukkan (illel default 'Owner' tharum).
  static String get ownerName {
    final value = settingsBox.get('owner_name', defaultValue: 'Owner');
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    return 'Owner';
  }

  // Default monthly gym fee rate Hive-il ninnu edukkan.
  static double get defaultMonthlyRate =>
      (settingsBox.get('default_monthly_rate', defaultValue: 1000.0) as num)
          .toDouble();

  // 3-month non-payment re-admission rule on aano enn ariyan.
  static bool get reAdmissionRule =>
      settingsBox.get('re_admission_rule', defaultValue: true) == true;

  // Gym setup details ellam save cheythu 'is_registered' & 'is_onboarding_done' true aakki vekkan.
  static Future<void> saveGymSetup({
    required String gymName,
    String? ownerName,
    required double monthlyRate,
    bool? reAdmissionRule,
    required bool isLockEnabled,
  }) async {
    await settingsBox.putAll({
      'gym_name': gymName,
      if (ownerName != null && ownerName.trim().isNotEmpty)
        'owner_name': ownerName.trim(),
      'default_monthly_rate': monthlyRate,
      're_admission_rule': reAdmissionRule ?? HiveService.reAdmissionRule,
      'is_lock_enabled': isLockEnabled,
      'is_onboarding_done': true,
      'is_registered': true,
    });
  }
}
