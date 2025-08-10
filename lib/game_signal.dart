// lib/game_signal.dart
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:signals_flutter/signals_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'level_generator.dart';

class GameSignal {
  final level = signal<Level?>(null);
  final moves = signal<int>(0);
  final time = signal<int>(0);
  final paused = signal<bool>(true);
  final inMenu = signal<bool>(true);

  final List<Level> _history = [];
  Timer? _ticker;
  SharedPreferences? _prefs;
  VoidCallback? onWin;

  String get formatedTime => formatDuration(time.value);

  GameSignal() {
    init();
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _load();
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!paused.value && !inMenu.value && level.value != null) time.value = time.value + 1;
    });
  }

  void newGame({int size = 6, int pairs = 6}) {
    final lvl = LevelGenerator.generateFullCover(size, pairs);
    level.value = lvl;
    moves.value = 0;
    time.value = 0;
    paused.value = false;
    inMenu.value = false;
    _history.clear();
    _save();
  }

  void startFrom(Level lvl, {int movesMade = 0, int elapsed = 0, List<Level>? history}) {
    level.value = lvl.copy();
    moves.value = movesMade;
    time.value = elapsed;
    paused.value = false;
    inMenu.value = false;
    _history.clear();
    if (history != null) _history.addAll(history.map((e) => e.copy()));
    _save();
  }

  // drawing support: commit a path for a color
  void commitPath(int colorId, List<Point<int>> coords) {
    if (level.value == null) return;
    _history.add(level.value!.copy());
    // replace existing path with same color
    final newPaths = level.value!.paths.where((p) => p.colorId != colorId).toList();
    newPaths.add(PathData(colorId, coords));
    level.value = Level(size: level.value!.size, cells: level.value!.cells, endpoints: level.value!.endpoints, paths: newPaths);
    moves.value = moves.value + 1;
    if (level.value!.isSolved()) {
      paused.value = true;
      if (onWin != null) onWin!();
    }
    _save();
  }

  void undo() {
    if (_history.isEmpty) return;
    final prev = _history.removeLast();
    level.value = prev;
    moves.value = max(0, moves.value - 1);
    paused.value = false;
    _save();
  }

  void pause() {
    paused.value = true;
    _save();
  }

  void resume() {
    paused.value = false;
    _save();
  }

  Future<void> _save() async {
    final p = _prefs ?? await SharedPreferences.getInstance();
    if (level.value == null) return;
    final data = {
      'level': level.value!.toJson(),
      'moves': moves.value,
      'time': time.value,
      'paused': paused.value,
      'inMenu': inMenu.value,
      'history': _history.map((h) => h.toJson()).toList(),
    };
    await p.setString('flow_state', jsonEncode(data));
  }

  Future<void> _load() async {
    final p = _prefs ?? await SharedPreferences.getInstance();
    final raw = p.getString('flow_state');
    if (raw == null) {
      // start in menu
      inMenu.value = true;
      paused.value = true;
      return;
    }
    try {
      final map = jsonDecode(raw);
      final lvl = Level.fromJson(map['level']);
      final hist = (map['history'] as List).map((e) => Level.fromJson(e as Map)).toList();
      level.value = lvl;
      moves.value = (map['moves'] as num).toInt();
      time.value = (map['time'] as num).toInt();
      paused.value = map['paused'] as bool;
      inMenu.value = map['inMenu'] as bool? ?? true;
      _history.clear();
      _history.addAll(hist);
    } catch (_) {
      inMenu.value = true;
      paused.value = true;
    }
  }

  String formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = secs.toString().padLeft(2, '0');
    return '$minutesStr:$secondsStr';
  }

  void dispose() {
    _ticker?.cancel();
  }
}
