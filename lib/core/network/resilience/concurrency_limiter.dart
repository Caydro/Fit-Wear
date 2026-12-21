import 'dart:async';
import 'dart:collection';

/// Runs at most [maxConcurrent] tasks at once; the rest wait in FIFO order.
class ConcurrencyLimiter {
  ConcurrencyLimiter(this.maxConcurrent)
    : assert(maxConcurrent > 0, 'maxConcurrent must be positive');

  final int maxConcurrent;
  int _running = 0;
  final Queue<Completer<void>> _waiting = Queue();

  int get running => _running;
  int get waiting => _waiting.length;

  Future<T> run<T>(Future<T> Function() task) async {
    if (_running >= maxConcurrent) {
      final slot = Completer<void>();
      _waiting.add(slot);
      // The finishing task hands its slot over, so _running is not changed here.
      await slot.future;
    } else {
      _running++;
    }
    try {
      return await task();
    } finally {
      if (_waiting.isNotEmpty) {
        _waiting.removeFirst().complete();
      } else {
        _running--;
      }
    }
  }
}
