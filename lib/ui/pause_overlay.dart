// lib/ui/pause_overlay.dart
import 'package:flutter/material.dart';

class PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onExitToMenu;
  const PauseOverlay({required this.onResume, required this.onExitToMenu, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          width: 300,
          decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Pausado', style: TextStyle(fontSize: 22)),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: onResume, child: const Text('Retomar')),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: onExitToMenu, child: const Text('Sair para o Menu')),
            ],
          ),
        ),
      ),
    );
  }
}
