// lib/ui/board_widget.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../game_signal.dart';
import '../models.dart';
import 'flow_painter.dart';

class BoardWidget extends StatefulWidget {
  final GameSignal game;
  final Level level;
  const BoardWidget({required this.game, required this.level, super.key});

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget> with SingleTickerProviderStateMixin {
  int? activeColor;
  List<Point<int>> currentPath = [];
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 260))..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Offset? _localToCell(Offset local, double left, double top, double cellSize) {
    final dx = local.dx - left;
    final dy = local.dy - top;
    if (dx < 0 || dy < 0) return null;
    final c = (dx / cellSize).floor();
    final r = (dy / cellSize).floor();
    if (c < 0 || r < 0 || c >= widget.level.size || r >= widget.level.size) return null;
    return Offset(c.toDouble(), r.toDouble());
  }

  bool _isAdjacent(Point<int> a, Point<int> b) {
    final dx = (a.x - b.x).abs();
    final dy = (a.y - b.y).abs();
    return (dx + dy) == 1;
  }

  void _startDrag(Point<int> p) {
    final c = widget.level.cells[p.y][p.x];
    if (c.isPoint) {
      activeColor = c.colorId;
      // if path exists, start from prefix
      final existing = widget.level.paths.firstWhere((pp) => pp.colorId == activeColor, orElse: () => PathData(activeColor!, []));
      if (existing.cells.isNotEmpty && existing.cells.contains(p)) {
        final idx = existing.cells.indexOf(p);
        currentPath = existing.cells.sublist(0, idx + 1).toList();
      } else {
        currentPath = [p];
      }
      setState(() {});
    } else {
      // maybe start from existing path cell
      for (var pp in widget.level.paths) {
        if (pp.cells.contains(p)) {
          activeColor = pp.colorId;
          final idx = pp.cells.indexOf(p);
          currentPath = pp.cells.sublist(0, idx + 1).toList();
          setState(() {});
          break;
        }
      }
    }
  }

  void _extendDrag(Point<int> p) {
    if (activeColor == null) return;
    if (currentPath.isEmpty) return;
    final last = currentPath.last;
    if (!_isAdjacent(last, p)) return;
    final idx = currentPath.indexWhere((e) => e == p);
    if (idx != -1) {
      currentPath = currentPath.sublist(0, idx + 1);
    } else {
      // can't step into other color
      final cellColor = widget.level.cells[p.y][p.x].colorId;
      bool occupiedByOther = false;
      if (cellColor != null && cellColor != activeColor) occupiedByOther = true;
      for (var pp in widget.level.paths) {
        if (pp.colorId != activeColor && pp.cells.contains(p)) occupiedByOther = true;
      }
      if (occupiedByOther) return;
      currentPath.add(p);
    }
    setState(() {});
  }

  void _endDrag() {
    if (activeColor != null && currentPath.isNotEmpty) {
      widget.game.commitPath(activeColor!, currentPath);
    }
    activeColor = null;
    currentPath = [];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.level.size;
    final w = min(MediaQuery.of(context).size.width - 32, 560.0);
    final cellSize = w / size;
    final left = (MediaQuery.of(context).size.width - w) / 2;
    final top = 0.0;

    return GestureDetector(
      onPanStart: (e) {
        final local = (context.findRenderObject() as RenderBox).globalToLocal(e.globalPosition);
        final cellOffset = _localToCell(local, left, top, cellSize);
        if (cellOffset != null) _startDrag(Point(cellOffset.dx.toInt(), cellOffset.dy.toInt()));
      },
      onPanUpdate: (e) {
        final local = (context.findRenderObject() as RenderBox).globalToLocal(e.globalPosition);
        final cellOffset = _localToCell(local, left, top, cellSize);
        if (cellOffset != null) _extendDrag(Point(cellOffset.dx.toInt(), cellOffset.dy.toInt()));
      },
      onPanEnd: (_) => _endDrag(),
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) {
          // merge current dynamic path into a temporary Level copy for painter
          final temp = widget.level.copy();
          if (activeColor != null && currentPath.isNotEmpty) {
            // override temp paths for activeColor with currentPath for render-time
            final other = temp.paths.where((p) => p.colorId != activeColor).toList();
            other.add(PathData(activeColor!, currentPath));
            temp.paths.clear();
            temp.paths.addAll(other);
          }
          return SizedBox(width: w, height: w, child: CustomPaint(painter: FlowPainter(level: temp, anim: _anim)));
        },
      ),
    );
  }
}
