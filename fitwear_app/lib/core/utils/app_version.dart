/// Compares dotted version strings ("1.2.10" > "1.2.9"). Non-numeric parts and
/// build suffixes ("1.2.0+5", "1.2.0-dev") are ignored.
int compareVersions(String a, String b) {
  List<int> parse(String value) =>
      value.split(RegExp('[+-]')).first.split('.').map((part) => int.tryParse(part) ?? 0).toList();

  final left = parse(a);
  final right = parse(b);
  final length = left.length > right.length ? left.length : right.length;
  for (var i = 0; i < length; i++) {
    final l = i < left.length ? left[i] : 0;
    final r = i < right.length ? right[i] : 0;
    if (l != r) return l.compareTo(r);
  }
  return 0;
}
