import 'package:flame/components.dart';
import 'package:flutter_hooks_riverpod/flutter_hooks_riverpod.dart';

import '../data/game_constants.dart';
import '../models/game_state.dart';

class ScoreManager extends Component {
  final WidgetRef ref;
  double _distanceTraveled = 0.0;
  int _comboMultiplier = 1;
  int _consecutiveCollectibles = 0;
  DateTime? _lastCollectibleTime;

  ScoreManager({required this.ref});

  int get currentScore => ref.read(gameStateProvider).score;
  int get currentCoins => ref.read(gameStateProvider).coins;
  int get highScore => ref.read(gameStateProvider).highScore.toInt();

  @override
  void update(double dt) {
    super.update(dt);

    // Add distance-based score
    addDistanceScore(dt);

    // Reset combo if too much time has passed
    _checkComboTimeout();
  }

  void addDistanceScore(double dt) {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null && gameStateManager.isPlaying) {
      final points = (dt * GameConstants.distanceScoreRate).round();
      gameStateManager.addScore(points);
      _distanceTraveled += dt;
    }
  }

  void addCoin(int value) {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      _updateCombo();
      final multiplier = gameStateManager.gameState.coinMultiplier * _comboMultiplier;
      final finalValue = value * multiplier;

      gameStateManager.addCoins(finalValue);
      gameStateManager.addScore(finalValue);

      _lastCollectibleTime = DateTime.now();
    }
  }

  void addGem(int value) {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      _updateCombo();
      final multiplier = gameStateManager.gameState.coinMultiplier * _comboMultiplier;
      final finalValue = value * multiplier;

      gameStateManager.addCoins(finalValue);
      gameStateManager.addScore(finalValue * 2); // Gems give double score

      _lastCollectibleTime = DateTime.now();
    }
  }

  void addPowerUpBonus(PowerUpType powerUpType) {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      int bonusPoints;
      switch (powerUpType) {
        case PowerUpType.shield:
          bonusPoints = 25;
          break;
        case PowerUpType.magnet:
          bonusPoints = 30;
          break;
        case PowerUpType.speedBoost:
          bonusPoints = 20;
          break;
        case PowerUpType.coinMultiplier:
          bonusPoints = 40;
          break;
      }

      gameStateManager.addScore(bonusPoints * _comboMultiplier);
    }
  }

  void addObstacleAvoidedBonus() {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      gameStateManager.incrementObstaclesAvoided();
    }
  }

  void _updateCombo() {
    _consecutiveCollectibles++;

    // Update combo multiplier based on consecutive collectibles
    if (_consecutiveCollectibles >= 10) {
      _comboMultiplier = 3;
    } else if (_consecutiveCollectibles >= 5) {
      _comboMultiplier = 2;
    } else {
      _comboMultiplier = 1;
    }
  }

  void _checkComboTimeout() {
    if (_lastCollectibleTime != null) {
      final timeSinceLastCollectible = DateTime.now().difference(_lastCollectibleTime!);
      if (timeSinceLastCollectible.inSeconds > 3) {
        _resetCombo();
      }
    }
  }

  void _resetCombo() {
    _consecutiveCollectibles = 0;
    _comboMultiplier = 1;
    _lastCollectibleTime = null;
  }

  void resetScore() {
    _distanceTraveled = 0.0;
    _comboMultiplier = 1;
    _consecutiveCollectibles = 0;
    _lastCollectibleTime = null;
  }

  // Calculate score based on different factors
  int calculateTotalScore({
    required int baseScore,
    required int coinsCollected,
    required int obstaclesAvoided,
    required double distanceTraveled,
    required int powerUpsCollected,
    required double timeAlive,
  }) {
    int totalScore = baseScore;

    // Distance bonus
    totalScore += (distanceTraveled * GameConstants.distanceScoreRate).round();

    // Obstacle avoidance bonus
    totalScore += obstaclesAvoided * GameConstants.obstacleAvoidanceBonus;

    // Power-up collection bonus
    totalScore += powerUpsCollected * 15;

    // Time alive bonus (for endless games)
    totalScore += (timeAlive * 10).round();

    // Difficulty multiplier
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      totalScore = (totalScore * gameStateManager.currentDifficulty).round();
    }

    return totalScore;
  }

  // Get statistics for game over screen
  Map<String, dynamic> getGameStatistics() {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      return {
        'score': gameStateManager.currentScore,
        'coins': gameStateManager.currentCoins,
        'distance': gameStateManager.gameState.distance,
        'obstaclesAvoided': gameStateManager.gameState.obstaclesAvoided,
        'powerUpsCollected': gameStateManager.gameState.powerUpsCollected,
        'level': gameStateManager.gameState.level,
        'highScore': gameStateManager.gameState.highScore.toInt(),
        'timeAlive': _distanceTraveled / gameStateManager.currentRiverSpeed,
      };
    }
    return {};
  }
}

// Placeholder for GameStateManager
class GameStateManager extends Component {
  bool get isPlaying => false;
  GameState get gameState => const GameState();
  void addScore(int points) {}
  void addCoins(int coins) {}
  void incrementObstaclesAvoided() {}
  double get currentDifficulty => 1.0;
  double get currentRiverSpeed => 100.0;
  int get currentScore => 0;
  int get currentCoins => 0;
  double get highScore => 0.0;
}

// Provider for game state (would be properly set up in actual implementation)
final gameStateProvider = Provider<GameState>((ref) => const GameState());