import 'dart:async';
import 'dart:math';

import 'package:fit_wear/core/network/resilience/circuit_breaker.dart';
import 'package:fit_wear/core/network/resilience/concurrency_limiter.dart';
import 'package:fit_wear/core/network/resilience/debouncer.dart';
import 'package:fit_wear/core/network/resilience/exhaust_guard.dart';
import 'package:fit_wear/core/network/resilience/retry_policy.dart';
import 'package:fit_wear/core/network/resilience/single_flight.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SingleFlight', () {
    test('identical concurrent calls share one execution', () async {
      final flight = SingleFlight();
      var executions = 0;
      final gate = Completer<int>();
      Future<int> task() {
        executions++;
        return gate.future;
      }

      final a = flight.run('k', task);
      final b = flight.run('k', task);
      gate.complete(42);

      expect(await Future.wait([a, b]), [42, 42]);
      expect(executions, 1);
    });

    test('a new call after completion runs again', () async {
      final flight = SingleFlight();
      var executions = 0;
      await flight.run('k', () async => ++executions);
      await flight.run('k', () async => ++executions);
      expect(executions, 2);
    });

    test('errors reach every waiter and clear the key', () async {
      final flight = SingleFlight();
      final gate = Completer<int>();
      final a = flight.run('k', () => gate.future);
      final b = flight.run('k', () => gate.future);
      gate.completeError(StateError('boom'));

      await Future.wait([expectLater(a, throwsStateError), expectLater(b, throwsStateError)]);
      await Future<void>.delayed(Duration.zero);
      expect(flight.isRunning('k'), isFalse);
    });

    test('a synchronous throw does not leave a stuck entry', () async {
      final flight = SingleFlight();
      await expectLater(flight.run<int>('k', () => throw StateError('sync')), throwsStateError);
      await Future<void>.delayed(Duration.zero);
      expect(flight.isRunning('k'), isFalse);
    });
  });

  group('ConcurrencyLimiter', () {
    test('never runs more than the limit at once and keeps FIFO order', () async {
      final limiter = ConcurrencyLimiter(2);
      var active = 0;
      var peak = 0;
      final order = <int>[];

      Future<void> job(int id) => limiter.run(() async {
        active++;
        peak = max(peak, active);
        order.add(id);
        await Future<void>.delayed(const Duration(milliseconds: 5));
        active--;
      });

      await Future.wait([for (var i = 0; i < 6; i++) job(i)]);
      expect(peak, 2);
      expect(order, [0, 1, 2, 3, 4, 5]);
      expect(limiter.running, 0);
      expect(limiter.waiting, 0);
    });

    test('a failing task frees its slot', () async {
      final limiter = ConcurrencyLimiter(1);
      await expectLater(limiter.run<void>(() async => throw StateError('x')), throwsStateError);
      expect(await limiter.run(() async => 'next'), 'next');
    });
  });

  group('CircuitBreaker', () {
    late DateTime now;
    late CircuitBreaker breaker;

    setUp(() {
      now = DateTime(2026);
      breaker = CircuitBreaker(
        failureThreshold: 3,
        cooldown: const Duration(seconds: 30),
        clock: () => now,
      );
    });

    Future<void> fail() async {
      await expectLater(breaker(() async => throw StateError('5xx')), throwsStateError);
    }

    test('opens after the threshold and then fails fast', () async {
      await fail();
      await fail();
      expect(breaker.state, CircuitState.closed);
      await fail();
      expect(breaker.state, CircuitState.open);

      var called = false;
      await expectLater(breaker(() async => called = true), throwsA(isA<CircuitOpenException>()));
      expect(called, isFalse);
    });

    test('lets one trial through after the cooldown and closes on success', () async {
      for (var i = 0; i < 3; i++) {
        await fail();
      }
      now = now.add(const Duration(seconds: 31));

      expect(await breaker(() async => 'ok'), 'ok');
      expect(breaker.state, CircuitState.closed);
    });

    test('a failed trial re-opens the circuit', () async {
      for (var i = 0; i < 3; i++) {
        await fail();
      }
      now = now.add(const Duration(seconds: 31));
      await fail();
      expect(breaker.state, CircuitState.open);
    });

    test('errors that are not server failures do not count', () async {
      for (var i = 0; i < 5; i++) {
        await expectLater(
          breaker(() async => throw ArgumentError('422'), isFailure: (_) => false),
          throwsArgumentError,
        );
      }
      expect(breaker.state, CircuitState.closed);
    });

    test('a success resets the failure count', () async {
      await fail();
      await fail();
      await breaker(() async => 'ok');
      await fail();
      await fail();
      expect(breaker.state, CircuitState.closed);
    });
  });

  group('RetryPolicy', () {
    test('backs off exponentially with bounded jitter and a cap', () {
      final policy = RetryPolicy(
        maxAttempts: 3,
        baseDelay: const Duration(milliseconds: 300),
        maxDelay: const Duration(seconds: 5),
        random: Random(1),
      );
      final first = policy.delayFor(1).inMilliseconds;
      final second = policy.delayFor(2).inMilliseconds;
      final third = policy.delayFor(3).inMilliseconds;

      expect(first, inInclusiveRange(300, 360));
      expect(second, inInclusiveRange(600, 720));
      expect(third, inInclusiveRange(1200, 1440));
      expect(policy.delayFor(10), const Duration(seconds: 5));
      expect(policy.canRetry(2), isTrue);
      expect(policy.canRetry(3), isFalse);
    });
  });

  group('ExhaustGuard', () {
    test('drops calls while one is running', () async {
      final guard = ExhaustGuard();
      final gate = Completer<void>();
      var runs = 0;

      final first = guard.run(() {
        runs++;
        return gate.future;
      });
      final second = await guard.run(() async => runs++);
      gate.complete();

      expect(await first, isTrue);
      expect(second, isFalse);
      expect(runs, 1);
    });
  });

  group('Debouncer', () {
    test('runs only the last action of a burst', () async {
      final debouncer = Debouncer(const Duration(milliseconds: 20));
      final calls = <int>[];
      debouncer(() => calls.add(1));
      debouncer(() => calls.add(2));
      debouncer(() => calls.add(3));

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(calls, [3]);
      debouncer.dispose();
    });
  });
}
