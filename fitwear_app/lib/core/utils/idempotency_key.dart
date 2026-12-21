import 'dart:math';

/// A random 128-bit key (hex) for the Idempotency-Key header: retries and
/// double taps of the same action reuse it, so the server creates one record.
String newIdempotencyKey() {
  final random = Random.secure();
  return List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}
