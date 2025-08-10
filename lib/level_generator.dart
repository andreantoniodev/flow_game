// lib/level_generator.dart
import 'dart:math';
import 'models.dart';

class LevelGenerator {
  // tenta construir Hamiltonian path (visit all cells) e dividir em segments
  static Level generateFullCover(int size, int pairs, {int timeoutMs = 1200}) {
    final rng = Random();
    final deadline = DateTime.now().add(Duration(milliseconds: timeoutMs));
    List<Point<int>>? ham;

    // tenta algumas vezes
    for (int i = 0; i < 6; i++) {
      ham = _hamiltonianPath(size, rng, deadline);
      if (ham != null && ham.length == size * size) break;
    }

    if (ham == null || ham.length != size * size) {
      return _fallback(size, pairs, rng);
    }

    // dividir ham em 'pairs' segmentos
    pairs = pairs.clamp(1, (size * size) ~/ 2);
    final segSizes = List<int>.filled(pairs, 1);
    int remaining = size * size - pairs;
    while (remaining > 0) {
      segSizes[rng.nextInt(pairs)]++;
      remaining--;
    }

    final endpoints = <int, List<Point<int>>>{};
    int idx = 0;
    int colorId = 1;
    for (final seg in segSizes) {
      final segPts = ham.sublist(idx, idx + seg);
      idx += seg;
      endpoints[colorId] = [segPts.first, segPts.last];
      colorId++;
    }

    final cells = List.generate(size, (_) => List.generate(size, (_) => Cell.empty()));
    endpoints.forEach((k, v) {
      cells[v[0].y][v[0].x] = Cell.point(k);
      cells[v[1].y][v[1].x] = Cell.point(k);
    });

    return Level(size: size, cells: cells, endpoints: endpoints);
  }

  static List<Point<int>>? _hamiltonianPath(int n, Random rng, DateTime deadline) {
    final visited = List.generate(n, (_) => List.filled(n, false));
    final path = <Point<int>>[];

    bool dfs(Point<int> cur) {
      if (DateTime.now().isAfter(deadline)) return false;
      path.add(cur);
      visited[cur.y][cur.x] = true;
      if (path.length == n * n) return true;

      final neighbors = <Point<int>>[Point(cur.x + 1, cur.y), Point(cur.x - 1, cur.y), Point(cur.x, cur.y + 1), Point(cur.x, cur.y - 1)]
        ..shuffle(rng);

      for (var nb in neighbors) {
        if (nb.x >= 0 && nb.x < n && nb.y >= 0 && nb.y < n && !visited[nb.y][nb.x]) {
          if (dfs(nb)) return true;
        }
      }

      visited[cur.y][cur.x] = false;
      path.removeLast();
      return false;
    }

    final starts = List.generate(n * n, (i) => Point(i % n, i ~/ n))..shuffle(rng);
    for (var s in starts) {
      path.clear();
      for (int r = 0; r < n; r++) for (int c = 0; c < n; c++) visited[r][c] = false;
      if (dfs(s)) return List.from(path);
      if (DateTime.now().isAfter(deadline)) break;
    }
    return null;
  }

  static Level _fallback(int size, int pairs, Random rng) {
    final occupied = List.generate(size, (_) => List.filled(size, false));
    final endpoints = <int, List<Point<int>>>{};
    int cid = 1;
    int attempts = 0;
    while (cid <= pairs && attempts < pairs * 200) {
      attempts++;
      final free = <Point<int>>[];
      for (int r = 0; r < size; r++) for (int c = 0; c < size; c++) if (!occupied[r][c]) free.add(Point(c, r));
      if (free.isEmpty) break;
      final start = free[rng.nextInt(free.length)];
      final path = _randomWalk(start, size, occupied, rng);
      if (path.length < 2) continue;
      for (var p in path) occupied[p.y][p.x] = true;
      endpoints[cid] = [path.first, path.last];
      cid++;
    }
    final cells = List.generate(size, (_) => List.generate(size, (_) => Cell.empty()));
    endpoints.forEach((k, v) {
      cells[v[0].y][v[0].x] = Cell.point(k);
      cells[v[1].y][v[1].x] = Cell.point(k);
    });
    return Level(size: size, cells: cells, endpoints: endpoints);
  }

  static List<Point<int>> _randomWalk(Point<int> start, int size, List<List<bool>> occupied, Random rng) {
    final path = <Point<int>>[start];
    final desired = 3 + rng.nextInt(max(1, size));
    int steps = 0;
    while (path.length < desired && steps < size * size * 2) {
      steps++;
      final cur = path.last;
      final cand = [Point(cur.x + 1, cur.y), Point(cur.x - 1, cur.y), Point(cur.x, cur.y + 1), Point(cur.x, cur.y - 1)];
      final neighbors = <Point<int>>[];
      for (var nb in cand) {
        if (nb.x >= 0 && nb.x < size && nb.y >= 0 && nb.y < size) {
          if (!occupied[nb.y][nb.x] && !path.contains(nb)) neighbors.add(nb);
        }
      }
      if (neighbors.isEmpty) break;
      path.add(neighbors[rng.nextInt(neighbors.length)]);
    }
    return path;
  }
}
