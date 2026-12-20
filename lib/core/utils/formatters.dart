import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Currency (Indian Rupee) and Date formatting utilities.
class AppFormatters {
  AppFormatters._();

  static const String defaultCurrencyCode = 'INR';
  static const String defaultCurrencySymbol = '₹';

  /// Formats a raw numeric string using Indian numbering system commas
  /// (e.g. `2000` -> `2,000`, `20000` -> `20,000`, `100000` -> `1,00,000`).
  static String formatIndianNumberString(String raw) {
    final cleaned = raw.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return '';

    final parts = cleaned.split('.');
    var intPart = parts[0];
    final hasDot = parts.length > 1;
    final decPart = hasDot ? parts[1] : '';

    if (intPart.isEmpty && hasDot) {
      intPart = '0';
    }

    if (intPart.length <= 3) {
      return hasDot ? '$intPart.$decPart' : intPart;
    }

    final lastThree = intPart.substring(intPart.length - 3);
    final remaining = intPart.substring(0, intPart.length - 3);
    final buf = StringBuffer();
    for (var i = 0; i < remaining.length; i++) {
      final posFromRight = remaining.length - i;
      buf.write(remaining[i]);
      if (posFromRight > 1 && posFromRight.isOdd) {
        buf.write(',');
      }
    }
    final formattedInt = '${buf.toString()},$lastThree';
    return hasDot ? '$formattedInt.$decPart' : formattedInt;
  }

  static String formatCurrency(
    Decimal amount, {
    String currencyCode = 'INR',
    bool showSign = false,
  }) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: defaultCurrencySymbol,
      decimalDigits: 2,
    );
    final formatted = formatter.format(amount.abs().toDouble());
    if (amount < Decimal.zero) {
      return '-$formatted';
    }
    if (showSign && amount > Decimal.zero) {
      return '+$formatted';
    }
    return formatted;
  }

  static String formatCompactCurrency(
    Decimal amount, {
    String currencyCode = 'INR',
  }) {
    final formatter = NumberFormat.compactCurrency(
      locale: 'en_IN',
      symbol: defaultCurrencySymbol,
      decimalDigits: 1,
    );
    return formatter.format(amount.toDouble());
  }

  static String formatDate(
    DateTime date, {
    String pattern = 'dd/MM/yyyy',
  }) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatRelativeDue(DateTime? dueDate, {DateTime? now}) {
    if (dueDate == null) return 'No due date';
    final today = now ?? DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final startOfDue = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final diff = startOfDue.difference(startOfToday).inDays;

    if (diff < 0) {
      final overdueDays = diff.abs();
      return overdueDays == 1 ? '1 day overdue' : '$overdueDays days overdue';
    } else if (diff == 0) {
      return 'Due today';
    } else if (diff == 1) {
      return 'Due tomorrow';
    } else if (diff <= 7) {
      return 'Due in $diff days';
    } else {
      return 'Due ${DateFormat('MMM dd, yyyy').format(dueDate)}';
    }
  }
}

/// Formats numeric text fields live with Indian Rupee comma grouping
/// (`2,000`, `20,000`, `1,00,000.50`) while preserving cursor position.
class IndianCurrencyInputFormatter extends TextInputFormatter {
  const IndianCurrencyInputFormatter({this.maxDecimalDigits = 2});

  final int maxDecimalDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawText = newValue.text;
    if (rawText.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // Count significant (non-comma) characters before the cursor.
    final rawCursor = newValue.selection.extentOffset.clamp(0, rawText.length);
    var significantBeforeCursor = 0;
    final sanitized = StringBuffer();
    var hasDot = false;
    var decimalsSeen = 0;

    for (var i = 0; i < rawText.length; i++) {
      final ch = rawText[i];
      final code = ch.codeUnitAt(0);
      final isDigit = code >= 48 && code <= 57;
      if (isDigit) {
        if (hasDot) {
          if (decimalsSeen >= maxDecimalDigits) continue;
          decimalsSeen++;
        }
        sanitized.write(ch);
        if (i < rawCursor) significantBeforeCursor++;
      } else if (ch == '.' && !hasDot) {
        hasDot = true;
        sanitized.write(ch);
        if (i < rawCursor) significantBeforeCursor++;
      }
    }

    final formatted = AppFormatters.formatIndianNumberString(
      sanitized.toString(),
    );

    // Map significantBeforeCursor back to an offset in formatted text.
    var newCursor = 0;
    var seen = 0;
    while (newCursor < formatted.length && seen < significantBeforeCursor) {
      if (formatted[newCursor] != ',') {
        seen++;
      }
      newCursor++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }
}
