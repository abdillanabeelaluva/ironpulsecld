import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ironpulse/core/constants/app_enums.dart';
import 'package:ironpulse/core/database/hive_service.dart';
import 'package:ironpulse/features/members/models/member_model.dart';

class MemberController extends ChangeNotifier {
  // Input Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController allergiesController = TextEditingController();
  final TextEditingController injuryController = TextEditingController();
  final TextEditingController amountPaidController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  // Form States (Default null & 0)
  String? photoPath;
  BloodGroup? selectedBloodGroup;
  FitnessGoal? selectedFitnessGoal;
  PaymentMode? selectedPaymentMode;
  int? selectedPlanMonths;
  bool isPersonalTraining = false;
  String? selectedTrainer;
  bool isSaving = false;

  final List<int> availablePlanMonths = const [1, 3, 6, 12];

  // Settings-ile defaultMonthlyRate vechu plan options list undakkan.
  List<String> get planOptions {
    final monthlyRate = HiveService.defaultMonthlyRate;
    if (monthlyRate <= 0) return const [];
    return availablePlanMonths.map((months) {
      final fee = monthlyRate * months;
      final label = months == 1 ? '1 Month' : '$months Months';
      return '$label Standard — ${_formatCurrency(fee)}';
    }).toList();
  }

  // Select cheytha plan months-nu matching aaya dropdown label edukkan.
  String? get selectedPlanLabel {
    if (selectedPlanMonths == null) return null;
    final fee = HiveService.defaultMonthlyRate * selectedPlanMonths!;
    final label =
        selectedPlanMonths == 1 ? '1 Month' : '$selectedPlanMonths Months';
    return '$label Standard — ${_formatCurrency(fee)}';
  }

  // Hive trainersBox-il ninnum active trainers list edukkan.
  List<String> get trainerOptions {
    final trainers = <String>[];
    for (final raw in HiveService.trainersBox.values) {
      if (raw is Map && (raw['status'] ?? 'Active') == 'Active') {
        final name = (raw['name'] ?? '').toString().trim();
        if (name.isNotEmpty) {
          trainers.add(name);
        }
      }
    }
    return trainers;
  }

  // Select cheytha plan months anusarichu total fee calculate cheyyan.
  double get totalPlanFee {
    if (selectedPlanMonths == null) return 0;
    return HiveService.defaultMonthlyRate * selectedPlanMonths!;
  }

  // Amount paid text field-il ninnum double value edukkan.
  double get amountPaid =>
      double.tryParse(amountPaidController.text.trim()) ?? 0;

  // Total fee-il ninnum paid amount kurachu balance due calculate cheyyan.
  double get balanceDue {
    final due = totalPlanFee - amountPaid;
    return due > 0 ? due : 0;
  }

  // Select cheytha plan months vechu expiry date calculate cheyyan.
  DateTime? get calculatedExpiryDate {
    if (selectedPlanMonths == null) return null;
    return _addMonths(DateTime.now(), selectedPlanMonths!);
  }

  // Plan fee section title label build cheyyan.
  String get planFeeLabel => selectedPlanMonths == null
      ? 'Total Plan Fee'
      : 'Total Plan Fee · ${selectedPlanMonths == 1 ? '1 Month' : '$selectedPlanMonths Months'}';

  // Total plan fee formatted currency text aayi edukkan.
  String get totalPlanFeeText => _formatCurrency(totalPlanFee);

  // Plan validity + expiry date text build cheyyan.
  String? get validityText {
    final expiry = calculatedExpiryDate;
    if (expiry == null || selectedPlanMonths == null) return null;
    final duration =
        selectedPlanMonths == 1 ? '1 Month' : '$selectedPlanMonths Months';
    return '$duration Validity · Expires ${_formatDate(expiry)}';
  }

  // Balance due formatted currency text aayi edukkan.
  String get balanceDueText => _formatCurrency(balanceDue);

  // Total fee vs amount paid breakdown text build cheyyan.
  String get paymentBreakdownText =>
      '${_formatCurrency(totalPlanFee)} - ${_formatCurrency(amountPaid)} paid';

  // Profile photo path set cheythu UI update cheyyan.
  void setPhotoPath(String? path) {
    photoPath = path;
    notifyListeners();
  }

  // Camera-il ninnum optional member photo capture cheyyan.
  Future<void> pickPhotoFromCamera() => _pickPhoto(ImageSource.camera);

  // Gallery-il ninnum optional member photo choose cheyyan.
  Future<void> pickPhotoFromGallery() => _pickPhoto(ImageSource.gallery);

  // Select cheytha member photo remove cheyyan.
  void clearPhoto() => setPhotoPath(null);

  // ImagePicker vazhi optional photo eduthu path save cheyyan (illengilum form submit aakum).
  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );
      if (file != null) {
        setPhotoPath(file.path);
      }
    } catch (_) {
      // Photo optional aayath kond error vannalum form submit cheyyunnath block aavilla.
    }
  }

  // Blood group chip select/unselect cheyyan.
  void selectBloodGroup(String label) {
    final parsed = BloodGroup.fromString(label);
    selectedBloodGroup = selectedBloodGroup == parsed ? null : parsed;
    notifyListeners();
  }

  // Fitness goal chip select/unselect cheyyan.
  void selectFitnessGoal(String label) {
    final parsed = FitnessGoal.fromString(label);
    selectedFitnessGoal = selectedFitnessGoal == parsed ? null : parsed;
    notifyListeners();
  }

  // Dropdown-il select cheytha label-il ninnum plan months kandupidikkan.
  void selectPlanByLabel(String? label) {
    if (label == null) {
      selectedPlanMonths = null;
    } else {
      final index = planOptions.indexOf(label);
      selectedPlanMonths = index != -1 ? availablePlanMonths[index] : null;
    }
    notifyListeners();
  }

  // UPI / Cash payment mode select cheyyan.
  void selectPaymentMode(String label) {
    selectedPaymentMode = PaymentMode.fromString(label);
    notifyListeners();
  }

  // Amount paid maattumpol balance due UI refresh cheyyan.
  void onAmountPaidChanged(String _) {
    notifyListeners();
  }

  // Personal Training / Normal training type toggle cheyyan.
  void setTrainingType(bool isPt) {
    isPersonalTraining = isPt;
    if (!isPt) {
      selectedTrainer = null;
    }
    notifyListeners();
  }

  // Assigned trainer select cheyyan.
  void selectTrainer(String? trainer) {
    selectedTrainer = trainer;
    notifyListeners();
  }

  // Puthiya member-ne validate cheythu Hive membersBox & paymentsBox-il save cheyyan.
  Future<String?> addMember() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty) return 'Please enter member name';
    if (phone.isEmpty) return 'Please enter phone number';
    if (selectedPlanMonths == null) return 'Please select a membership plan';
    if (selectedPaymentMode == null) return 'Please select a payment mode';
    if (amountPaid > totalPlanFee) {
      return 'Amount paid cannot exceed total plan fee';
    }

    isSaving = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final memberId = 'MEM_${now.millisecondsSinceEpoch}';
      final expiry = _addMonths(now, selectedPlanMonths!);

      final member = MemberModel(
        id: memberId,
        name: name,
        phone: phone,
        photoPath: photoPath,
        weight: double.tryParse(weightController.text.trim()) ?? 0,
        height: double.tryParse(heightController.text.trim()) ?? 0,
        bloodGroup: selectedBloodGroup,
        allergies: allergiesController.text.trim().isEmpty
            ? null
            : allergiesController.text.trim(),
        injuryHistory: injuryController.text.trim().isEmpty
            ? null
            : injuryController.text.trim(),
        fitnessGoal: selectedFitnessGoal,
        planMonths: selectedPlanMonths!,
        planName: selectedPlanLabel ?? '',
        totalFee: totalPlanFee,
        amountPaid: amountPaid,
        balanceDue: balanceDue,
        paymentMode: selectedPaymentMode,
        joinDate: now,
        expiryDate: expiry,
        isPersonalTraining: isPersonalTraining,
        assignedTrainer: isPersonalTraining ? selectedTrainer : null,
        status: 'Active',
      );

      // Member data membersBox-il save cheyyunnu.
      await HiveService.membersBox.put(member.id, member.toMap());

      // Fee payment nadannittundel paymentsBox-ilum save cheyyunnu.
      if (amountPaid > 0) {
        final paymentId = 'PAY_${now.millisecondsSinceEpoch}';
        await HiveService.paymentsBox.put(paymentId, {
          'id': paymentId,
          'memberId': member.id,
          'memberName': member.name,
          'amount': amountPaid,
          'paymentMode': selectedPaymentMode!.label,
          'planMonths': selectedPlanMonths,
          'date': now.toIso8601String(),
          'type': 'New Admission',
        });
      }

      return null;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  // Date-ilekk exact months kootti valid day return cheyyan.
  DateTime _addMonths(DateTime date, int months) {
    final totalMonths = date.month + months;
    final year = date.year + (totalMonths - 1) ~/ 12;
    final month = ((totalMonths - 1) % 12) + 1;
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    final day = date.day > lastDayOfMonth ? lastDayOfMonth : date.day;
    return DateTime(year, month, day);
  }

  // Rupee amount clean string aayi format cheyyan.
  String _formatCurrency(double amount) {
    if (amount == amount.roundToDouble()) {
      return '₹${amount.toInt()}';
    }
    return '₹${amount.toStringAsFixed(2)}';
  }

  // Date DD MMM YYYY format-il string aakkan.
  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${months[date.month - 1]} ${date.year}';
  }

  // Controller close aakumpol ella TextEditingControllers-um dispose cheyyan.
  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    weightController.dispose();
    heightController.dispose();
    allergiesController.dispose();
    injuryController.dispose();
    amountPaidController.dispose();
    super.dispose();
  }
}
