enum PowerUpType {
  shield,
  magnet,
  speedBoost,
  coinMultiplier,
}

extension PowerUpTypeExtension on PowerUpType {
  String get name {
    switch (this) {
      case PowerUpType.shield:
        return 'Shield';
      case PowerUpType.magnet:
        return 'Magnet';
      case PowerUpType.speedBoost:
        return 'Speed Boost';
      case PowerUpType.coinMultiplier:
        return 'Coin Multiplier';
    }
  }

  String get description {
    switch (this) {
      case PowerUpType.shield:
        return 'Protects from obstacles';
      case PowerUpType.magnet:
        return 'Attracts nearby coins';
      case PowerUpType.speedBoost:
        return 'Increases boat speed';
      case PowerUpType.coinMultiplier:
        return 'Doubles coin value';
    }
  }

  Duration get duration {
    switch (this) {
      case PowerUpType.shield:
        return const Duration(seconds: 5);
      case PowerUpType.magnet:
        return const Duration(seconds: 8);
      case PowerUpType.speedBoost:
        return const Duration(seconds: 6);
      case PowerUpType.coinMultiplier:
        return const Duration(seconds: 10);
    }
  }

  String get assetPath {
    switch (this) {
      case PowerUpType.shield:
        return 'assets/images/powerups/shield.png';
      case PowerUpType.magnet:
        return 'assets/images/powerups/magnet.png';
      case PowerUpType.speedBoost:
        return 'assets/images/powerups/speed_boost.png';
      case PowerUpType.coinMultiplier:
        return 'assets/images/powerups/coin_multiplier.png';
    }
  }
}