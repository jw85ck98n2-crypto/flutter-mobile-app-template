import 'dart:math';

import 'package:flame/components.dart';

import '../data/game_constants.dart';
import '../entities/obstacle.dart';
import '../models/obstacle_type.dart';

class ObstacleManager extends Component with HasGameRef {
  late List<Obstacle> _obstaclePool;
  double _spawnTimer = 0.0;
  double _currentSpawnRate = GameConstants.initialSpawnRate;
  final Random _random = Random();

  @override
  Future<void> onLoad() async {
    // Initialize object pool
    _initializeObstaclePool();
  }

  void _initializeObstaclePool() {
    _obstaclePool = [];
    for (int i = 0; i < GameConstants.maxObstaclesInPool; i++) {
      final obstacleType = _getRandomObstacleType();
      final obstacle = Obstacle(type: obstacleType, position: Vector2.zero());
      obstacle.removeFromParent();
      _obstaclePool.add(obstacle);
    }
  }

  ObstacleType _getRandomObstacleType() {
    final types = ObstacleType.values;
    return types[_random.nextInt(types.length)];
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update spawn timer
    _spawnTimer += dt;

    // Update spawn rate based on game difficulty
    _updateSpawnRate();

    // Spawn obstacles
    if (_spawnTimer >= _currentSpawnRate) {
      _spawnObstacle();
      _spawnTimer = 0.0;
    }

    // Clean up off-screen obstacles
    _cleanupObstacles();
  }

  void _updateSpawnRate() {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      // Decrease spawn rate (increase frequency) based on difficulty
      final difficultyMultiplier = gameStateManager.currentDifficulty;
      final newRate = GameConstants.initialSpawnRate * (1.0 - (difficultyMultiplier - 1.0) * 0.1);
      _currentSpawnRate = newRate.clamp(GameConstants.minSpawnRate, GameConstants.initialSpawnRate);
    }
  }

  void _spawnObstacle() {
    // Get available obstacle from pool
    final obstacle = _getAvailableObstacle();
    if (obstacle == null) return;

    // Calculate spawn position
    final spawnPosition = _calculateSpawnPosition(obstacle.type);

    // Configure obstacle
    obstacle.position = spawnPosition;
    obstacle.type; // Type is already set

    // Add to game
    add(obstacle);
  }

  Obstacle? _getAvailableObstacle() {
    // Find first available obstacle in pool
    for (final obstacle in _obstaclePool) {
      if (!obstacle.isMounted) {
        return obstacle;
      }
    }

    // If no available obstacles, create a new one if under limit
    if (_obstaclePool.length < GameConstants.maxObstaclesInPool) {
      final obstacleType = _getRandomObstacleType();
      final newObstacle = Obstacle(type: obstacleType, position: Vector2.zero());
      _obstaclePool.add(newObstacle);
      return newObstacle;
    }

    return null;
  }

  Vector2 _calculateSpawnPosition(ObstacleType type) {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    final riverSpeed = gameStateManager?.currentRiverSpeed ?? GameConstants.initialRiverSpeed;

    // Spawn above the screen
    final y = -type.size;

    // Calculate x position within river bounds
    final minX = GameConstants.riverBankWidth + type.size / 2;
    final maxX = GameConstants.designWidth - GameConstants.riverBankWidth - type.size / 2;
    final x = minX + _random.nextDouble() * (maxX - minX);

    return Vector2(x, y);
  }

  void _cleanupObstacles() {
    // Remove obstacles that have gone off screen
    final obstaclesToRemove = <Obstacle>[];
    for (final obstacle in _obstaclePool) {
      if (obstacle.isMounted && obstacle.isOffScreen) {
        obstaclesToRemove.add(obstacle);
      }
    }

    for (final obstacle in obstaclesToRemove) {
      obstacle.removeFromParent();
    }
  }

  void spawnObstaclePattern(ObstaclePattern pattern) {
    switch (pattern) {
      case ObstaclePattern.line:
        _spawnLinePattern();
        break;
      case ObstaclePattern.vShape:
        _spawnVShapePattern();
        break;
      case ObstaclePattern.scatter:
        _spawnScatterPattern();
        break;
      case ObstaclePattern.chase:
        _spawnChasePattern();
        break;
    }
  }

  void _spawnLinePattern() {
    final obstacleType = _getRandomObstacleType();
    final count = 3 + _random.nextInt(3); // 3-5 obstacles

    for (int i = 0; i < count; i++) {
      final obstacle = _getAvailableObstacle();
      if (obstacle != null) {
        final x = GameConstants.riverBankWidth + (GameConstants.riverWidth / (count + 1)) * (i + 1);
        final y = -obstacleType.size - (i * 30); // Stagger vertically

        obstacle.position = Vector2(x, y);
        add(obstacle);
      }
    }
  }

  void _spawnVShapePattern() {
    final obstacleType = _getRandomObstacleType();
    final count = 3;
    final centerX = GameConstants.designWidth / 2;
    final spread = GameConstants.riverWidth * 0.3;

    for (int i = 0; i < count; i++) {
      final obstacle = _getAvailableObstacle();
      if (obstacle != null) {
        final xOffset = (i - 1) * spread / 2;
        final x = centerX + xOffset;
        final y = -obstacleType.size - (i.abs() * 20);

        obstacle.position = Vector2(x, y);
        add(obstacle);
      }
    }
  }

  void _spawnScatterPattern() {
    final count = 4 + _random.nextInt(3); // 4-6 obstacles

    for (int i = 0; i < count; i++) {
      final obstacleType = _getRandomObstacleType();
      final obstacle = _getAvailableObstacle();
      if (obstacle != null) {
        final spawnPosition = _calculateSpawnPosition(obstacleType);
        spawnPosition.y -= _random.nextDouble() * 100; // Add some vertical spread

        obstacle.position = spawnPosition;
        add(obstacle);
      }
    }
  }

  void _spawnChasePattern() {
    // Spawn obstacles that follow the player's general path
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    final player = parent?.children?.whereType<PlayerBoat>().firstOrNull;

    if (player != null) {
      final obstacle = _getAvailableObstacle();
      if (obstacle != null) {
        // Spawn near player's x position but above screen
        final x = player.position.x + (_random.nextDouble() - 0.5) * 100;
        final clampedX = x.clamp(
          GameConstants.riverBankWidth + obstacle.type.size / 2,
          GameConstants.designWidth - GameConstants.riverBankWidth - obstacle.type.size / 2,
        );

        obstacle.position = Vector2(clampedX, -obstacle.type.size);
        add(obstacle);
      }
    }
  }

  void reset() {
    // Remove all active obstacles
    for (final obstacle in _obstaclePool) {
      if (obstacle.isMounted) {
        obstacle.removeFromParent();
      }
    }

    // Reset spawn timer and rate
    _spawnTimer = 0.0;
    _currentSpawnRate = GameConstants.initialSpawnRate;
  }

  // Get count of active obstacles
  int get activeObstacleCount {
    return _obstaclePool.where((obstacle) => obstacle.isMounted).length;
  }
}

enum ObstaclePattern {
  line,
  vShape,
  scatter,
  chase,
}

// Placeholder for GameStateManager and PlayerBoat
class GameStateManager extends Component {
  double get currentDifficulty => 1.0;
  double get currentRiverSpeed => 100.0;
}

class PlayerBoat extends Component {
  Vector2 get position => Vector2.zero();
}