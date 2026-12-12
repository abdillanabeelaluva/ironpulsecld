enum BloodGroup {
  aPositive('A+'),
  bPositive('B+'),
  oPositive('O+'),
  abPositive('AB+'),
  aNegative('A-'),
  bNegative('B-'),
  oNegative('O-'),
  abNegative('AB-');

  // UI-yil kaanikkanum Hive-il save cheyyanum ulla text (e.g., 'A+').
  final String label;

  const BloodGroup(this.label);

  // Hive database-il ninnum varunna String-ne thirichu BloodGroup enum aakkan.
  static BloodGroup? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    for (final group in BloodGroup.values) {
      if (group.label == value || group.name == value) {
        return group;
      }
    }
    return null;
  }
}

enum FitnessGoal {
  fatLoss('Fat Loss'),
  muscleBuilding('Muscle Building'),
  generalFitness('General Fitness');

  // UI-yil kaanikkanum Hive-il save cheyyanum ulla fitness goal label.
  final String label;

  const FitnessGoal(this.label);

  // String value-ne thirichu FitnessGoal enum aakkan.
  static FitnessGoal? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    for (final goal in FitnessGoal.values) {
      if (goal.label == value || goal.name == value) {
        return goal;
      }
    }
    return null;
  }
}

enum PaymentMode {
  upi('UPI / GPay'),
  cash('Cash');

  // UI-yil kaanikkanum Hive-il save cheyyanum ulla payment mode label.
  final String label;

  const PaymentMode(this.label);

  // String value-ne thirichu PaymentMode enum aakkan.
  static PaymentMode? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    for (final mode in PaymentMode.values) {
      if (mode.label == value || mode.name == value) {
        return mode;
      }
    }
    return null;
  }
}
