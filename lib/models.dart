// lib/models.dart
import 'dart:math';

class Cell {
  final int? colorId;
  final bool isPoint;
  Cell({this.colorId, this.isPoint = false});
  factory Cell.empty() => Cell();
  factory Cell.point(int colorId) => Cell(colorId: colorId, isPoint: true);
  Cell copyWith({int? colorId, bool? isPoint}) => Cell(colorId: colorId ?? this.colorId, isPoint: isPoint ?? this.isPoint);
  Map<String, dynamic> toJson() => {'colorId': colorId, 'isPoint': isPoint};
  static Cell fromJson(Map m) => Cell(colorId: m['colorId'], isPoint: m['isPoint']);
}

class PathData {
  final int colorId;
  final List<Point<int>> cells;
  PathData(this.colorId, this.cells);
  Map<String, dynamic> toJson() => {
    'colorId': colorId,
    'cells': cells.map((p) => {'x': p.x, 'y': p.y}).toList(),
  };
  static PathData fromJson(Map m) => PathData(m['colorId'], (m['cells'] as List).map((e) => Point<int>(e['x'] as int, e['y'] as int)).toList());
}

class Level {
  final int size;
  final List<List<Cell>> cells;
  final Map<int, List<Point<int>>> endpoints; // colorId -> [start,end]
  final List<PathData> paths;

  Level({required this.size, required this.cells, required this.endpoints, this.paths = const []});

  Level copy() {
    final newCells = List.generate(size, (r) => List.generate(size, (c) => cells[r][c].copyWith()));
    final Map<int, List<Point<int>>> newEndpoints = endpoints.map((k, v) => MapEntry(k, List.from(v)));
    final newPaths = paths.map((p) => PathData(p.colorId, List.from(p.cells))).toList();
    return Level(size: size, cells: newCells, endpoints: newEndpoints, paths: newPaths);
  }

  Map<String, dynamic> toJson() => {
    'size': size,
    'cells': cells.map((row) => row.map((c) => c.toJson()).toList()).toList(),
    'endpoints': endpoints.map((k, v) => MapEntry(k.toString(), v.map((p) => {'x': p.x, 'y': p.y}).toList())),
    'paths': paths.map((p) => p.toJson()).toList(),
  };

  static Level fromJson(Map m) {
    final size = m['size'] as int;
    final cells = (m['cells'] as List).map((row) => (row as List).map((c) => Cell.fromJson(c as Map)).toList()).toList();
    final endpoints = <int, List<Point<int>>>{};
    (m['endpoints'] as Map).forEach((k, v) {
      endpoints[int.parse(k)] = (v as List).map((e) => Point<int>(e['x'] as int, e['y'] as int)).toList();
    });
    final paths = (m['paths'] as List).map((p) => PathData.fromJson(p as Map)).toList();
    return Level(size: size, cells: cells, endpoints: endpoints, paths: paths);
  }

  bool isSolved() {
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final pos = Point<int>(c, r);
        final isEP = endpoints.values.any((list) => list.any((e) => e == pos));
        final inPath = paths.any((p) => p.cells.any((cell) => cell == pos));
        if (!isEP && !inPath) return false;
      }
    }
    for (var eid in endpoints.keys) {
      final e = endpoints[eid]!;
      final p = paths.firstWhere((pp) => pp.colorId == eid, orElse: () => PathData(eid, []));
      if (p.cells.isEmpty) return false;
      if (!(p.cells.first == e[0] || p.cells.first == e[1])) return false;
      if (!(p.cells.last == e[0] || p.cells.last == e[1])) return false;
    }
    return true;
  }
}
