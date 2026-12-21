/// Turns what people type into E.164 (+201001234567). Egyptian local numbers
/// ("01001234567", "1001234567") get +20; anything starting with + or 00 is
/// treated as international. Returns null when it can't be a valid number.
String? normalizePhone(String input, {String defaultCountryCode = '20'}) {
  var digits = input.replaceAll(RegExp(r'[\s\-().]'), '');
  digits = _toAsciiDigits(digits);

  if (digits.startsWith('00')) digits = '+${digits.substring(2)}';
  if (!digits.startsWith('+')) {
    if (defaultCountryCode == '20') {
      if (RegExp(r'^01[0125]\d{8}$').hasMatch(digits)) {
        digits = '+20${digits.substring(1)}';
      } else if (RegExp(r'^1[0125]\d{8}$').hasMatch(digits)) {
        digits = '+20$digits';
      } else {
        return null;
      }
    } else {
      digits = '+$defaultCountryCode${digits.replaceFirst(RegExp('^0'), '')}';
    }
  }

  return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(digits) ? digits : null;
}

/// "+201001234567" -> "+20 100 123 4567" for display; other numbers unchanged.
String formatPhoneForDisplay(String e164) {
  final match = RegExp(r'^\+20(\d{3})(\d{3})(\d{4})$').firstMatch(e164);
  if (match == null) return e164;
  return '+20 ${match[1]} ${match[2]} ${match[3]}';
}

/// Arabic-Indic and Persian digits typed on Arabic keyboards become 0-9.
String _toAsciiDigits(String value) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    final a = arabic.indexOf(char);
    final p = persian.indexOf(char);
    buffer.write(a >= 0 ? '$a' : (p >= 0 ? '$p' : char));
  }
  return buffer.toString();
}
