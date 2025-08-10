import 'package:flutter/material.dart';
import '../game_signal.dart';
import 'game_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final game = GameSignal();
  bool _hasSavedGame = false;
  bool _loading = true;

  int _boardSize = 6;
  int _pairs = 6;

  @override
  void initState() {
    super.initState();
    _checkSavedGame();
  }

  Future<void> _checkSavedGame() async {
    await game.init();
    setState(() {
      _hasSavedGame = game.level.value != null && !game.inMenu.value;
      _loading = false;
    });
  }

  @override
  void dispose() {
    game.dispose();
    super.dispose();
  }

  void _onBoardSizeChanged(int newSize) {
    setState(() {
      _boardSize = newSize;
      final maxPairs = (_boardSize * _boardSize) ~/ 2;
      if (_pairs > maxPairs) _pairs = maxPairs;
    });
  }

  void _onPairsChanged(int newPairs) {
    setState(() {
      final maxPairs = (_boardSize * _boardSize) ~/ 2;
      _pairs = newPairs.clamp(1, maxPairs);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final maxPairs = (_boardSize * _boardSize) ~/ 2;

    return Scaffold(
      appBar: AppBar(title: const Text('Flow • Menu')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Flow • Signals', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),

              // Board size slider
              Slider(
                value: _boardSize.toDouble(),
                min: 5,
                max: 10,
                divisions: 5,
                label: '$_boardSize',
                onChanged: (v) => _onBoardSizeChanged(v.round()),
              ),
              Text('Tamanho do tabuleiro: $_boardSize x $_boardSize', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 16),

              // Pairs slider
              Slider(
                value: _pairs.toDouble(),
                min: 2,
                max: maxPairs.toDouble().clamp(2, 12),
                divisions: (maxPairs.clamp(2, 12) - 1),
                label: '$_pairs',
                onChanged: (v) => _onPairsChanged(v.round()),
              ),
              Text('Número de pares: $_pairs (máx $maxPairs)', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: () {
                  game.newGame(size: _boardSize, pairs: _pairs);
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => GameScreen(game: game)));
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text('Iniciar Jogo ($_boardSize x $_boardSize, $_pairs pares)', style: const TextStyle(fontSize: 18)),
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed:
                    _hasSavedGame
                        ? () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => GameScreen(game: game)));
                        }
                        : null,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text('Continuar', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
