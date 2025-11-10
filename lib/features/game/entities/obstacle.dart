import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../data/game_constants.dart';
import '../models/obstacle_type.dart';

class Obstacle extends PositionComponent
    with CollisionCallbacks, HasGameRef {
  final ObstacleType type;
  late SpriteComponent sprite;
  late ShapeHitbox hitbox;
  Vector2 _velocity = Vector2.zero();

  Obstacle({
    required this.type,
    required Vector2 position,
  }) : super(position: position);

  @override
  Future<void> onLoad() async {
    // Set size based on obstacle type
    size = Vector2.all(type.size);

    // Create sprite
    sprite = SpriteComponent()
      ..sprite = await _createObstacleSprite()
      ..size = size
      ..anchor = Anchor.center;
    add(sprite);

    // Add collision hitbox
    hitbox = CircleHitbox(
      radius: GameConstants.obstacleHitboxRadius,
      anchor: Anchor.center,
    );
    add(hitbox);

    // Set initial velocity for moving obstacles
    if (type.isMoving) {
      _velocity.x = type.speed * (position.x > GameConstants.designWidth / 2 ? -1 : 1);
    }

    // Add visual effects based on type
    _addTypeSpecificEffects();
  }

  Future<Sprite> _createObstacleSprite() async {
    Color color;
    switch (type) {
      case ObstacleType.rock:
        color = Colors.grey.shade700;
        break;
      case ObstacleType.log:
        color = Colors.brown.shade600;
        break;
      case ObstacleType.whirlpool:
        color = Colors.blue.shade800;
        break;
    }

    // Create placeholder sprite
    return _createColoredSprite(color);
  }

  Sprite _createColoredSprite(Color color) {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;

    switch (type) {
      case ObstacleType.rock:
        // Draw rock shape
        canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);
        break;
      case ObstacleType.log:
        // Draw log shape
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, size.x, size.y),
            Radius.circular(size.y / 4),
          ),
          paint,
        );
        break;
      case ObstacleType.whirlpool:
        // Draw whirlpool shape
        canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);
        // Add spiral effect
        final spiralPaint = Paint()
          ..color = color.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 3, spiralPaint);
        break;
    }

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  void _addTypeSpecificEffects() {
    switch (type) {
      case ObstacleType.whirlpool:
        // Add rotation effect for whirlpool
        add(
          RotateEffect.by(
            2 * 3.14159, // Full rotation
            EffectController(
              duration: 2.0,
              infinite: true,
            ),
          ),
        );
        // Add pulsing effect
        add(
          ScaleEffect.by(
            Vector2.all(1.2),
            EffectController(
              duration: 1.0,
              infinite: true,
              reverseDuration: 1.0,
            ),
          ),
        );
        break;
      case ObstacleType.log:
        // Add slight bobbing effect for logs
        add(
          MoveEffect.by(
            Vector2(0, 5),
            EffectController(
              duration: 1.5,
              infinite: true,
              reverseDuration: 1.5,
              curve: Curves.easeInOut,
            ),
          ),
        );
        break;
      case ObstacleType.rock:
        // Rocks are static, no effects
        break;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update position for moving obstacles
    if (type.isMoving) {
      position += _velocity * dt;

      // Bounce off river banks
      if (position.x <= GameConstants.riverBankWidth + size.x / 2 ||
          position.x >= GameConstants.designWidth - GameConstants.riverBankWidth - size.x / 2) {
        _velocity.x *= -1;
      }
    }

    // Move obstacle down with river
    position.y += gameRef.findFirst<RiverGame>()?.currentRiverSpeed ?? 100.0 * dt;

    // Remove obstacle when it goes off screen
    if (position.y > GameConstants.designHeight * GameConstants.gameAreaHeightRatio + size.y) {
      removeFromParent();
    }
  }

  // Check if obstacle is off screen
  bool get isOffScreen =>
      position.y > GameConstants.designHeight * GameConstants.gameAreaHeightRatio + size.y;
}

// This will be replaced by the actual RiverGame class
// from '../data/river_game.dart' to avoid circular imports