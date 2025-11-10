import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../data/game_constants.dart';
import '../managers/game_state_manager.dart';
import '../managers/score_manager.dart';

class GameHUD extends PositionComponent with HasGameRef {
  late TextComponent _scoreText;
  late TextComponent _coinsText;
  late List<SpriteComponent> _lifeIcons;
  late TextComponent _levelText;
  late TextComponent _speedText;
  late PositionComponent _powerUpBar;
  late List<SpriteComponent> _powerUpIcons;

  @override
  Future<void> onLoad() async {
    // Position HUD at top of game area
    position = Vector2(0, 20);
    size = Vector2(GameConstants.designWidth, 100);

    await _createScoreDisplay();
    await _createLivesDisplay();
    await _createLevelDisplay();
    await _createSpeedDisplay();
    await _createPowerUpBar();
  }

  Future<void> _createScoreDisplay() async {
    // Score display
    _scoreText = TextComponent(
      text: 'Score: 0',
      position: Vector2(20, 0),
      anchor: Anchor.topLeft,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(1, 1),
              blurRadius: 2,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
    add(_scoreText);

    // Coins display
    _coinsText = TextComponent(
      text: 'Coins: 0',
      position: Vector2(20, 30),
      anchor: Anchor.topLeft,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.yellow,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(1, 1),
              blurRadius: 2,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
    add(_coinsText);
  }

  Future<void> _createLivesDisplay() async {
    _lifeIcons = [];
    const lifeIconSize = 25.0;
    const spacing = 30.0;
    final startX = GameConstants.designWidth - (GameConstants.maxLives * spacing) - 20;

    for (int i = 0; i < GameConstants.maxLives; i++) {
      final lifeIcon = SpriteComponent()
        ..sprite = await _createLifeIconSprite(true)
        ..size = Vector2(lifeIconSize, lifeIconSize)
        ..position = Vector2(startX + (i * spacing), 0)
        ..anchor = Anchor.topLeft;

      _lifeIcons.add(lifeIcon);
      add(lifeIcon);
    }
  }

  Future<void> _createLevelDisplay() async {
    _levelText = TextComponent(
      text: 'Level 1',
      position: Vector2(GameConstants.designWidth / 2, 0),
      anchor: Anchor.topCenter,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(1, 1),
              blurRadius: 2,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
    add(_levelText);
  }

  Future<void> _createSpeedDisplay() async {
    _speedText = TextComponent(
      text: 'Speed: 1.0x',
      position: Vector2(GameConstants.designWidth / 2, 25),
      anchor: Anchor.topCenter,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.cyan,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(1, 1),
              blurRadius: 2,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
    add(_speedText);
  }

  Future<void> _createPowerUpBar() async {
    _powerUpBar = PositionComponent()
      ..position = Vector2(20, 60)
      ..size = Vector2(GameConstants.designWidth - 40, 30);
    add(_powerUpBar);

    _powerUpIcons = [];
  }

  Future<Sprite> _createLifeIconSprite(bool isActive) async {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()
      ..color = isActive ? Colors.red : Colors.grey;

    // Draw heart shape
    final path = Path();
    const size = 25.0;
    final centerX = size / 2;
    final centerY = size / 2;

    // Heart shape path
    path.moveTo(centerX, centerY + size * 0.2);
    path.cubicTo(
      centerX - size * 0.4, centerY - size * 0.1,
      centerX - size * 0.4, centerY - size * 0.4,
      centerX, centerY - size * 0.2,
    );
    path.cubicTo(
      centerX + size * 0.4, centerY - size * 0.4,
      centerX + size * 0.4, centerY - size * 0.1,
      centerX, centerY + size * 0.2,
    );
    path.close();

    canvas.drawPath(path, paint);

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  Future<Sprite> _createPowerUpIcon(String powerUpType) async {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint();

    switch (powerUpType) {
      case 'shield':
        paint.color = Colors.cyan;
        canvas.drawCircle(const Offset(15, 15), 12, paint);
        break;
      case 'magnet':
        paint.color = Colors.purple;
        canvas.drawRect(const Rect.fromLTWH(5, 10, 20, 10), paint);
        break;
      case 'speed':
        paint.color = Colors.orange;
        final path = Path();
        path.moveTo(15, 5);
        path.lineTo(10, 15);
        path.lineTo(15, 15);
        path.lineTo(10, 25);
        path.lineTo(20, 15);
        path.lineTo(15, 15);
        path.lineTo(20, 5);
        path.close();
        canvas.drawPath(path, paint);
        break;
      case 'multiplier':
        paint.color = Colors.yellow;
        canvas.drawCircle(const Offset(15, 15), 12, paint);
        break;
    }

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _updateHUD();
  }

  void _updateHUD() {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    final scoreManager = parent?.children?.whereType<ScoreManager>().firstOrNull;

    if (gameStateManager != null && scoreManager != null) {
      // Update score
      _scoreText.text = 'Score: ${scoreManager.currentScore}';

      // Update coins
      _coinsText.text = 'Coins: ${gameStateManager.currentCoins}';

      // Update lives
      _updateLivesDisplay(gameStateManager.currentLives);

      // Update level
      _levelText.text = 'Level ${gameStateManager.gameState.level}';

      // Update speed
      final speedMultiplier = gameStateManager.gameState.riverSpeed / GameConstants.initialRiverSpeed;
      _speedText.text = 'Speed: ${speedMultiplier.toStringAsFixed(1)}x';

      // Update power-up bar
      _updatePowerUpBar(gameStateManager.gameState);
    }
  }

  void _updateLivesDisplay(int currentLives) {
    for (int i = 0; i < _lifeIcons.length; i++) {
      final isAlive = i < currentLives;
      _lifeIcons[i].sprite = _createLifeIconSprite(isAlive);
    }
  }

  void _updatePowerUpBar(gameState) {
    // Clear existing power-up icons
    for (final icon in _powerUpIcons) {
      icon.removeFromParent();
    }
    _powerUpIcons.clear();

    // Add active power-up icons
    const iconSize = 25.0;
    const spacing = 35.0;
    var xOffset = 0.0;

    for (final powerUp in gameState.activePowerUps) {
      final icon = SpriteComponent()
        ..sprite = _createPowerUpIcon(powerUp.name.toLowerCase())
        ..size = Vector2(iconSize, iconSize)
        ..position = Vector2(xOffset, 0)
        ..anchor = Anchor.topLeft;

      _powerUpBar.add(icon);
      _powerUpIcons.add(icon);
      xOffset += spacing;
    }
  }

  // Animation methods for visual feedback
  void animateScoreIncrease(int points) {
    _scoreText.add(
      ScaleEffect.by(
        Vector2.all(1.2),
        EffectController(
          duration: 0.2,
          reverseDuration: 0.2,
          curve: Curves.easeOut,
        ),
      ),
    );
  }

  void animateCoinCollection(int coins) {
    _coinsText.add(
      ScaleEffect.by(
        Vector2.all(1.3),
        EffectController(
          duration: 0.3,
          reverseDuration: 0.3,
          curve: Curves.elasticOut,
        ),
      ),
    );
  }

  void animateLifeLoss() {
    for (int i = 0; i < _lifeIcons.length; i++) {
      if (i >= _getCurrentLives()) {
        _lifeIcons[i].add(
          ShakeEffect(
            Vector2(5, 0),
            EffectController(
              duration: 0.5,
              repeatCount: 2,
            ),
          ),
        );
      }
    }
  }

  int _getCurrentLives() {
    final gameStateManager = parent?.children?.whereType<GameStateManager>().firstOrNull;
    return gameStateManager?.currentLives ?? GameConstants.maxLives;
  }

  void showLevelUpAnimation() {
    _levelText.add(
      ScaleEffect.by(
        Vector2.all(1.5),
        EffectController(
          duration: 0.5,
          reverseDuration: 0.5,
          curve: Curves.elasticOut,
        ),
      ),
    );

    _levelText.add(
      ColorEffect(
        Colors.yellow,
        const Offset(1.0, 1.0),
        EffectController(
          duration: 1.0,
          reverseDuration: 1.0,
        ),
      ),
    );
  }

  void reset() {
    // Reset all HUD elements to initial state
    _scoreText.text = 'Score: 0';
    _coinsText.text = 'Coins: 0';
    _levelText.text = 'Level 1';
    _speedText.text = 'Speed: 1.0x';

    // Reset lives
    for (int i = 0; i < _lifeIcons.length; i++) {
      _lifeIcons[i].sprite = _createLifeIconSprite(true);
    }

    // Clear power-up bar
    for (final icon in _powerUpIcons) {
      icon.removeFromParent();
    }
    _powerUpIcons.clear();
  }
}

// Placeholder for GameStateManager and ScoreManager
class GameStateManager extends Component {
  int get currentLives => GameConstants.maxLives;
  int get currentCoins => 0;
  GameState get gameState => const GameState();
}

class ScoreManager extends Component {
  int get currentScore => 0;
}

class GameState {
  final int level = 1;
  final List activePowerUps = [];
}