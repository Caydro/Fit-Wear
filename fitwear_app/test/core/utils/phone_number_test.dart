import 'package:fit_wear/core/utils/phone_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Egyptian local numbers get +20', () {
    expect(normalizePhone('01001234567'), '+201001234567');
    expect(normalizePhone('010 0123 4567'), '+201001234567');
    expect(normalizePhone('1121234567'), '+201121234567');
  });

  test('Arabic-Indic digits are accepted', () {
    expect(normalizePhone('٠١٠٠١٢٣٤٥٦٧'), '+201001234567');
  });

  test('international formats pass through', () {
    expect(normalizePhone('+966501234567'), '+966501234567');
    expect(normalizePhone('00966501234567'), '+966501234567');
  });

  test('invalid input returns null', () {
    expect(normalizePhone('0100'), isNull);
    expect(normalizePhone('01301234567'), isNull); // 013 is not a mobile prefix
    expect(normalizePhone('hello'), isNull);
  });

  test('display format groups Egyptian numbers', () {
    expect(formatPhoneForDisplay('+201001234567'), '+20 100 123 4567');
    expect(formatPhoneForDisplay('+966501234567'), '+966501234567');
  });
}
