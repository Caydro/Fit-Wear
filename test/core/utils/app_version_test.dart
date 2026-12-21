import 'package:fit_wear/core/utils/app_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compares versions numerically, ignoring build suffixes', () {
    expect(compareVersions('1.2.10', '1.2.9'), greaterThan(0));
    expect(compareVersions('1.0.0', '1.0.0+7'), 0);
    expect(compareVersions('1.0', '1.0.1'), lessThan(0));
    expect(compareVersions('2.0.0-dev', '1.9.9'), greaterThan(0));
  });
}
