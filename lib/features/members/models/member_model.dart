import 'package:ironpulse/core/constants/app_enums.dart';

class MemberModel {
  final String id;
  final String name;
  final String phone;
  final String? photoPath;
  final double weight;
  final double height;
  final BloodGroup? bloodGroup;
  final String? allergies;
  final String? injuryHistory;
  final FitnessGoal? fitnessGoal;
  final int planMonths;
  final String planName;
  final double totalFee;
  final double amountPaid;
  final double balanceDue;
  final PaymentMode? paymentMode;
  final DateTime joinDate;
  final DateTime expiryDate;
  final bool isPersonalTraining;
  final String? assignedTrainer;
  final String status;

  const MemberModel({
    required this.id,
    required this.name,
    required this.phone,
    this.photoPath,
    this.weight = 0,
    this.height = 0,
    this.bloodGroup,
    this.allergies,
    this.injuryHistory,
    this.fitnessGoal,
    required this.planMonths,
    required this.planName,
    required this.totalFee,
    required this.amountPaid,
    required this.balanceDue,
    this.paymentMode,
    required this.joinDate,
    required this.expiryDate,
    this.isPersonalTraining = false,
    this.assignedTrainer,
    this.status = 'Active',
  });

  // MemberModel-ne Hive box-il save cheyyanulla Map aakki maattan.
  Map<String, dynamic> toMap() {
    final double monthlyFee = planMonths > 0 ? totalFee / planMonths : totalFee;
    final String planType = planMonths == 1 ? 'Monthly' : '$planMonths Months';

    return {
      'id': id,
      'name': name,
      'phone': phone,
      'photoPath': photoPath,
      'weight': weight,
      'height': height,
      'bloodGroup': bloodGroup?.label,
      'allergies': allergies,
      'injuryHistory': injuryHistory,
      'fitnessGoal': fitnessGoal?.label,
      'planMonths': planMonths,
      'planName': planName,
      'planType': planType,
      'totalFee': totalFee,
      'monthlyFee': monthlyFee,
      'amountPaid': amountPaid,
      'balanceDue': balanceDue,
      'paymentMode': paymentMode?.label,
      'joinDate': joinDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'nextDueDate': expiryDate.toIso8601String(),
      'isPersonalTraining': isPersonalTraining,
      'hasPersonalTrainer': isPersonalTraining,
      'assignedTrainer': assignedTrainer,
      'status': status,
    };
  }

  // Hive box-il ninnum kittunna Map-ne thirichu MemberModel aakkan.
  factory MemberModel.fromMap(Map<dynamic, dynamic> map) {
    return MemberModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      photoPath: map['photoPath'] as String?,
      weight: (map['weight'] as num?)?.toDouble() ?? 0,
      height: (map['height'] as num?)?.toDouble() ?? 0,
      bloodGroup: BloodGroup.fromString(map['bloodGroup']?.toString()),
      allergies: map['allergies'] as String?,
      injuryHistory: map['injuryHistory'] as String?,
      fitnessGoal: FitnessGoal.fromString(map['fitnessGoal']?.toString()),
      planMonths: (map['planMonths'] as num?)?.toInt() ?? 1,
      planName: (map['planName'] ?? '').toString(),
      totalFee: (map['totalFee'] as num?)?.toDouble() ?? 0,
      amountPaid: (map['amountPaid'] as num?)?.toDouble() ?? 0,
      balanceDue: (map['balanceDue'] as num?)?.toDouble() ?? 0,
      paymentMode: PaymentMode.fromString(map['paymentMode']?.toString()),
      joinDate:
          DateTime.tryParse(map['joinDate']?.toString() ?? '') ??
          DateTime.now(),
      expiryDate:
          DateTime.tryParse(
            (map['expiryDate'] ?? map['nextDueDate'])?.toString() ?? '',
          ) ??
          DateTime.now(),
      isPersonalTraining: map['isPersonalTraining'] == true,
      assignedTrainer: map['assignedTrainer'] as String?,
      status: (map['status'] ?? 'Active').toString(),
    );
  }
}
