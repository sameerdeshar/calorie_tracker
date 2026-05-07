class UnitConverter {
  static double kgToLbs(double kg) => kg * 2.20462;
  static double lbsToKg(double lbs) => lbs / 2.20462;
  static double cmToInches(double cm) => cm / 2.54;
  static double inchesToCm(double inches) => inches * 2.54;

  static double feetInchesToCm(int feet, double inches) =>
      (feet * 12 + inches) * 2.54;

  static ({int feet, double inches}) cmToFeetInches(double cm) {
    final totalInches = cm / 2.54;
    final feet = (totalInches / 12).floor();
    final inches = totalInches - (feet * 12);
    return (feet: feet, inches: inches);
  }

  static String formatHeight(double cm, bool isMetric) {
    if (isMetric) return '${cm.toStringAsFixed(0)} cm';
    final fi = cmToFeetInches(cm);
    return '${fi.feet}\' ${fi.inches.toStringAsFixed(0)}"';
  }

  static String formatWeight(double kg, bool isMetric) {
    if (isMetric) return '${kg.toStringAsFixed(1)} kg';
    return '${kgToLbs(kg).toStringAsFixed(1)} lbs';
  }

  static double displayWeight(double kg, bool isMetric) =>
      isMetric ? kg : kgToLbs(kg);

  static double toKg(double value, bool isMetric) =>
      isMetric ? value : lbsToKg(value);

  static double displayHeight(double cm, bool isMetric) =>
      isMetric ? cm : cmToInches(cm);

  static double toCm(double value, bool isMetric) =>
      isMetric ? value : inchesToCm(value);

  static double calculateBmi(double weightKg, double heightCm) {
    if (heightCm <= 0) return 0;
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  static String bmiCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal weight';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  static ({double min, double max}) healthyWeightRange(double heightCm) {
    final hM = heightCm / 100;
    return (min: 18.5 * hM * hM, max: 24.9 * hM * hM);
  }
}

