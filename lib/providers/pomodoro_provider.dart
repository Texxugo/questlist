import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/task.dart';
import 'mascot_provider.dart';
import 'task_provider.dart';
import 'user_provider.dart';

enum PomodoroPhase { focus, shortBreak, longBreak }

class PomodoroProvider extends ChangeNotifier {
  static const _focusSecs = 25 * 60;
  static const _shortBreakSecs = 5 * 60;
  static const _longBreakSecs = 15 * 60;

  PomodoroPhase phase = PomodoroPhase.focus;
  int secondsLeft = _focusSecs;
  bool isRunning = false;
  int cyclesCompleted = 0;
  Task? selectedTask;

  Timer? _timer;

  double get progress => secondsLeft / _phaseDuration;

  String get timeLabel {
    final m = secondsLeft ~/ 60;
    final s = secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get phaseName => switch (phase) {
        PomodoroPhase.focus => 'FOCO',
        PomodoroPhase.shortBreak => 'PAUSA CURTA',
        PomodoroPhase.longBreak => 'PAUSA LONGA',
      };

  int get _phaseDuration => switch (phase) {
        PomodoroPhase.focus => _focusSecs,
        PomodoroPhase.shortBreak => _shortBreakSecs,
        PomodoroPhase.longBreak => _longBreakSecs,
      };

  void selectTask(Task? task) {
    selectedTask = task;
    notifyListeners();
  }

  void start(UserProvider user, TaskProvider tasks, MascotProvider mascot) {
    if (isRunning) return;
    isRunning = true;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secondsLeft > 0) {
        secondsLeft--;
        notifyListeners();
      } else {
        _timer?.cancel();
        isRunning = false;
        if (phase == PomodoroPhase.focus) {
          _onFocusComplete(user, tasks, mascot);
        } else {
          _advanceToFocus();
        }
      }
    });
  }

  void pause() {
    _timer?.cancel();
    isRunning = false;
    notifyListeners();
  }

  void reset() {
    _timer?.cancel();
    isRunning = false;
    secondsLeft = _phaseDuration;
    notifyListeners();
  }

  void skipPhase(UserProvider user, TaskProvider tasks, MascotProvider mascot) {
    _timer?.cancel();
    isRunning = false;
    secondsLeft = 0;
    if (phase == PomodoroPhase.focus) {
      _onFocusComplete(user, tasks, mascot);
    } else {
      _advanceToFocus();
    }
  }

  Future<void> _onFocusComplete(
    UserProvider user,
    TaskProvider tasks,
    MascotProvider mascot,
  ) async {
    cyclesCompleted++;
    mascot.trigger(MascotState.pomodoro);

    await user.awardPomodoro();

    if (selectedTask != null) {
      final updated = selectedTask!.copyWith(
        pomodorosCompleted: selectedTask!.pomodorosCompleted + 1,
      );
      await tasks.updateTask(updated);
      selectedTask = updated;
    }

    phase = cyclesCompleted % 4 == 0
        ? PomodoroPhase.longBreak
        : PomodoroPhase.shortBreak;
    secondsLeft = _phaseDuration;
    notifyListeners();
  }

  void _advanceToFocus() {
    phase = PomodoroPhase.focus;
    secondsLeft = _focusSecs;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
