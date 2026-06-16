import 'dart:async';
import 'package:flutter/foundation.dart';

enum MascotState { idle, celebrate, sleep, pomodoro }

class MascotProvider extends ChangeNotifier {
  MascotState _state = MascotState.idle;
  Timer? _returnTimer;
  Timer? _sleepTimer;

  MascotState get state => _state;

  static const _celebrateDuration = Duration(milliseconds: 1800);
  static const _pomodoroReactDuration = Duration(milliseconds: 2400);
  static const _inactivityDuration = Duration(seconds: 30);

  MascotProvider() {
    _resetSleepTimer();
  }

  void trigger(MascotState newState) {
    if (newState == _state && newState != MascotState.idle) return;

    _returnTimer?.cancel();
    _sleepTimer?.cancel();
    _state = newState;
    notifyListeners();

    if (newState == MascotState.celebrate) {
      _returnTimer = Timer(_celebrateDuration, _returnToIdle);
    } else if (newState == MascotState.pomodoro) {
      _returnTimer = Timer(_pomodoroReactDuration, _returnToIdle);
    } else if (newState == MascotState.idle) {
      _resetSleepTimer();
    }
  }

  void onUserInteraction() {
    _resetSleepTimer();
    if (_state == MascotState.sleep) {
      trigger(MascotState.idle);
    }
  }

  void _returnToIdle() {
    _state = MascotState.idle;
    notifyListeners();
    _resetSleepTimer();
  }

  void _resetSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = Timer(_inactivityDuration, () {
      if (_state == MascotState.idle) {
        _state = MascotState.sleep;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _returnTimer?.cancel();
    _sleepTimer?.cancel();
    super.dispose();
  }
}
