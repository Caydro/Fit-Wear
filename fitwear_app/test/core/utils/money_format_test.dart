import 'package:fit_wear/core/utils/money_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses typed prices into minor units', () {
    expect(parseMoneyInput('450'), 45000);
    expect(parseMoneyInput('450.5'), 45050);
    expect(parseMoneyInput('٤٥٠'), 45000);
    expect(parseMoneyInput('450,25'), 45025);
    expect(parseMoneyInput('abc'), isNull);
    expect(parseMoneyInput('1.234'), isNull);
  });

  test('formats whole amounts without decimals and keeps piastres when present', () {
    expect(formatMoney(45000, 'EGP', 'en'), contains('450'));
    expect(formatMoney(45000, 'EGP', 'en'), isNot(contains('.00')));
    expect(formatMoney(45050, 'EGP', 'en'), contains('450.50'));
  });

  test('Arabic prices use the Arabic pound sign', () {
    final text = formatMoney(45000, 'EGP', 'ar');
    expect(text, contains('ج.م.'));
    expect(text, isNot(contains('£')));
  });
}
