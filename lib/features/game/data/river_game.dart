import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../components/river_background.dart';
import '../components/game_hud.dart';
import '../entities/player_boat.dart';
import '../managers/obstacle_manager.dart';
import '../managers/collectible_manager.dart';
import '../managers/game_state_manager.dart';
import '../managers/score_manager.dart';
import 'game_constants.dart';

class RiverGame extends FlameGame
    with HasCollisionDetection, HasKeyboardHandlerComponents, TapCallbacks {
  late PlayerBoat player;
  late RiverBackground background;
  late ObstacleManager obstacleManager;
  late CollectibleManager collectibleManager;
  late GameStateManager gameStateManager;
  late ScoreManager scoreManager;
  late GameHUD gameHud;

  final WidgetRef ref;
  final VoidCallback? onGameOver;

  RiverGame({
    required this.ref,
    this.onGameOver,
  });

  @override
  Future<void> onLoad() async {
    // Set up camera and viewport
    setupCamera();

    // Add background first (bottom layer)
    background = RiverBackground();
    await add(background);

    // Add game managers
    gameStateManager = GameStateManager(ref: ref);
    await add(gameStateManager);

    scoreManager = ScoreManager(ref: ref);
    await add(scoreManager);

    // Add player
    player = PlayerBoat();
    await add(player);

    // Add obstacle and collectible managers
    obstacleManager = ObstacleManager();
    await add(obstacleManager);

    collectibleManager = CollectibleManager();
    await add(collectibleManager);

    // Add HUD overlay (top layer)
    gameHud = GameHUD();
    await add(gameHud);

    // Set up collision detection
    setupCollisions();
  }

  void setupCamera() {
    camera.viewport = FixedResolutionViewport(
      Vector2(GameConstants.designWidth, GameConstants.designHeight * GameConstants.gameAreaHeightRatio),
    );

    // Position camera to show game area
    camera.viewfinder.position = Vector2(
      GameConstants.designWidth / 2,
      GameConstants.designHeight * GameConstants.gameAreaHeightRatio / 2,
    );
  }

  void setupCollisions() {
    // Configure collision detection groups if needed
    // This can be expanded based on specific collision requirements
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update game speed based on time/difficulty
    gameStateManager.updateGameSpeed(dt);

    // Check game over conditions
    if (gameStateManager.isGameOver && onGameOver != null) {
      onGameOver!();
    }
  }

  @override
  bool onTapDown(TapDownInfo info) {
    // Handle tap input for player movement
    final tapPosition = info.eventPosition.game;
    player.moveToPosition(tapPosition);
    return true;
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    // Handle keyboard input for testing/desktop
    if (event is KeyDownEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowLeft:
        case LogicalKeyboardKey.keyA:
          player.startMovingLeft();
          return KeyEventResult.handled;
        case LogicalKeyboardKey.arrowRight:
        case LogicalKeyboardKey.keyD:
          player.startMovingRight();
          return KeyEventResult.handled;
        case LogicalKeyboardKey.space:
        case LogicalKeyboardKey.keyP:
          togglePause();
          return KeyEventResult.handled;
      }
    } else if (event is KeyUpEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowLeft:
        case LogicalKeyboardKey.arrowRight:
        case LogicalKeyboardKey.keyA:
        case LogicalKeyboardKey.keyD:
          player.stopMoving();
          return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  void togglePause() {
    if (gameStateManager.isPlaying) {
      pauseGame();
    } else if (gameStateManager.isPaused) {
      resumeGame();
    }
  }

  void pauseGame() {
    pauseEngine();
    gameStateManager.pauseGame();
  }

  void resumeGame() {
    resumeEngine();
    gameStateManager.resumeGame();
  }

  void restartGame() {
    // Reset all game components
    gameStateManager.resetGame();
    scoreManager.resetScore();
    player.reset();
    obstacleManager.reset();
    collectibleManager.reset();

    resumeEngine();
  }

  // Getters for game state
  bool get isGameOver => gameStateManager.isGameOver;
  bool get isPaused => gameStateManager.isPaused;
  bool get isPlaying => gameStateManager.isPlaying;

  double get currentRiverSpeed => gameStateManager.currentRiverSpeed;
  int get currentScore => scoreManager.currentScore;
  int get currentLives => gameStateManager.currentLives;
}