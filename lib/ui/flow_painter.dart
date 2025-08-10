// lib/ui/flow_painter.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../models.dart';

const palette = [
  Color(0xFFEF4444),
  Color(0xFF3B82F6),
  Color(0xFF10B981),
  Color(0xFFF97316),
  Color(0xFF8B5CF6),
  Color(0xFF06B6D4),
  Color(0xFFF59E0B),
  Color(0xFFEF6C8E),
];

Color _colorFor(int id) => palette[(id - 1) % palette.length];

class FlowPainter extends CustomPainter {
  final Level level;
  final Animation<double> anim;
  FlowPainter({required this.level, required this.anim}) : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    final n = level.size;
    final cell = size.width / n;

    // background
    final bg = Paint()..color = const Color(0xFF071018);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), bg);

    // subtle grid
    final g =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.03)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
    for (int i = 0; i <= n; i++) {
      final p = i * cell;
      canvas.drawLine(Offset(p, 0), Offset(p, size.height), g);
      canvas.drawLine(Offset(0, p), Offset(size.width, p), g);
    }

    // draw existing paths
    for (var pd in level.paths) {
      if (pd.cells.isEmpty) continue;
      _drawPath(canvas, pd.cells, cell, _colorFor(pd.colorId));
    }

    // draw endpoints
    for (var entry in level.endpoints.entries) {
      final id = entry.key;
      for (var pt in entry.value) {
        final center = Offset(pt.x * cell + cell / 2, pt.y * cell + cell / 2);
        final glow =
            Paint()
              ..color = _colorFor(id).withValues(alpha: 0.14 * (0.6 + anim.value * 0.4))
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
        canvas.drawCircle(center, cell * 0.42, glow);
        final fill = Paint()..color = _colorFor(id);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: cell * 0.62, height: cell * 0.62), Radius.circular(cell * 0.18)),
          fill,
        );
      }
    }
  }

  void _drawPath(Canvas canvas, List<Point<int>> pts, double cellSize, Color color) {
    if (pts.isEmpty) return;
    final paint =
        Paint()
          ..color = color.withValues(alpha: 0.95)
          ..strokeWidth = cellSize * 0.58
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final path = Path();
    for (int i = 0; i < pts.length; i++) {
      final p = pts[i];
      final center = Offset(p.x * cellSize + cellSize / 2, p.y * cellSize + cellSize / 2);
      if (i == 0) {
        path.moveTo(center.dx, center.dy);
      } else {
        path.lineTo(center.dx, center.dy);
      }
    }
    final shadow =
        Paint()
          ..color = Colors.black.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
          ..strokeWidth = cellSize * 0.58
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, shadow);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FlowPainter old) => old.level != level || old.anim != anim;
}
