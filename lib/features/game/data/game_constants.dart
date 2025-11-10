class GameConstants {
  // Screen and viewport configuration
  static const double designWidth = 430.0;
  static const double designHeight = 932.0;
  static const double gameAreaHeightRatio = 0.8; // 80% of screen for game area

  // Physics parameters
  static const double gravity = 980.0; // pixels/s^2
  static const double riverFriction = 0.98; // water resistance
  static const double boatAcceleration = 500.0; // pixels/s^2
  static const double boatMaxSpeed = 300.0; // pixels/s
  static const double boatDeceleration = 800.0; // pixels/s^2

  // River configuration
  static const double riverWidth = 380.0; // pixels
  static const double riverBankWidth = 25.0; // pixels on each side
  static const double initialRiverSpeed = 100.0; // pixels/s
  static const double speedIncrementPerSecond = 0.5; // speed increase over time
  static const double maxRiverSpeed = 400.0; // pixels/s

  // Game configuration
  static const int maxLives = 3;
  static const double initialSpawnRate = 2.0; // seconds between spawns
  static const double minSpawnRate = 0.5; // minimum spawn interval
  static const double spawnRateDecrease = 0.01; // decrease per second

  // Scoring system
  static const int coinValue = 10;
  static const int gemValue = 50;
  static const double distanceScoreRate = 1.0; // points per meter traveled
  static const int obstacleAvoidanceBonus = 5;

  // Collision detection
  static const double boatHitboxRadius = 20.0;
  static const double obstacleHitboxRadius = 25.0;
  static const double coinHitboxRadius = 15.0;
  static const double powerUpHitboxRadius = 20.0;

  // Power-up configuration
  static const Duration shieldDuration = Duration(seconds: 5);
  static const Duration magnetDuration = Duration(seconds: 8);
  static const Duration speedBoostDuration = Duration(seconds: 6);
  static const Duration coinMultiplierDuration = Duration(seconds: 10);
  static const double magnetRange = 100.0; // pixels
  static const double speedBoostMultiplier = 1.5;
  static const int coinMultiplierValue = 2;

  // Object pooling configuration
  static const int maxObstaclesInPool = 20;
  static const int maxCoinsInPool = 30;
  static const int maxPowerUpsInPool = 10;

  // Parallax background layers
  static const List<double> parallaxSpeeds = [0.1, 0.3, 0.6]; // relative to river speed

  // Game state transitions
  static const Duration gameOverDelay = Duration(seconds: 1);
  static const Duration invulnerabilityDuration = Duration(milliseconds: 1500);

  // River current effects
  static const double currentStrength = 50.0; // pixels/s
  static const double currentVariationFrequency = 0.5; // Hz
  static const double currentVariationAmplitude = 0.3; // relative strength

  // Audio configuration
  static const double backgroundMusicVolume = 0.5;
  static const double sfxVolume = 0.8;

  // Performance settings
  static const double targetFPS = 60.0;
  static const int maxParticles = 50;

  // Difficulty scaling
  static const double difficultyIncreaseRate = 0.001; // per frame
  static const double maxDifficultyMultiplier = 3.0;
}