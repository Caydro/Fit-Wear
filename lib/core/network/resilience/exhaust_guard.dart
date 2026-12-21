/// Drops new calls while one is still running (submit, pay, like buttons).
class ExhaustGuard {
  bool _busy = false;

  bool get isBusy => _busy;

  /// Returns false when the call was dropped.
  Future<bool> run(Future<void> Function() task) async {
    if (_busy) return false;
    _busy = true;
    try {
      await task();
      return true;
    } finally {
      _busy = false;
    }
  }
}
