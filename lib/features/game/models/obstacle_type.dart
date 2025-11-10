enum ObstacleType {
  rock,
  log,
  whirlpool,
}

extension ObstacleTypeExtension on ObstacleType {
  String get name {
    switch (this) {
      case ObstacleType.rock:
        return 'Rock';
      case ObstacleType.log:
        return 'Log';
      case ObstacleType.whirlpool:
        return 'Whirlpool';
    }
  }

  double get size {
    switch (this) {
      case ObstacleType.rock:
        return 40.0;
      case ObstacleType.log:
        return 60.0;
      case ObstacleType.whirlpool:
        return 50.0;
    }
  }

  double get damage {
    switch (this) {
      case ObstacleType.rock:
        return 1.0; // 1 life
      case ObstacleType.log:
        return 1.0; // 1 life
      case ObstacleType.whirlpool:
        return 0.5; // Partial damage, but slows down
    }
  }

  String get assetPath {
    switch (this) {
      case ObstacleType.rock:
        return 'assets/images/obstacles/rock.png';
      case ObstacleType.log:
        return 'assets/images/obstacles/log.png';
      case ObstacleType.whirlpool:
        return 'assets/images/obstacles/whirlpool.png';
    }
  }

  bool get isMoving {
    switch (this) {
      case ObstacleType.rock:
        return false; // Static
      case ObstacleType.log:
        return true; // Moving
      case ObstacleType.whirlpool:
        return false; // Static but has effect
    }
  }

  double get speed {
    switch (this) {
      case ObstacleType.rock:
        return 0.0;
      case ObstacleType.log:
        return 50.0; // Moves horizontally
      case ObstacleType.whirlpool:
        return 0.0;
    }
  }
}