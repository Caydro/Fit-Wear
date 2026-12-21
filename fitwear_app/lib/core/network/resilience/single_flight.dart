import 'dart:async';

/// Request deduplication: while a task with the same key is running, every
/// caller receives the same Future instead of starting a second task.
///
/// Also used as the token-refresh lock (key `auth.refresh`): when many requests
/// get a 401 together, only one refresh runs.
class SingleFlight {
  final Map<String, Future<Object?>> _inFlight = {};

  bool isRunning(String key) => _inFlight.containsKey(key);

  Future<T> run<T>(String key, Future<T> Function() task) {
    final existing = _inFlight[key];
    if (existing != null) return existing.then((value) => value as T);

    final completer = Completer<T>();
    _inFlight[key] = completer.future;
    unawaited(
      Future<T>.sync(task).then(completer.complete, onError: completer.completeError)
      // Block body on purpose: returning the removed Future would make
      // whenComplete wait on it and re-raise its error.
      .whenComplete(() {
        unawaited(_inFlight.remove(key));
      }),
    );
    return completer.future;
  }
}
