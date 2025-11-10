import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/river_game.dart';
import '../managers/game_state_manager.dart';
import 'game_over_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late RiverGame _riverGame;

  @override
  void initState() {
    super.initState();
    _riverGame = RiverGame(
      ref: ref,
      onGameOver: _showGameOverScreen,
    );
  }

  void _showGameOverScreen() {
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => GameOverScreen(
          onRestart: _restartGame,
          onMenu: _returnToMenu,
        ),
      );
    }
  }

  void _restartGame() {
    Navigator.of(context).pop(); // Close game over dialog
    _riverGame.restartGame();
  }

  void _returnToMenu() {
    Navigator.of(context).pop(); // Close game over dialog
    Navigator.of(context).pop(); // Return to menu
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade900,
      body: Stack(
        children: [
          // Game widget
          GameWidget(game: _riverGame),

          // Top overlay UI (if needed)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).padding.top,
              color: Colors.transparent,
            ),
          ),

          // Back button (for debugging)
          if (kDebugMode)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 10,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withOpacity(0.5),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _riverGame.dispose();
    super.dispose();
  }
}

// Add kDebugMode import
const bool kDebugMode = true;