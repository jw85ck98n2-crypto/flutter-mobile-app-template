import 'dart:math';

import 'package:flame/components.dart';

import '../data/game_constants.dart';
import '../entities/coin.dart';
import '../entities/power_up.dart';
import '../models/power_up_type.dart';

class CollectibleManager extends Component with HasGameRef {
  late List<Coin> _coinPool;
  late List<PowerUp> _powerUpPool;
  double _coinSpawnTimer = 0.0;
  double _powerUpSpawnTimer = 0.0;
  final Random _random = Random();

  @override
  Future<void> onLoad() async {
    // Initialize object pools
    _initializeCoinPool();
    _initializePowerUpPool();
  }

  void _initializeCoinPool() {
    _coinPool = [];
    for (int i = 0; i < GameConstants.maxCoinsInPool; i++) {
      final coin = Coin(position: Vector2.zero());
      coin.removeFromParent();
      _coinPool.add(coin);
    }
  }

  void _initializePowerUpPool() {
    _powerUpPool = [];
    for (int i = 0; i < GameConstants.maxPowerUpsInPool; i++) {
      final powerUpType = PowerUpType.values[_random.nextInt(PowerUpType.values.length)];
      final powerUp = PowerUp(
        type: powerUpType,
        position: Vector2.zero(),
      );
      powerUp.removeFromParent();
      _powerUpPool.add(powerUp);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update spawn timers
    _coinSpawnTimer += dt;
    _powerUpSpawnTimer += dt;

    // Spawn coins
    if (_coinSpawnTimer >= 1.0) { // Spawn coin every second
      _spawnCoin();
      _coinSpawnTimer = 0.0;
    }

    // Spawn power-ups (less frequently)
    if (_powerUpSpawnTimer >= 8.0) { // Spawn power-up every 8 seconds
      _spawnPowerUp();
      _powerUpSpawnTimer = 0.0;
    }

    // Clean up off-screen collectibles
    _cleanupCollectibles();
  }

  void _spawnCoin() {
    // Get available coin from pool
    final coin = _getAvailableCoin();
    if (coin == null) return;

    // Calculate spawn position
    final spawnPosition = _calculateCoinSpawnPosition();

    // Configure coin
    coin.position = spawnPosition;
    coin.value = _random.nextBool() ? GameConstants.coinValue : GameConstants.coinValue * 2; // Regular or gold coin

    // Add to game
    add(coin);
  }

  void _spawnPowerUp() {
    // Get available power-up from pool
    final powerUp = _getAvailablePowerUp();
    if (powerUp == null) return;

    // Calculate spawn position
    final spawnPosition = _calculatePowerUpSpawnPosition();

    // Configure power-up
    powerUp.position = spawnPosition;

    // Add to game
    add(powerUp);
  }

  Coin? _getAvailableCoin() {
    // Find first available coin in pool
    for (final coin in _coinPool) {
      if (!coin.isMounted) {
        return coin;
      }
    }

    // If no available coins, create a new one if under limit
    if (_coinPool.length < GameConstants.maxCoinsInPool) {
      final newCoin = Coin(position: Vector2.zero());
      _coinPool.add(newCoin);
      return newCoin;
    }

    return null;
  }

  PowerUp? _getAvailablePowerUp() {
    // Find first available power-up in pool
    for (final powerUp in _powerUpPool) {
      if (!powerUp.isMounted) {
        return powerUp;
      }
    }

    // If no available power-ups, create a new one if under limit
    if (_powerUpPool.length < GameConstants.maxPowerUpsInPool) {
      final powerUpType = PowerUpType.values[_random.nextInt(PowerUpType.values.length)];
      final newPowerUp = PowerUp(
        type: powerUpType,
        position: Vector2.zero(),
      );
      _powerUpPool.add(newPowerUp);
      return newPowerUp;
    }

    return null;
  }

  Vector2 _calculateCoinSpawnPosition() {
    // Spawn above the screen
    final y = -20.0;

    // Calculate x position within river bounds
    final minX = GameConstants.riverBankWidth + 20.0;
    final maxX = GameConstants.designWidth - GameConstants.riverBankWidth - 20.0;
    final x = minX + _random.nextDouble() * (maxX - minX);

    return Vector2(x, y);
  }

  Vector2 _calculatePowerUpSpawnPosition() {
    // Spawn above the screen
    final y = -30.0;

    // Calculate x position within river bounds
    final minX = GameConstants.riverBankWidth + 30.0;
    final maxX = GameConstants.designWidth - GameConstants.riverBankWidth - 30.0;
    final x = minX + _random.nextDouble() * (maxX - minX);

    return Vector2(x, y);
  }

  void _cleanupCollectibles() {
    // Remove collectibles that have gone off screen
    _cleanupCoins();
    _cleanupPowerUps();
  }

  void _cleanupCoins() {
    final coinsToRemove = <Coin>[];
    for (final coin in _coinPool) {
      if (coin.isMounted && coin.isOffScreen) {
        coinsToRemove.add(coin);
      }
    }

    for (final coin in coinsToRemove) {
      coin.removeFromParent();
    }
  }

  void _cleanupPowerUps() {
    final powerUpsToRemove = <PowerUp>[];
    for (final powerUp in _powerUpPool) {
      if (powerUp.isMounted && powerUp.isOffScreen) {
        powerUpsToRemove.add(powerUp);
      }
    }

    for (final powerUp in powerUpsToRemove) {
      powerUp.removeFromParent();
    }
  }

  void spawnCoinPattern(CoinPattern pattern) {
    switch (pattern) {
      case CoinPattern.line:
        _spawnCoinLinePattern();
        break;
      case CoinPattern.arc:
        _spawnCoinArcPattern();
        break;
      case CoinPattern.cluster:
        _spawnCoinClusterPattern();
        break;
    }
  }

  void _spawnCoinLinePattern() {
    final count = 5 + _random.nextInt(3); // 5-7 coins

    for (int i = 0; i < count; i++) {
      final coin = _getAvailableCoin();
      if (coin != null) {
        final x = GameConstants.riverBankWidth + (GameConstants.riverWidth / (count + 1)) * (i + 1);
        final y = -20.0 - (i * 25); // Stagger vertically

        coin.position = Vector2(x, y);
        coin.value = GameConstants.coinValue;
        add(coin);
      }
    }
  }

  void _spawnCoinArcPattern() {
    final count = 7;
    final centerX = GameConstants.designWidth / 2;
    final radius = GameConstants.riverWidth * 0.3;

    for (int i = 0; i < count; i++) {
      final coin = _getAvailableCoin();
      if (coin != null) {
        final angle = (i / (count - 1)) * pi; // Half circle
        final x = centerX + (angle - pi / 2).cos() * radius;
        final y = -20.0 - (angle - pi / 2).sin() * radius;

        coin.position = Vector2(x, y);
        coin.value = GameConstants.coinValue;
        add(coin);
      }
    }
  }

  void _spawnCoinClusterPattern() {
    final centerX = GameConstants.riverBankWidth + GameConstants.riverWidth / 2;
    final centerY = -50.0;
    final clusterRadius = 50.0;
    final count = 6 + _random.nextInt(4); // 6-9 coins

    for (int i = 0; i < count; i++) {
      final coin = _getAvailableCoin();
      if (coin != null) {
        final angle = _random.nextDouble() * 2 * pi;
        final distance = _random.nextDouble() * clusterRadius;
        final x = centerX + angle.cos() * distance;
        final y = centerY + angle.sin() * distance;

        coin.position = Vector2(x, y);
        coin.value = _random.nextBool() ? GameConstants.coinValue : GameConstants.gemValue;
        add(coin);
      }
    }
  }

  void reset() {
    // Remove all active collectibles
    for (final coin in _coinPool) {
      if (coin.isMounted) {
        coin.removeFromParent();
      }
    }

    for (final powerUp in _powerUpPool) {
      if (powerUp.isMounted) {
        powerUp.removeFromParent();
      }
    }

    // Reset spawn timers
    _coinSpawnTimer = 0.0;
    _powerUpSpawnTimer = 0.0;
  }

  // Get count of active collectibles
  int get activeCoinCount {
    return _coinPool.where((coin) => coin.isMounted).length;
  }

  int get activePowerUpCount {
    return _powerUpPool.where((powerUp) => powerUp.isMounted).length;
  }
}

enum CoinPattern {
  line,
  arc,
  cluster,
}