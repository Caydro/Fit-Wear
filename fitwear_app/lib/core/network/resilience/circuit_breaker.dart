import 'dart:developer' as developer;

/// Closed: requests pass. Open: they fail at once. Half open: one test request is let through.
enum CircuitState { closed, open, halfOpen }

/// Thrown instead of sending a request while the server is known to be down.
class CircuitOpenException implements Exception {
  const CircuitOpenException();

  @override
  String toString() => 'CircuitOpenException: service temporarily unavailable';
}

/// Stops calling a failing service for a cooldown, then lets one trial
/// request through.
///
/// CLOSED -> OPEN after [failureThreshold] consecutive server-side failures.
/// OPEN -> HALF_OPEN after [cooldown]. HALF_OPEN -> CLOSED on success, OPEN on
/// failure. Only errors for which `isFailure` returns true are counted
/// (timeouts, connection errors, 5xx); client errors such as 422 are not.
class CircuitBreaker {
  CircuitBreaker({
    required this.failureThreshold,
    required this.cooldown,
    DateTime Function()? clock,
    this.name = 'api',
  }) : _now = clock ?? DateTime.now;

  final int failureThreshold;
  final Duration cooldown;
  final String name;
  final DateTime Function() _now;

  CircuitState _state = CircuitState.closed;
  int _failures = 0;
  DateTime? _openedAt;
  bool _trialInFlight = false;

  CircuitState get state => _state;

  Future<T> call<T>(Future<T> Function() action, {bool Function(Object error)? isFailure}) async {
    if (_state == CircuitState.open) {
      if (_now().difference(_openedAt!) < cooldown) throw const CircuitOpenException();
      _transition(CircuitState.halfOpen);
    }
    final isTrial = _state == CircuitState.halfOpen;
    if (isTrial) {
      if (_trialInFlight) throw const CircuitOpenException();
      _trialInFlight = true;
    }
    try {
      final result = await action();
      _onSuccess();
      return result;
    } catch (error) {
      if (isFailure?.call(error) ?? true) {
        _onFailure();
      } else if (isTrial) {
        // A client error still proves the server answered.
        _onSuccess();
      }
      rethrow;
    } finally {
      if (isTrial) _trialInFlight = false;
    }
  }

  void _onSuccess() {
    _failures = 0;
    if (_state != CircuitState.closed) _transition(CircuitState.closed);
  }

  void _onFailure() {
    _failures++;
    if (_state == CircuitState.halfOpen || _failures >= failureThreshold) {
      _openedAt = _now();
      _transition(CircuitState.open);
    }
  }

  void _transition(CircuitState next) {
    developer.log('$_state -> $next', name: 'CircuitBreaker:$name');
    _state = next;
  }
}
