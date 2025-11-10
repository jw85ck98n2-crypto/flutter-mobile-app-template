import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/effects.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';

import '../data/game_constants.dart';
import '../managers/game_state_manager.dart';
import '../managers/score_manager.dart';
import '../models/power_up_type.dart';
import '../models/obstacle_type.dart';

class PlayerBoat extends PositionComponent
    with CollisionCallbacks, HasGameRef {
  late ShapeHitbox hitbox;

  // Physics properties
  Vector2 _velocity = Vector2.zero();
  Vector2 _targetPosition = Vector2.zero();
  bool _isMovingToTarget = false;

  // Movement states
  bool _movingLeft = false;
  bool _movingRight = false;

  // Boat properties
  double _currentSpeed = 0.0;
  double _shieldOpacity = 0.0;
  bool _hasShield = false;
  bool _hasMagnet = false;
  bool _hasSpeedBoost = false;
  double _magnetEffect = 0.0;

  // Animation and effects
  late SpriteComponent boatSprite;
  late SpriteComponent shieldSprite;
  late SpriteComponent magnetEffect;

  // River boundaries
  late double _leftBound;
  late double _rightBound;

  @override
  Future<void> onLoad() async {
    // Set initial position
    position = Vector2(
      GameConstants.designWidth / 2,
      GameConstants.designHeight * GameConstants.gameAreaHeightRatio * 0.8,
    );

    // Set boat size
    size = Vector2(40, 60);

    // Calculate river boundaries
    _leftBound = GameConstants.riverBankWidth;
    _rightBound = GameConstants.designWidth - GameConstants.riverBankWidth;

    // Create boat sprite (placeholder for actual asset)
    boatSprite = SpriteComponent()
      ..sprite = await _createBoatSprite()
      ..size = size
      ..anchor = Anchor.center;
    add(boatSprite);

    // Create shield effect sprite
    shieldSprite = SpriteComponent()
      ..sprite = await _createShieldSprite()
      ..size = size * 1.5
      ..anchor = Anchor.center
      ..opacity = 0.0;
    add(shieldSprite);

    // Create magnet effect sprite
    magnetEffect = SpriteComponent()
      ..sprite = await _createMagnetSprite()
      ..size = size * 2.0
      ..anchor = Anchor.center
      ..opacity = 0.0;
    add(magnetEffect);

    // Add collision hitbox
    hitbox = CircleHitbox(
      radius: GameConstants.boatHitboxRadius,
      anchor: Anchor.center,
    );
    add(hitbox);

    // Add visual effects
    _addWakeEffect();
  }

  Future<Sprite> _createBoatSprite() async {
    // Placeholder - in real implementation, load from assets
    // return Sprite(await Images().load('assets/images/boat.png'));
    return _createColoredSprite(Colors.blue);
  }

  Future<Sprite> _createShieldSprite() async {
    // Placeholder for shield bubble
    return _createColoredSprite(Colors.cyan.withOpacity(0.3));
  }

  Future<Sprite> _createMagnetSprite() async {
    // Placeholder for magnet field
    return _createColoredSprite(Colors.purple.withOpacity(0.2));
  }

  Sprite _createColoredSprite(Color color) {
    // Create a simple colored rectangle as placeholder
    // In real implementation, load actual sprite assets
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);
    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  void _addWakeEffect() {
    // Add particle effect for boat wake
    final wakeEffect = ParticleSystemComponent(
      particle: CircleParticle(
        radius: 2.0,
        paint: Paint()..color = Colors.white.withOpacity(0.6),
      ),
      position: Vector2(0, height / 2),
      anchor: Anchor.center,
    );
    add(wakeEffect);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update movement
    _updateMovement(dt);

    // Apply river current effect
    _applyRiverCurrent(dt);

    // Enforce boundaries
    _enforceBoundaries();

    // Update visual effects
    _updateVisualEffects(dt);
  }

  void _updateMovement(double dt) {
    if (_isMovingToTarget) {
      // Move to target position with smooth acceleration
      final direction = _targetPosition - position;
      final distance = direction.length;

      if (distance > 5.0) {
        final acceleration = direction.normalized() * GameConstants.boatAcceleration;
        _velocity += acceleration * dt;

        // Apply speed boost if active
        final speedMultiplier = _hasSpeedBoost ? GameConstants.speedBoostMultiplier : 1.0;
        final maxSpeed = GameConstants.boatMaxSpeed * speedMultiplier;

        // Limit speed
        if (_velocity.length > maxSpeed) {
          _velocity = _velocity.normalized() * maxSpeed;
        }

        position += _velocity * dt;
      } else {
        // Reached target, start deceleration
        _isMovingToTarget = false;
        _startDeceleration();
      }
    } else if (_movingLeft || _movingRight) {
      // Keyboard input movement
      final direction = _movingLeft ? -1.0 : 1.0;
      final acceleration = direction * GameConstants.boatAcceleration;
      _velocity.x += acceleration * dt;

      // Apply speed boost if active
      final speedMultiplier = _hasSpeedBoost ? GameConstants.speedBoostMultiplier : 1.0;
      final maxSpeed = GameConstants.boatMaxSpeed * speedMultiplier;

      // Limit speed
      _velocity.x = _velocity.x.clamp(-maxSpeed, maxSpeed);

      position.x += _velocity.x * dt;
    } else {
      // Apply deceleration
      _applyDeceleration(dt);
    }
  }

  void _startDeceleration() {
    if (_velocity.length > 0) {
      _velocity = _velocity.normalized() * (_velocity.length * 0.8);
    }
  }

  void _applyDeceleration(double dt) {
    if (_velocity.length > 1.0) {
      final deceleration = _velocity.normalized() * GameConstants.boatDeceleration * dt;
      _velocity -= deceleration;

      if (_velocity.length < 1.0) {
        _velocity.setZero();
      }
    } else {
      _velocity.setZero();
    }

    position += _velocity * dt;
  }

  void _applyRiverCurrent(double dt) {
    // Apply subtle river current effect
    final time = gameRef.worldTime;
    final currentStrength = GameConstants.currentStrength *
        (1.0 + GameConstants.currentVariationAmplitude *
         (GameConstants.currentVariationFrequency * time).sin());

    // Add slight horizontal drift
    position.x += currentStrength * 0.1 * dt * (time * 0.5).sin();
  }

  void _enforceBoundaries() {
    // Keep boat within river boundaries
    position.x = position.x.clamp(
      _leftBound + size.x / 2,
      _rightBound - size.x / 2,
    );

    // Keep boat within vertical bounds
    position.y = position.y.clamp(
      size.y / 2,
      GameConstants.designHeight * GameConstants.gameAreaHeightRatio - size.y / 2,
    );
  }

  void _updateVisualEffects(double dt) {
    // Update shield effect
    if (_hasShield) {
      _shieldOpacity = (_shieldOpacity + dt * 2).clamp(0.0, 1.0);
    } else {
      _shieldOpacity = (_shieldOpacity - dt * 2).clamp(0.0, 1.0);
    }
    shieldSprite.opacity = _shieldOpacity;

    // Update magnet effect
    if (_hasMagnet) {
      _magnetEffect = (_magnetEffect + dt * 2).clamp(0.0, 1.0);
      magnetEffect.opacity = _magnetEffect * 0.3;
      // Pulsing effect
      magnetEffect.scale = Vector2.all(1.0 + 0.2 * (gameRef.worldTime * 3).sin());
    } else {
      _magnetEffect = (_magnetEffect - dt * 2).clamp(0.0, 1.0);
      magnetEffect.opacity = _magnetEffect * 0.3;
    }
  }

  // Input methods
  void moveToPosition(Vector2 targetPosition) {
    _targetPosition = Vector2(
      targetPosition.x.clamp(_leftBound + size.x / 2, _rightBound - size.x / 2),
      targetPosition.y.clamp(size.y / 2, GameConstants.designHeight * GameConstants.gameAreaHeightRatio - size.y / 2),
    );
    _isMovingToTarget = true;
  }

  void startMovingLeft() {
    _movingLeft = true;
    _movingRight = false;
    _isMovingToTarget = false;
  }

  void startMovingRight() {
    _movingRight = true;
    _movingLeft = false;
    _isMovingToTarget = false;
  }

  void stopMoving() {
    _movingLeft = false;
    _movingRight = false;
  }

  // Power-up methods
  void activatePowerUp(PowerUpType powerUpType) {
    switch (powerUpType) {
      case PowerUpType.shield:
        _hasShield = true;
        break;
      case PowerUpType.magnet:
        _hasMagnet = true;
        break;
      case PowerUpType.speedBoost:
        _hasSpeedBoost = true;
        break;
      case PowerUpType.coinMultiplier:
        // Handled by score manager
        break;
    }

    _addPowerUpEffect(powerUpType);
  }

  void deactivatePowerUp(PowerUpType powerUpType) {
    switch (powerUpType) {
      case PowerUpType.shield:
        _hasShield = false;
        break;
      case PowerUpType.magnet:
        _hasMagnet = false;
        break;
      case PowerUpType.speedBoost:
        _hasSpeedBoost = false;
        break;
      case PowerUpType.coinMultiplier:
        // Handled by score manager
        break;
    }
  }

  void _addPowerUpEffect(PowerUpType powerUpType) {
    Color effectColor;
    switch (powerUpType) {
      case PowerUpType.shield:
        effectColor = Colors.cyan;
        break;
      case PowerUpType.magnet:
        effectColor = Colors.purple;
        break;
      case PowerUpType.speedBoost:
        effectColor = Colors.orange;
        break;
      case PowerUpType.coinMultiplier:
        effectColor = Colors.yellow;
        return; // No visual effect for coin multiplier
    }

    // Add glow effect
    add(
      ColorEffect(
        effectColor,
        const Offset(0.2, 0.2),
        EffectController(
          duration: 0.5,
          curve: Curves.easeOut,
        ),
      ),
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    // Handle collisions with obstacles
    if (other is Obstacle) {
      _handleObstacleCollision(other);
    }
  }

  void _handleObstacleCollision(Obstacle obstacle) {
    if (_hasShield) {
      // Shield blocks damage
      _hasShield = false;
      // Play shield break sound
      _playShieldBreakSound();

      // Bounce boat back
      _velocity = -_velocity * 1.5;

      // Visual feedback
      add(
        ColorEffect(
          Colors.red,
          const Offset(0.5, 0.5),
          EffectController(
            duration: 0.3,
            reverseDuration: 0.3,
            curve: Curves.easeInOut,
          ),
        ),
      );
    } else {
      // Take damage
      _takeDamage(obstacle.type);

      // Bounce boat back
      final bounceDirection = (position - obstacle.position).normalized();
      _velocity = bounceDirection * 200.0;

      // Visual feedback
      add(
        ColorEffect(
          Colors.red,
          const Offset(1.0, 1.0),
          EffectController(
            duration: 0.5,
            curve: Curves.easeOut,
          ),
        ),
      );
    }
  }

  void _takeDamage(ObstacleType obstacleType) {
    final gameStateManager = gameRef.findFirst<GameStateManager>();
    gameStateManager?.takeDamage(obstacleType.damage.toInt());

    // Play damage sound
    _playDamageSound();

    // Flash effect
    add(
      OpacityEffect.fadeOut(
        EffectController(
          duration: 0.1,
          repeatCount: 3,
          alternate: true,
        ),
      ),
    );
  }

  void _playShieldBreakSound() {
    // Play shield break sound effect
    // FlameAudio.play('shield_break.mp3');
  }

  void _playDamageSound() {
    // Play damage sound effect
    // FlameAudio.play('damage.mp3');
  }

  // Reset methods
  void reset() {
    position = Vector2(
      GameConstants.designWidth / 2,
      GameConstants.designHeight * GameConstants.gameAreaHeightRatio * 0.8,
    );
    _velocity.setZero();
    _isMovingToTarget = false;
    _movingLeft = false;
    _movingRight = false;
    _hasShield = false;
    _hasMagnet = false;
    _hasSpeedBoost = false;
    _shieldOpacity = 0.0;
    _magnetEffect = 0.0;

    // Reset visual effects
    shieldSprite.opacity = 0.0;
    magnetEffect.opacity = 0.0;
  }

  // Getters
  bool get hasShield => _hasShield;
  bool get hasMagnet => _hasMagnet;
  double get magnetRange => _hasMagnet ? GameConstants.magnetRange : 0.0;
  Vector2 get velocity => _velocity;
}

// Obstacle class for collision detection
class Obstacle extends PositionComponent with CollisionCallbacks {
  final ObstacleType type;

  Obstacle({required this.type});
}

// Placeholder classes for managers that will be implemented later
class GameStateManager extends Component {
  final dynamic ref; // WidgetRef placeholder

  GameStateManager({required this.ref});

  bool get isGameOver => false;
  bool get isPaused => false;
  bool get isPlaying => true;
  double get currentRiverSpeed => 100.0;
  int get currentLives => 3;

  void updateGameSpeed(double dt) {}
  void pauseGame() {}
  void resumeGame() {}
  void resetGame() {}
  void takeDamage(int damage) {}
}

class ScoreManager extends Component {
  final dynamic ref; // WidgetRef placeholder

  ScoreManager({required this.ref});

  int get currentScore => 0;
  void resetScore() {}
}

class ObstacleManager extends Component {
  void reset() {}
}

class CollectibleManager extends Component {
  void reset() {}
}

class GameHUD extends Component {}