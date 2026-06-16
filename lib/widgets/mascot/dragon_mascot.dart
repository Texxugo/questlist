import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mascot_provider.dart';
import 'dragon_frames.dart';
import 'dragon_painter.dart';

class DragonMascot extends StatefulWidget {
  const DragonMascot({super.key});

  @override
  State<DragonMascot> createState() => _DragonMascotState();
}

class _DragonMascotState extends State<DragonMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnim;

  Timer? _frameTimer;
  int _frameIndex = 0;
  MascotState _lastState = MascotState.idle;

  static const _frameMs = {
    MascotState.idle: 400,
    MascotState.celebrate: 150,
    MascotState.sleep: 800,
    MascotState.pomodoro: 120,
  };

  static List<List<List<int>>> _frames(MascotState state) => switch (state) {
        MascotState.idle => idleFrames,
        MascotState.celebrate => celebrateFrames,
        MascotState.sleep => sleepFrames,
        MascotState.pomodoro => pomodoroFrames,
      };

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -3, end: 3).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _startFrameTimer(MascotState.idle);
  }

  void _startFrameTimer(MascotState state) {
    _frameTimer?.cancel();
    _frameIndex = 0;
    final ms = _frameMs[state] ?? 400;
    _frameTimer = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (!mounted) return;
      setState(() {
        _frameIndex = (_frameIndex + 1) % _frames(state).length;
      });
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _frameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascot = context.watch<MascotProvider>();
    final state = mascot.state;

    if (state != _lastState) {
      _lastState = state;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startFrameTimer(state);
      });
    }

    final frameList = _frames(state);
    final safeIndex = _frameIndex.clamp(0, frameList.length - 1);
    final currentFrame = frameList[safeIndex];

    return GestureDetector(
      onTap: () {
        mascot.onUserInteraction();
        mascot.trigger(MascotState.celebrate);
      },
      child: AnimatedBuilder(
        animation: _floatAnim,
        builder: (context, child) {
          final shouldFloat =
              state == MascotState.idle || state == MascotState.sleep;
          return Transform.translate(
            offset: Offset(0, shouldFloat ? _floatAnim.value : 0),
            child: child,
          );
        },
        child: CustomPaint(
          size: const Size(64, 64),
          painter: DragonPainter(frame: currentFrame),
        ),
      ),
    );
  }
}
