import 'dart:math' as math;
import 'package:decimal/decimal.dart';

/// Interest calculation method.
enum InterestType { none, simple, compound }

/// Frequency basis for interest rate & compounding.
enum InterestFrequency { daily, monthly, yearly }

/// Precise financial arithmetic helpers using [Decimal] to avoid floating-point drift.
class DecimalUtils {
  DecimalUtils._();

  static final Decimal zero = Decimal.zero;
  static final Decimal hundred = Decimal.fromInt(100);

  /// Parses a string safely to [Decimal], returning [Decimal.zero] on failure.
  static Decimal parse(String input) {
    final cleaned = input.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return Decimal.zero;
    return Decimal.tryParse(cleaned) ?? Decimal.zero;
  }

  /// Converts a [double] to [Decimal] rounded to 2 decimal places.
  static Decimal fromDouble(double value) {
    return Decimal.parse(value.toStringAsFixed(2));
  }

  /// Rounds a [Decimal] to 2 decimal places (standard currency precision).
  static Decimal roundCurrency(Decimal value) {
    return value.round(scale: 2);
  }

  /// Calculates accrued interest between [startDate] and [asOfDate] (or [durationDays]).
  ///
  /// Keeps principal and interest strictly separate.
  /// [annualRatePercent] is expressed as percentage (e.g., 12.0 for 12%).
  static Decimal calculateInterest({
    required Decimal principal,
    required Decimal ratePercent,
    required InterestType type,
    required InterestFrequency frequency,
    required int durationDays,
  }) {
    if (type == InterestType.none ||
        principal <= Decimal.zero ||
        ratePercent <= Decimal.zero ||
        durationDays <= 0) {
      return Decimal.zero;
    }

    // Convert rate to annual equivalent or period-based factor
    final double p = principal.toDouble();
    final double r = ratePercent.toDouble() / 100.0;
    final double periods;

    switch (frequency) {
      case InterestFrequency.daily:
        periods = durationDays.toDouble();
        break;
      case InterestFrequency.monthly:
        periods = durationDays / 30.0;
        break;
      case InterestFrequency.yearly:
        periods = durationDays / 365.0;
        break;
    }

    double interest;
    if (type == InterestType.simple) {
      interest = p * r * periods;
    } else {
      // Compound interest: P * ((1 + r)^periods - 1)
      interest = p * (math.pow(1.0 + r, periods) - 1.0);
    }

    if (interest.isNaN || interest.isInfinite || interest < 0) {
      return Decimal.zero;
    }
    return Decimal.parse(interest.toStringAsFixed(2));
  }

  /// Splits [totalAmount] equally among [participantCount] (plus optional [retainedAmount]).
  /// Returns a list of [Decimal] shares whose sum equals `totalAmount - retainedAmount`
  /// exactly, assigning any 0.01 rounding remainder to the first participant.
  static List<Decimal> splitEqually({
    required Decimal totalAmount,
    required int participantCount,
    Decimal? retainedAmount,
  }) {
    if (participantCount <= 0) return [];
    final retained = retainedAmount ?? Decimal.zero;
    final distributable = totalAmount - retained;
    if (distributable <= Decimal.zero) {
      return List.filled(participantCount, Decimal.zero);
    }

    final totalCents = (distributable * hundred).toBigInt().toInt();
    final baseCents = totalCents ~/ participantCount;
    final remainderCents = totalCents % participantCount;

    return List.generate(participantCount, (index) {
      final cents = baseCents + (index < remainderCents ? 1 : 0);
      return cents <= 0
          ? Decimal.zero
          : Decimal.parse((cents / 100.0).toStringAsFixed(2));
    });
  }

  /// Splits [totalAmount] by [percentages] (summing to 100.0).
  /// Adjusts the last participant by any rounding cent so the sum matches exactly.
  static List<Decimal> splitByPercentages({
    required Decimal totalAmount,
    required List<Decimal> percentages,
    Decimal? retainedAmount,
  }) {
    if (percentages.isEmpty) return [];
    final retained = retainedAmount ?? Decimal.zero;
    final distributable = totalAmount - retained;
    if (distributable <= Decimal.zero) {
      return List.filled(percentages.length, Decimal.zero);
    }

    final results = <Decimal>[];
    var allocated = Decimal.zero;
    for (var i = 0; i < percentages.length; i++) {
      if (i == percentages.length - 1) {
        final remaining = roundCurrency(distributable - allocated);
        results.add(remaining < Decimal.zero ? Decimal.zero : remaining);
      } else {
        final raw = (distributable.toDouble() * percentages[i].toDouble()) / 100.0;
        final share = Decimal.parse(raw.toStringAsFixed(2));
        results.add(share);
        allocated += share;
      }
    }
    return results;
  }
}
