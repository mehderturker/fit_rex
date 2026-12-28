import 'package:flutter/services.dart';

class LeadingZeroStripFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.length > 1 && text.startsWith('0')) {
      final second = text[1];
      if (second != '.' && second != ',') {
        final stripped = text.replaceFirst(RegExp(r'^0+(?=\d)'), '');
        return TextEditingValue(
          text: stripped,
          selection: TextSelection.collapsed(offset: stripped.length),
        );
      }
    }
    return newValue;
  }
}

enum WeightCheckStatus { ok, softWarn, extremeWarn, hardBlock }

class WeightCheckResult {
  final WeightCheckStatus status;
  final double thresholdTriggered;
  final double nextThreshold;
  final String? message;

  const WeightCheckResult.ok()
      : status = WeightCheckStatus.ok,
        thresholdTriggered = 0,
        nextThreshold = 0,
        message = null;

  const WeightCheckResult.warn({
    required this.thresholdTriggered,
    required this.nextThreshold,
    required this.message,
  }) : status = WeightCheckStatus.softWarn;

  const WeightCheckResult.extreme({
    required this.thresholdTriggered,
    required this.nextThreshold,
    required this.message,
  }) : status = WeightCheckStatus.extremeWarn;
}

class ValidationResult {
  final bool isValid;
  final String? message;

  const ValidationResult.ok()
      : isValid = true,
        message = null;

  const ValidationResult.error(this.message) : isValid = false;
}

class WorkoutValidator {
  static const int maxSets = 15;

  /// Based on Strength Level "Advanced" (3-7+ yrs natural, 75-90 kg avg)
  /// Returns (tier1SoftWarnKg, tier2SoftWarnKg, tier3ExtremeRedWarnKg)
  static (double, double, double) limitsFor(String exerciseName, String region) {
    final n = exerciseName.toLowerCase();
    final r = region.toLowerCase();

    if (n.contains('leg press') || n.contains('hack squat')) {
      return (315, 400, 500);
    }
    if (n.contains('deadlift') && !n.contains('romanian')) {
      return (205, 250, 310);
    }
    if (n.contains('hip thrust')) {
      return (210, 260, 320);
    }
    if (n.contains('squat') || n.contains('romanian')) {
      return (175, 220, 280);
    }
    if (n.contains('bench press')) {
      return (125, 160, 210);
    }
    if (n.contains('row') || n.contains('pulldown')) {
      return (110, 145, 190);
    }
    if (n.contains('shoulder press') || n.contains('overhead') || n.contains('arnold')) {
      return (85, 115, 150);
    }
    if (n.contains('lateral raise') ||
        n.contains('front raise') ||
        n.contains('kickback') ||
        n.contains('concentration') ||
        n.contains('fly')) {
      return (25, 35, 55);
    }
    if (r.contains('ön kol') ||
        r.contains('arka kol') ||
        r.contains('biceps') ||
        r.contains('triceps')) {
      return (60, 85, 115);
    }
    if (r.contains('omuz') || r.contains('karın') || r.contains('core')) {
      return (85, 115, 150);
    }
    if (r.contains('bacak') || r.contains('leg')) {
      return (175, 220, 280);
    }
    return (125, 160, 210);
  }

  static WeightCheckResult checkKg(
    String exerciseName,
    String region,
    double kg, {
    double acknowledgedThreshold = 0,
  }) {
    if (kg < 0) {
      return const WeightCheckResult.extreme(
        thresholdTriggered: 0,
        nextThreshold: 0,
        message: 'Ağırlık 0\'dan küçük olamaz.',
      );
    }

    final (t1, t2, hardMax) = limitsFor(exerciseName, region);
    if (kg > hardMax && acknowledgedThreshold < hardMax) {
      return WeightCheckResult.extreme(
        thresholdTriggered: hardMax,
        nextThreshold: hardMax * 2,
        message: '$exerciseName için ${_fmt(kg)} kg imkansız görünüyor. Doğru mu?',
      );
    }

    if (kg > t2 && acknowledgedThreshold < t2) {
      return WeightCheckResult.warn(
        thresholdTriggered: t2,
        nextThreshold: hardMax,
        message: '$exerciseName için ${_fmt(kg)} kg oldukça yüksek. Doğru mu?',
      );
    }

    if (kg > t1 && acknowledgedThreshold < t1) {
      return WeightCheckResult.warn(
        thresholdTriggered: t1,
        nextThreshold: t2,
        message:
            '$exerciseName için ${_fmt(kg)} kg oldukça yüksek. Doğru mu?',
      );
    }

    return const WeightCheckResult.ok();
  }

  static ValidationResult validateKg(
    String exerciseName,
    String region,
    double kg, {
    double acknowledgedThreshold = 0,
  }) {
    final res = checkKg(
      exerciseName,
      region,
      kg,
      acknowledgedThreshold: acknowledgedThreshold,
    );
    if (res.status == WeightCheckStatus.ok) return const ValidationResult.ok();
    return ValidationResult.error(res.message);
  }

  static ValidationResult validateReps(int reps, {bool isTimeBased = false}) {
    if (reps < 1) {
      return ValidationResult.error(
          isTimeBased ? 'Süre en az 1 sn olmalı.' : 'Tekrar en az 1 olmalı.');
    }
    return const ValidationResult.ok();
  }

  static ValidationResult validateSets(int sets) {
    if (sets < 1 || sets > maxSets) {
      return const ValidationResult.error(
          'Set sayısı 1 ile $maxSets arasında olmalıdır.');
    }
    return const ValidationResult.ok();
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? '${v.toInt()}' : '$v';
}
