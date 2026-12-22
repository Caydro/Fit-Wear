import 'package:intl/intl.dart';

/// Formats minor units (piastres) for display in the app language, e.g.
/// 45000 EGP -> "E£450" in English, "450 ج.م." in Arabic. Display only:
/// the app never calculates money.
String formatMoney(int amountMinor, String currency, String languageCode, {int minorUnit = 2}) {
  final amount = amountMinor / _pow10(minorUnit);
  final hasFraction = amountMinor % _pow10(minorUnit) != 0;
  final format =
      (languageCode == 'ar' && currency == 'EGP'
            // The locale data has only "E£", which turns around in right-to-left text.
            ? NumberFormat.currency(locale: languageCode, symbol: 'ج.م.')
            : NumberFormat.simpleCurrency(locale: languageCode, name: currency))
        ..minimumFractionDigits = hasFraction ? minorUnit : 0
        ..maximumFractionDigits = hasFraction ? minorUnit : 0;
  return format.format(amount);
}

/// Minor units as an editable number ("450" or "450.50"), the inverse of [parseMoneyInput].
String formatMoneyInput(int amountMinor, {int minorUnit = 2}) {
  final unit = _pow10(minorUnit);
  final whole = amountMinor ~/ unit;
  final fraction = amountMinor % unit;
  return fraction == 0 ? '$whole' : '$whole.${'$fraction'.padLeft(minorUnit, '0')}';
}

/// What the member typed ("450", "450.5", "٤٥٠") as minor units, or null.
int? parseMoneyInput(String input, {int minorUnit = 2}) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final normalized = input.trim().split('').map((c) {
    final index = arabic.indexOf(c);
    if (index >= 0) return '$index';
    return c == '٫' || c == ',' ? '.' : c;
  }).join();
  if (!RegExp(r'^\d{1,7}(\.\d{1,2})?$').hasMatch(normalized)) return null;
  final parts = normalized.split('.');
  final whole = int.parse(parts.first);
  final fraction = parts.length > 1 ? int.parse(parts[1].padRight(minorUnit, '0')) : 0;
  return whole * _pow10(minorUnit) + fraction;
}

int _pow10(int exponent) {
  var value = 1;
  for (var i = 0; i < exponent; i++) {
    value *= 10;
  }
  return value;
}
