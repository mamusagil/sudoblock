import 'package:flutter/material.dart';

const List<Color> blockColors = [
  Color(0xFF6E82F0),
  Color(0xFFEF6C6C),
  Color(0xFF4FBF8B),
  Color(0xFFF2B84B),
  Color(0xFFA06CE8),
  Color(0xFF4FB3D9),
];

/// Paints one glossy rounded block filling [rect].
void paintBlock(Canvas canvas, Rect rect, Color color) {
  final rrect = RRect.fromRectAndRadius(
    rect.deflate(1.5),
    Radius.circular(rect.width * 0.18),
  );
  canvas.drawRRect(rrect, Paint()..color = color);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(
        rrect.left + rect.width * 0.1,
        rrect.top + rect.width * 0.08,
        rrect.width * 0.8,
        rrect.height * 0.28,
      ),
      Radius.circular(rect.width * 0.12),
    ),
    Paint()..color = Colors.white.withValues(alpha: 0.22),
  );
}
