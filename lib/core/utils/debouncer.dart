import 'dart:async';

class Debouncer {
  Debouncer({this.duration = const Duration(milliseconds: 300)});

  final Duration duration;
  Timer? _timer;

  void call(void Function() action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

class Throttler {
  Throttler({this.duration = const Duration(milliseconds: 500)});

  final Duration duration;
  DateTime? _lastCall;
  Timer? _trailing;

  void call(void Function() action) {
    final now = DateTime.now();
    if (_lastCall == null || now.difference(_lastCall!) >= duration) {
      _lastCall = now;
      action();
    } else {
      _trailing?.cancel();
      _trailing = Timer(
        duration - now.difference(_lastCall!),
        () {
          _lastCall = DateTime.now();
          action();
        },
      );
    }
  }

  void dispose() {
    _trailing?.cancel();
    _trailing = null;
  }
}

