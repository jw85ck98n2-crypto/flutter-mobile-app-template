import 'package:flame/components.dart';
import 'package:flutter_hooks_riverpod/flutter_hooks_riverpod.dart';

import '../data/game_constants.dart';
import '../models/game_state.dart';

class GameStateManager extends Component {
  final WidgetRef ref;
  late GameState _gameState;

  GameStateManager({required this.ref}) {
    _gameState = const GameState();
  }

  // Getters for game state
  bool get isGameOver => _gameState.status == GameStatus.gameOver;
  bool get isPaused => _gameState.status == GameStatus.paused;
  bool get isPlaying => _gameState.status == GameStatus.playing;
  bool get isMenu => _gameState.status == GameStatus.menu;

  int get currentLives => _gameState.lives;
  int get currentScore => _gameState.score;
  int get currentCoins => _gameState.coins;
  double get currentRiverSpeed => _gameState.riverSpeed;
  double get currentDifficulty => _gameState.difficulty;

  GameState get gameState => _gameState;

  @override
  void update(double dt) {
    super.update(dt);
    if (isPlaying) {
      updateGameSpeed(dt);
      updateDifficulty(dt);
      updatePowerUpTimers(dt);
    }
  }

  void updateGameSpeed(double dt) {
    // Gradually increase river speed over time
    final newSpeed = _gameState.riverSpeed + (GameConstants.speedIncrementPerSecond * dt);
    _gameState = _gameState.copyWith(
      riverSpeed: newSpeed.clamp(GameConstants.initialRiverSpeed, GameConstants.maxRiverSpeed),
    );
  }

  void updateDifficulty(double dt) {
    // Gradually increase difficulty
    final newDifficulty = _gameState.difficulty + (GameConstants.difficultyIncreaseRate * dt);
    _gameState = _gameState.copyWith(
      difficulty: newDifficulty.clamp(0.0, GameConstants.maxDifficultyMultiplier),
    );
  }

  void updatePowerUpTimers(double dt) {
    final updatedState = _gameState.copyWith(
      shieldRemaining: _gameState.shieldRemaining - dt,
      magnetRemaining: _gameState.magnetRemaining - dt,
      speedBoostRemaining: _gameState.speedBoostRemaining - dt,
      coinMultiplierRemaining: _gameState.coinMultiplierRemaining - dt,
    );

    // Check if any power-ups have expired
    List<PowerUpType> expiredPowerUps = [];
    List<PowerUpType> activePowerUps = List.from(_gameState.activePowerUps);

    if (_gameState.shieldRemaining.inMilliseconds <= 0 && _gameState.hasShield) {
      expiredPowerUps.add(PowerUpType.shield);
      activePowerUps.remove(PowerUpType.shield);
    }

    if (_gameState.magnetRemaining.inMilliseconds <= 0 && _gameState.hasMagnet) {
      expiredPowerUps.add(PowerUpType.magnet);
      activePowerUps.remove(PowerUpType.magnet);
    }

    if (_gameState.speedBoostRemaining.inMilliseconds <= 0 && _gameState.hasSpeedBoost) {
      expiredPowerUps.add(PowerUpType.speedBoost);
      activePowerUps.remove(PowerUpType.speedBoost);
    }

    if (_gameState.coinMultiplierRemaining.inMilliseconds <= 0 && _gameState.coinMultiplier > 1) {
      expiredPowerUps.add(PowerUpType.coinMultiplier);
      activePowerUps.remove(PowerUpType.coinMultiplier);
    }

    _gameState = updatedState.copyWith(
      hasShield: updatedState.shieldRemaining.inMilliseconds > 0,
      hasMagnet: updatedState.magnetRemaining.inMilliseconds > 0,
      hasSpeedBoost: updatedState.speedBoostRemaining.inMilliseconds > 0,
      coinMultiplier: updatedState.coinMultiplierRemaining.inMilliseconds > 0 ? 2 : 1,
      activePowerUps: activePowerUps,
    );

    // Notify player boat of expired power-ups
    for (final powerUp in expiredPowerUps) {
      final player = parent?.children?.whereType<PlayerBoat>().firstOrNull;
      player?.deactivatePowerUp(powerUp);
    }
  }

  void startGame() {
    _gameState = const GameState(
      status: GameStatus.playing,
      riverSpeed: GameConstants.initialRiverSpeed,
    );
  }

  void pauseGame() {
    if (isPlaying) {
      _gameState = _gameState.copyWith(status: GameStatus.paused);
    }
  }

  void resumeGame() {
    if (isPaused) {
      _gameState = _gameState.copyWith(status: GameStatus.playing);
    }
  }

  void gameOver() {
    _gameState = _gameState.copyWith(
      status: GameStatus.gameOver,
      highScore: _gameState.score > _gameState.highScore ? _gameState.score.toDouble() : _gameState.highScore,
    );
  }

  void resetGame() {
    _gameState = const GameState(
      highScore: _gameState.highScore, // Keep high score
      riverSpeed: GameConstants.initialRiverSpeed,
    );
  }

  void takeDamage(int damage) {
    final newLives = (_gameState.lives - damage).clamp(0, GameConstants.maxLives);
    _gameState = _gameState.copyWith(lives: newLives);

    if (newLives <= 0) {
      gameOver();
    }
  }

  void addScore(int points) {
    _gameState = _gameState.copyWith(score: _gameState.score + points);
  }

  void addCoins(int coins) {
    final multiplier = _gameState.coinMultiplier;
    _gameState = _gameState.copyWith(
      coins: _gameState.coins + (coins * multiplier),
      coinsCollected: _gameState.coinsCollected + coins,
    );
  }

  void addDistance(double distance) {
    final points = (distance * GameConstants.distanceScoreRate).round();
    _gameState = _gameState.copyWith(
      distance: _gameState.distance + distance.round(),
      score: _gameState.score + points,
    );
  }

  void incrementObstaclesAvoided() {
    _gameState = _gameState.copyWith(
      obstaclesAvoided: _gameState.obstaclesAvoided + 1,
      score: _gameState.score + GameConstants.obstacleAvoidanceBonus,
    );
  }

  void activatePowerUp(PowerUpType powerUpType) {
    final duration = powerUpType.duration;
    final now = Duration.zero; // Would use actual game time

    List<PowerUpType> activePowerUps = List.from(_gameState.activePowerUps);
    if (!activePowerUps.contains(powerUpType)) {
      activePowerUps.add(powerUpType);
    }

    _gameState = _gameState.copyWith(
      activePowerUps: activePowerUps,
    );

    switch (powerUpType) {
      case PowerUpType.shield:
        _gameState = _gameState.copyWith(
          hasShield: true,
          shieldRemaining: duration,
        );
        break;
      case PowerUpType.magnet:
        _gameState = _gameState.copyWith(
          hasMagnet: true,
          magnetRemaining: duration,
        );
        break;
      case PowerUpType.speedBoost:
        _gameState = _gameState.copyWith(
          hasSpeedBoost: true,
          speedBoostRemaining: duration,
          speedMultiplier: GameConstants.speedBoostMultiplier,
        );
        break;
      case PowerUpType.coinMultiplier:
        _gameState = _gameState.copyWith(
          coinMultiplier: GameConstants.coinMultiplierValue,
          coinMultiplierRemaining: duration,
        );
        break;
    }

    _gameState = _gameState.copyWith(
      powerUpsCollected: _gameState.powerUpsCollected + 1,
    );
  }

  void levelUp() {
    _gameState = _gameState.copyWith(
      level: _gameState.level + 1,
      difficulty: (_gameState.difficulty + 0.1).clamp(0.0, GameConstants.maxDifficultyMultiplier),
    );
  }
}

// Placeholder for PlayerBoat class - would be imported from entities
class PlayerBoat extends Component {
  void deactivatePowerUp(PowerUpType powerUpType) {
    // Implementation would be in the actual PlayerBoat class
  }
}