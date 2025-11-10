import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../data/game_constants.dart';
import '../managers/score_manager.dart';
import '../managers/game_state_manager.dart';

class Coin extends PositionComponent with CollisionCallbacks, HasGameRef {
  late SpriteComponent sprite;
  late ShapeHitbox hitbox;
  int _value = GameConstants.coinValue;

  Coin({required Vector2 position, int value = GameConstants.coinValue}) : super(position: position) {
    _value = value;
  }

  int get value => _value;

  set value(int newValue) {
    _value = newValue;
    // Update sprite based on value
    _updateSprite();
  }

  @override
  Future<void> onLoad() async {
    // Set size
    size = Vector2(30, 30);

    // Create sprite
    sprite = SpriteComponent()
      ..sprite = await _createCoinSprite()
      ..size = size
      ..anchor = Anchor.center;
    add(sprite);

    // Add collision hitbox
    hitbox = CircleHitbox(
      radius: GameConstants.coinHitboxRadius,
      anchor: Anchor.center,
    );
    add(hitbox);

    // Add visual effects
    _addVisualEffects();
  }

  Future<Sprite> _createCoinSprite() async {
    Color color;
    if (_value >= GameConstants.gemValue) {
      color = Colors.purple; // Gem
    } else if (_value > GameConstants.coinValue) {
      color = Colors.gold; // Gold coin
    } else {
      color = Colors.yellow.shade600; // Regular coin
    }

    return _createColoredSprite(color);
  }

  Sprite _createColoredSprite(Color color) {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;

    // Draw coin shape
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);

    // Add inner circle for depth
    final innerPaint = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 3, innerPaint);

    // Add shine effect
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.6);
    canvas.drawCircle(
      Offset(size.x / 2 - size.x / 4, size.y / 2 - size.y / 4),
      size.x / 6,
      shinePaint,
    );

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  void _updateSprite() {
    // Update sprite appearance based on value
    sprite.sprite = _createCoinSprite();
  }

  void _addVisualEffects() {
    // Add floating animation
    add(
      MoveEffect.by(
        Vector2(0, 5),
        EffectController(
          duration: 1.0,
          infinite: true,
          reverseDuration: 1.0,
          curve: Curves.easeInOut,
        ),
      ),
    );

    // Add rotation for gems
    if (_value >= GameConstants.gemValue) {
      add(
        RotateEffect.by(
          2 * 3.14159, // Full rotation
          EffectController(
            duration: 2.0,
            infinite: true,
          ),
        ),
      );
    }

    // Add pulsing effect
    add(
      ScaleEffect.by(
        Vector2.all(1.2),
        EffectController(
          duration: 0.8,
          infinite: true,
          reverseDuration: 0.8,
          curve: Curves.easeInOut,
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Move coin down with river
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    if (gameStateManager != null) {
      position.y += gameStateManager.currentRiverSpeed * dt;
    }

    // Check for magnet effect from player
    _checkMagnetEffect(dt);

    // Remove coin when it goes off screen
    if (position.y > GameConstants.designHeight * GameConstants.gameAreaHeightRatio + size.y) {
      removeFromParent();
    }
  }

  void _checkMagnetEffect(double dt) {
    final player = parent?.children?.whereType<PlayerBoat>().firstOrNull;
    if (player != null && player.hasMagnet) {
      final distance = (player.position - position).length;

      if (distance <= player.magnetRange) {
        // Apply magnetic force
        final direction = (player.position - position).normalized();
        final magnetForce = 200.0 * (1.0 - distance / player.magnetRange); // Stronger when closer
        position += direction * magnetForce * dt;
      }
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
      _collectCoin();
    }
  }

  void _collectCoin() {
    final scoreManager = parent?.children?.whereType<ScoreManager>().firstOrNull;
    if (scoreManager != null) {
      scoreManager.addCoin(_value);
    }

    // Play collection sound
    _playCollectionSound();

    // Add collection effect
    _addCollectionEffect();

    // Remove coin
    removeFromParent();
  }

  void _playCollectionSound() {
    // Play coin collection sound effect
    // FlameAudio.play('coin_collect.mp3');
  }

  void _addCollectionEffect() {
    // Create particle effect for collection
    final particleSystem = ParticleSystemComponent(
      particle: CircleParticle(
        radius: 3.0,
        paint: Paint()..color = Colors.yellow,
        lifespan: 0.5,
      ),
      position: position,
    );

    // Add to game world (parent of this component)
    parent?.add(particleSystem);

    // Add score popup
    _addScorePopup();
  }

  void _addScorePopup() {
    // Create score popup text
    final scoreText = TextComponent(
      text: '+$_value',
      position: position + Vector2(0, -20),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.yellow,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    // Add floating animation to score text
    scoreText.add(
      MoveEffect.by(
        Vector2(0, -30),
        EffectController(
          duration: 1.0,
          onComplete: () => scoreText.removeFromParent(),
        ),
      ),
    );

    // Add fade effect
    scoreText.add(
      OpacityEffect.fadeOut(
        EffectController(
          duration: 1.0,
        ),
      ),
    );

    parent?.add(scoreText);
  }

  // Check if coin is off screen
  bool get isOffScreen =>
      position.y > GameConstants.designHeight * GameConstants.gameAreaHeightRatio + size.y;
}

// Placeholder classes for managers
class ScoreManager extends Component {
  void addCoin(int value) {}
}

class GameStateManager extends Component {
  double get currentRiverSpeed => 100.0;
}

class PlayerBoat extends Component {
  bool get hasMagnet => false;
  double get magnetRange => 0.0;
  Vector2 get position => Vector2.zero();
}