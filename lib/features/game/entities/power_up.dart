import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../data/game_constants.dart';
import '../managers/game_state_manager.dart';
import '../managers/score_manager.dart';
import '../models/power_up_type.dart';

class PowerUp extends PositionComponent with CollisionCallbacks, HasGameRef {
  final PowerUpType type;
  late SpriteComponent sprite;
  late ShapeHitbox hitbox;

  PowerUp({
    required this.type,
    required Vector2 position,
  }) : super(position: position);

  @override
  Future<void> onLoad() async {
    // Set size
    size = Vector2(40, 40);

    // Create sprite
    sprite = SpriteComponent()
      ..sprite = await _createPowerUpSprite()
      ..size = size
      ..anchor = Anchor.center;
    add(sprite);

    // Add collision hitbox
    hitbox = CircleHitbox(
      radius: GameConstants.powerUpHitboxRadius,
      anchor: Anchor.center,
    );
    add(hitbox);

    // Add visual effects
    _addVisualEffects();
  }

  Future<Sprite> _createPowerUpSprite() async {
    Color color;
    switch (type) {
      case PowerUpType.shield:
        color = Colors.cyan;
        break;
      case PowerUpType.magnet:
        color = Colors.purple;
        break;
      case PowerUpType.speedBoost:
        color = Colors.orange;
        break;
      case PowerUpType.coinMultiplier:
        color = Colors.yellow;
        break;
    }

    return _createColoredSprite(color);
  }

  Sprite _createColoredSprite(Color color) {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;

    // Draw power-up shape based on type
    switch (type) {
      case PowerUpType.shield:
        _drawShield(canvas, paint);
        break;
      case PowerUpType.magnet:
        _drawMagnet(canvas, paint);
        break;
      case PowerUpType.speedBoost:
        _drawSpeedBoost(canvas, paint);
        break;
      case PowerUpType.coinMultiplier:
        _drawCoinMultiplier(canvas, paint);
        break;
    }

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  void _drawShield(Canvas canvas, Paint paint) {
    // Draw shield shape
    final center = Offset(size.x / 2, size.y / 2);
    final radius = size.x / 2;

    // Outer shield
    canvas.drawCircle(center, radius, paint);

    // Inner shield design
    final innerPaint = Paint()
      ..color = paint.color.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius * 0.7, innerPaint);

    // Shield emblem
    final emblemPaint = Paint()
      ..color = Colors.white.withOpacity(0.8);
    canvas.drawCircle(center, radius * 0.3, emblemPaint);
  }

  void _drawMagnet(Canvas canvas, Paint paint) {
    // Draw magnet shape (U-shaped)
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.x * 0.2, size.y * 0.1, size.x * 0.6, size.y * 0.8),
      Radius.circular(size.x * 0.1),
    );

    // Main magnet body
    canvas.drawRRect(rect, paint);

    // Magnetic field lines
    final fieldPaint = Paint()
      ..color = paint.color.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 1; i <= 3; i++) {
      final offset = size.x * 0.1 * i;
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.x / 2, size.y + offset),
          radius: size.x * 0.4 + offset,
        ),
        0,
        3.14159, // Half circle
        false,
        fieldPaint,
      );
    }
  }

  void _drawSpeedBoost(Canvas canvas, Paint paint) {
    // Draw lightning bolt shape
    final path = Path();
    path.moveTo(size.x * 0.6, size.y * 0.1);
    path.lineTo(size.x * 0.4, size.y * 0.4);
    path.lineTo(size.x * 0.5, size.y * 0.4);
    path.lineTo(size.x * 0.3, size.y * 0.9);
    path.lineTo(size.x * 0.5, size.y * 0.6);
    path.lineTo(size.x * 0.4, size.y * 0.6);
    path.close();

    canvas.drawPath(path, paint);

    // Add glow effect
    final glowPaint = Paint()
      ..color = paint.color.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(path, glowPaint);
  }

  void _drawCoinMultiplier(Canvas canvas, Paint paint) {
    // Draw coin with '2X' symbol
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);

    // Inner circle
    final innerPaint = Paint()
      ..color = Colors.white.withOpacity(0.9);
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 3, innerPaint);

    // '2X' text (simplified as lines)
    final textPaint = Paint()
      ..color = paint.color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Draw '2' (simplified)
    canvas.drawLine(
      Offset(size.x * 0.3, size.y * 0.3),
      Offset(size.x * 0.4, size.y * 0.3),
      textPaint,
    );
    canvas.drawLine(
      Offset(size.x * 0.4, size.y * 0.3),
      Offset(size.x * 0.4, size.y * 0.5),
      textPaint,
    );
    canvas.drawLine(
      Offset(size.x * 0.4, size.y * 0.5),
      Offset(size.x * 0.3, size.y * 0.7),
      textPaint,
    );
    canvas.drawLine(
      Offset(size.x * 0.3, size.y * 0.7),
      Offset(size.x * 0.5, size.y * 0.7),
      textPaint,
    );

    // Draw 'X'
    canvas.drawLine(
      Offset(size.x * 0.6, size.y * 0.3),
      Offset(size.x * 0.7, size.y * 0.7),
      textPaint,
    );
    canvas.drawLine(
      Offset(size.x * 0.7, size.y * 0.3),
      Offset(size.x * 0.6, size.y * 0.7),
      textPaint,
    );
  }

  void _addVisualEffects() {
    // Add floating animation
    add(
      MoveEffect.by(
        Vector2(0, 8),
        EffectController(
          duration: 1.5,
          infinite: true,
          reverseDuration: 1.5,
          curve: Curves.easeInOut,
        ),
      ),
    );

    // Add rotation
    add(
      RotateEffect.by(
        2 * 3.14159, // Full rotation
        EffectController(
          duration: 3.0,
          infinite: true,
        ),
      ),
    );

    // Add pulsing effect
    add(
      ScaleEffect.by(
        Vector2.all(1.3),
        EffectController(
          duration: 1.0,
          infinite: true,
          reverseDuration: 1.0,
          curve: Curves.easeInOut,
        ),
      ),
    );

    // Add glow effect
    _addGlowEffect();
  }

  void _addGlowEffect() {
    Color glowColor;
    switch (type) {
      case PowerUpType.shield:
        glowColor = Colors.cyan.withOpacity(0.4);
        break;
      case PowerUpType.magnet:
        glowColor = Colors.purple.withOpacity(0.4);
        break;
      case PowerUpType.speedBoost:
        glowColor = Colors.orange.withOpacity(0.4);
        break;
      case PowerUpType.coinMultiplier:
        glowColor = Colors.yellow.withOpacity(0.4);
        break;
    }

    final glowComponent = SpriteComponent()
      ..sprite = _createGlowSprite(glowColor)
      ..size = size * 1.5
      ..anchor = Anchor.center;
    add(glowComponent);

    // Animate glow
    glowComponent.add(
      OpacityEffect.effectBy(
        0.3,
        EffectController(
          duration: 1.0,
          infinite: true,
          reverseDuration: 1.0,
        ),
      ),
    );
  }

  Sprite _createGlowSprite(Color color) {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;

    // Draw glow circle
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x / 2,
      paint,
    );

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Move power-up down with river
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      position.y += gameStateManager.currentRiverSpeed * dt;
    }

    // Remove power-up when it goes off screen
    if (position.y > GameConstants.designHeight * GameConstants.gameAreaHeightRatio + size.y) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    // Handle collision with player
    if (other is PlayerBoat) {
      _collectPowerUp();
    }
  }

  void _collectPowerUp() {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    final scoreManager = parent?.children?.whereType<ScoreManager>().firstOrNull;

    if (gameStateManager != null) {
      // Activate power-up
      gameStateManager.activatePowerUp(type);

      // Add power-up to player
      final player = parent?.children?.whereType<PlayerBoat>().firstOrNull;
      player?.activatePowerUp(type);
    }

    if (scoreManager != null) {
      scoreManager.addPowerUpBonus(type);
    }

    // Play collection sound
    _playCollectionSound();

    // Add collection effect
    _addCollectionEffect();

    // Remove power-up
    removeFromParent();
  }

  void _playCollectionSound() {
    // Play power-up collection sound effect
    // FlameAudio.play('powerup_collect.mp3');
  }

  void _addCollectionEffect() {
    // Create particle effect for collection
    Color particleColor;
    switch (type) {
      case PowerUpType.shield:
        particleColor = Colors.cyan;
        break;
      case PowerUpType.magnet:
        particleColor = Colors.purple;
        break;
      case PowerUpType.speedBoost:
        particleColor = Colors.orange;
        break;
      case PowerUpType.coinMultiplier:
        particleColor = Colors.yellow;
        break;
    }

    final particleSystem = ParticleSystemComponent(
      particle: CircleParticle(
        radius: 4.0,
        paint: Paint()..color = particleColor,
        lifespan: 0.8,
      ),
      position: position,
    );

    parent?.add(particleSystem);

    // Add power-up name popup
    _addPowerUpPopup();
  }

  void _addPowerUpPopup() {
    // Create power-up name text
    final powerUpText = TextComponent(
      text: type.name,
      position: position + Vector2(0, -30),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: TextStyle(
          color: _getTypeColor(),
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    // Add floating animation to text
    powerUpText.add(
      MoveEffect.by(
        Vector2(0, -40),
        EffectController(
          duration: 1.5,
          onComplete: () => powerUpText.removeFromParent(),
        ),
      ),
    );

    // Add fade effect
    powerUpText.add(
      OpacityEffect.fadeOut(
        EffectController(
          duration: 1.5,
        ),
      ),
    );

    parent?.add(powerUpText);
  }

  Color _getTypeColor() {
    switch (type) {
      case PowerUpType.shield:
        return Colors.cyan;
      case PowerUpType.magnet:
        return Colors.purple;
      case PowerUpType.speedBoost:
        return Colors.orange;
      case PowerUpType.coinMultiplier:
        return Colors.yellow;
    }
  }

  // Check if power-up is off screen
  bool get isOffScreen =>
      position.y > GameConstants.designHeight * GameConstants.gameAreaHeightRatio + size.y;
}

// Placeholder classes for managers and player
class GameStateManager extends Component {
  double get currentRiverSpeed => 100.0;
  void activatePowerUp(PowerUpType type) {}
}

class ScoreManager extends Component {
  void addPowerUpBonus(PowerUpType type) {}
}

class PlayerBoat extends Component {
  void activatePowerUp(PowerUpType type) {}
}