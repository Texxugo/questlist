import 'package:flutter/material.dart';

const _palette = <int, Color>{
  1: Color(0xFF4CAF50),
  2: Color(0xFF2E7D32),
  3: Color(0xFFFDD835),
  4: Color(0xFFFFFFFF),
  5: Color(0xFF1A1A1A),
  6: Color(0xFF26C6DA),
  7: Color(0xFFFF5722),
  8: Color(0xFF9E9E9E),
  9: Color(0xFF00838F),
};

class DragonPainter extends CustomPainter {
  final List<List<int>> frame;

  const DragonPainter({required this.frame});

  @override
  void paint(Canvas canvas, Size size) {
    final pixelW = size.width / 16;
    final pixelH = size.height / 16;
    final paint = Paint()..isAntiAlias = false;

    for (int row = 0; row < 16; row++) {
      for (int col = 0; col < 16; col++) {
        final colorId = frame[row][col];
        if (colorId == 0) continue;
        final color = _palette[colorId];
        if (color == null) continue;
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(col * pixelW, row * pixelH, pixelW, pixelH),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DragonPainter oldDelegate) => oldDelegate.frame != frame;
}
