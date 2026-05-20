import 'dart:async';

/// Runs an async function on a periodic loop, similar to setInterval but
/// async-safe. Each iteration waits for the previous to complete before
/// scheduling the next.
class TaskLooper {
  final Future<void> Function() _fn;
  Timer? _timer;
  bool _running = false;

  TaskLooper(this._fn);

  /// Start the periodic loop.
  /// If [targetFixedPeriod] is true, the period is measured from start to start
  /// (like setInterval). Otherwise, it's measured from end to start (like
  /// setTimeout in a loop).
  void start(Duration period, {bool targetFixedPeriod = false}) {
    _running = true;
    if (targetFixedPeriod) {
      _runLoopFixed(period);
    } else {
      _runLoopGap(period);
    }
  }

  void stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  void _runLoopFixed(Duration period) {
    if (!_running) return;
    _fn().whenComplete(() {
      if (!_running) return;
      _timer = Timer(period, () => _runLoopFixed(period));
    });
  }

  void _runLoopGap(Duration period) {
    if (!_running) return;
    _timer = Timer(period, () {
      if (!_running) return;
      _fn().whenComplete(() => _runLoopGap(period));
    });
  }
}
