import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../data/game_constants.dart';

class RiverBackground extends PositionComponent with HasGameRef {
  late List<SpriteComponent> backgroundLayers;
  late List<SpriteComponent> riverLayers;
  late ParallaxComponent parallaxComponent;

  @override
  Future<void> onLoad() async {
    // Create parallax background with multiple layers
    await _createParallaxBackground();
    await _createRiverLayers();
  }

  Future<void> _createParallaxBackground() async {
    // Background layers (from furthest to closest)
    final layers = [
      _createBackgroundLayer(
        color: Colors.lightBlue.shade100,
        speed: GameConstants.parallaxSpeeds[0],
        size: Vector2(GameConstants.designWidth, GameConstants.designHeight * 0.3),
      ),
      _createBackgroundLayer(
        color: Colors.green.shade300,
        speed: GameConstants.parallaxSpeeds[1],
        size: Vector2(GameConstants.designWidth, GameConstants.designHeight * 0.4),
      ),
      _createBackgroundLayer(
        color: Colors.green.shade500,
        speed: GameConstants.parallaxSpeeds[2],
        size: Vector2(GameConstants.designWidth, GameConstants.designHeight * 0.5),
      ),
    ];

    backgroundLayers = layers;
    for (final layer in layers) {
      add(layer);
    }
  }

  SpriteComponent _createBackgroundLayer({
    required Color color,
    required double speed,
    required Vector2 size,
  }) {
    final layer = SpriteComponent()
      ..sprite = _createPlaceholderSprite(color, size)
      ..size = size
      ..position = Vector2(0, 0)
      ..anchor = Anchor.topLeft;

    // Add auto-scrolling behavior
    layer.add(
      MoveEffect.by(
        Vector2(0, size.y),
        EffectController(
          duration: size.y / (GameConstants.initialRiverSpeed * speed),
          infinite: true,
        ),
      ),
    );

    return layer;
  }

  Future<void> _createRiverLayers() async {
    // Create river water effect with multiple scrolling layers
    riverLayers = [
      _createRiverLayer(
        color: Colors.blue.shade400,
        opacity: 0.6,
        speed: 1.0,
        waveOffset: 0,
      ),
      _createRiverLayer(
        color: Colors.blue.shade500,
        opacity: 0.8,
        speed: 1.2,
        waveOffset: 20,
      ),
      _createRiverLayer(
        color: Colors.blue.shade600,
        opacity: 0.4,
        speed: 0.8,
        waveOffset: 40,
      ),
    ];

    for (final layer in riverLayers) {
      add(layer);
    }

    // Create river banks
    await _createRiverBanks();
  }

  SpriteComponent _createRiverLayer({
    required Color color,
    required double opacity,
    required double speed,
    required double waveOffset,
  }) {
    final layer = SpriteComponent()
      ..sprite = _createWaterSprite(color)
      ..size = Vector2(
        GameConstants.riverWidth,
        GameConstants.designHeight * GameConstants.gameAreaHeightRatio,
      )
      ..position = Vector2(
        GameConstants.riverBankWidth,
        0,
      )
      ..opacity = opacity
      ..anchor = Anchor.topLeft;

    // Add wave animation
    layer.add(
      MoveEffect.by(
        Vector2(waveOffset, GameConstants.designHeight * GameConstants.gameAreaHeightRatio),
        EffectController(
          duration: GameConstants.designHeight * GameConstants.gameAreaHeightRatio /
              (GameConstants.initialRiverSpeed * speed),
          infinite: true,
          curve: Curves.linear,
        ),
      ),
    );

    return layer;
  }

  Future<void> _createRiverBanks() async {
    // Left river bank
    final leftBank = SpriteComponent()
      ..sprite = _createBankSprite(Colors.brown.shade600)
      ..size = Vector2(
        GameConstants.riverBankWidth,
        GameConstants.designHeight * GameConstants.gameAreaHeightRatio,
      )
      ..position = Vector2(0, 0)
      ..anchor = Anchor.topLeft;
    add(leftBank);

    // Right river bank
    final rightBank = SpriteComponent()
      ..sprite = _createBankSprite(Colors.brown.shade600)
      ..size = Vector2(
        GameConstants.riverBankWidth,
        GameConstants.designHeight * GameConstants.gameAreaHeightRatio,
      )
      ..position = Vector2(
        GameConstants.designWidth - GameConstants.riverBankWidth,
        0,
      )
      ..anchor = Anchor.topLeft;
    add(rightBank);

    // Add bank scrolling
    for (final bank in [leftBank, rightBank]) {
      bank.add(
        MoveEffect.by(
          Vector2(0, GameConstants.designHeight * GameConstants.gameAreaHeightRatio),
          EffectController(
            duration: GameConstants.designHeight * GameConstants.gameAreaHeightRatio /
                GameConstants.initialRiverSpeed,
            infinite: true,
          ),
        ),
      );
    }
  }

  Sprite _createPlaceholderSprite(Color color, Vector2 size) {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;

    // Create gradient effect
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        color,
        color.withOpacity(0.8),
        color.withOpacity(0.6),
      ],
    );

    final shader = gradient.createShader(
      Rect.fromLTWH(0, 0, size.x, size.y),
    );
    paint.shader = shader;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);
    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  Sprite _createWaterSprite(Color color) {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;

    // Create water wave effect
    final path = Path();
    const waveHeight = 10.0;
    const waveFrequency = 0.05;

    for (double x = 0; x <= GameConstants.riverWidth; x++) {
      final y = (x * waveFrequency).sin() * waveHeight;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Complete the water shape
    path.lineTo(GameConstants.riverWidth, 20);
    path.lineTo(0, 20);
    path.close();

    canvas.drawPath(path, paint);

    // Add some texture lines
    final linePaint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 1;

    for (double x = 0; x < GameConstants.riverWidth; x += 20) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + 10, 20),
        linePaint,
      );
    }

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  Sprite _createBankSprite(Color color) {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;

    // Draw bank with texture
    canvas.drawRect(
      Rect.fromLTWH(0, 0, GameConstants.riverBankWidth, GameConstants.designHeight * GameConstants.gameAreaHeightRatio),
      paint,
    );

    // Add some texture lines for grass/rocks
    final texturePaint = Paint()
      ..color = color.withOpacity(0.7)
      ..strokeWidth = 2;

    for (double y = 0; y < GameConstants.designHeight * GameConstants.gameAreaHeightRatio; y += 15) {
      for (double x = 5; x < GameConstants.riverBankWidth; x += 10) {
        canvas.drawCircle(Offset(x, y), 2, texturePaint);
      }
    }

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update scrolling speed based on game speed
    final currentSpeed = gameRef.findFirst<RiverGame>()?.currentRiverSpeed ?? GameConstants.initialRiverSpeed;

    // Adjust scrolling speed for all layers
    _updateLayerSpeeds(currentSpeed);
  }

  void _updateLayerSpeeds(double currentSpeed) {
    // Update parallax background layers
    for (int i = 0; i < backgroundLayers.length; i++) {
      final layer = backgroundLayers[i];
      final speed = currentSpeed * GameConstants.parallaxSpeeds[i];

      // This would be implemented with proper parallax component
      // For now, the layers use MoveEffect which can't be easily updated
      // In a full implementation, we'd use a custom parallax system
    }

    // Update river layers
    for (final layer in riverLayers) {
      // Similar limitation with MoveEffect
      // Full implementation would use custom scrolling logic
    }
  }

  // Method to reset background when game restarts
  void reset() {
    // Reset all layer positions
    for (final layer in backgroundLayers) {
      layer.position = Vector2(0, 0);
    }

    for (final layer in riverLayers) {
      layer.position = Vector2(
        GameConstants.riverBankWidth,
        0,
      );
    }
  }
}

// Temporary placeholder for RiverGame to avoid circular import
class RiverGame {
  double get currentRiverSpeed => GameConstants.initialRiverSpeed;
}