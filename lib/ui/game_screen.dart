// lib/ui/game_screen.dart
import 'package:flow_game/ui/menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:signals_flutter/signals_flutter.dart';
import '../game_signal.dart';
import 'board_widget.dart';
import 'pause_overlay.dart';

class GameScreen extends StatefulWidget {
  final GameSignal game;
  const GameScreen({required this.game, super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    widget.game.onWin = () async {
      _confetti.play();
      // show dialog is handled by painter or elsewhere; keep UI responsive
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) {
            final lvl = widget.game.level.value!;
            return AlertDialog(
              title: const Text('Você venceu!'),
              content: Text('Tempo: ${widget.game.formatedTime}\nMovimentos: ${widget.game.moves()}'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.game.newGame(size: lvl.size, pairs: lvl.endpoints.length);
                  },
                  child: const Text('Próximo'),
                ),
                TextButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MenuScreen())), child: const Text('Fechar')),
              ],
            );
          },
        );
      }
    };
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flow • Jogo'),
        actions: [
          IconButton(icon: const Icon(Icons.pause), onPressed: () => setState(() => widget.game.pause())),
          IconButton(icon: const Icon(Icons.undo), onPressed: () => widget.game.undo()),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 8),
              Watch((_) {
                final t = widget.game.formatedTime;
                final m = widget.game.moves();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Text('⏱ $t', style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 12),
                      Text('🔁 $m', style: const TextStyle(fontSize: 16)),
                      const Spacer(),
                      ElevatedButton(onPressed: () => widget.game.newGame(size: 6, pairs: 6), child: const Text('Novo')),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              Expanded(
                child: Watch((_) {
                  final lvl = widget.game.level();
                  if (lvl == null) return const Center(child: CircularProgressIndicator());
                  return Center(child: BoardWidget(game: widget.game, level: lvl));
                }),
              ),
              const SizedBox(height: 12),
            ],
          ),
          // Confetti
          Positioned.fill(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                emissionFrequency: 0.02,
                numberOfParticles: 20,
              ),
            ),
          ),
          // Pause overlay
          Watch((_) {
            final isPaused = widget.game.paused();
            if (!isPaused) return const SizedBox.shrink();
            return PauseOverlay(
              onResume: () {
                widget.game.resume();
                setState(() {});
              },
              onExitToMenu: () {
                widget.game.pause();
                Navigator.of(context).pop();
              },
            );
          }),
        ],
      ),
    );
  }
}
