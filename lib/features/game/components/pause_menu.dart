import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../data/game_constants.dart';
import '../data/river_game.dart';

class PauseMenu extends PositionComponent with HasGameRef {
  late RectangleComponent _backgroundPanel;
  late TextComponent _titleText;
  late List<SpriteComponent> _menuButtons;
  late TextComponent _resumeText;
  late TextComponent _restartText;
  late TextComponent _quitText;
  late TextComponent _settingsText;

  bool _isVisible = false;

  PauseMenu() : super(position: Vector2.zero());

  bool get isVisible => _isVisible;

  @override
  Future<void> onLoad() async {
    // Create semi-transparent overlay
    await _createOverlay();
    await _createMenuPanel();
    await _createMenuButtons();

    // Initially hidden
    opacity = 0.0;
    visible = false;
  }

  Future<void> _createOverlay() async {
    // Full-screen semi-transparent overlay
    final overlay = RectangleComponent(
      size: Vector2(GameConstants.designWidth, GameConstants.designHeight),
      paint: Paint()..color = Colors.black.withOpacity(0.7),
    );
    add(overlay);
  }

  Future<void> _createMenuPanel() async {
    const panelWidth = 300.0;
    const panelHeight = 400.0;
    const panelX = (GameConstants.designWidth - panelWidth) / 2;
    const panelY = (GameConstants.designHeight - panelHeight) / 2;

    // Background panel
    _backgroundPanel = RectangleComponent(
      size: Vector2(panelWidth, panelHeight),
      position: Vector2(panelX, panelY),
      paint: Paint()
        ..color = Colors.blueGrey.shade800.withOpacity(0.95),
    );
    add(_backgroundPanel);

    // Add border
    final border = RectangleComponent(
      size: Vector2(panelWidth, panelHeight),
      position: Vector2(panelX, panelY),
      paint: Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    add(border);

    // Title
    _titleText = TextComponent(
      text: 'PAUSED',
      position: Vector2(GameConstants.designWidth / 2, panelY + 50),
      anchor: Anchor.topCenter,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(2, 2),
              blurRadius: 4,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
    add(_titleText);
  }

  Future<void> _createMenuButtons() async {
    const buttonWidth = 200.0;
    const buttonHeight = 50.0;
    const buttonSpacing = 20.0;
    const startX = (GameConstants.designWidth - buttonWidth) / 2;
    const startY = 250.0;

    _menuButtons = [];

    // Resume button
    final resumeButton = await _createMenuButton(
      'RESUME',
      Vector2(startX, startY),
      Vector2(buttonWidth, buttonHeight),
      Colors.green,
      () => resumeGame(),
    );
    _menuButtons.add(resumeButton);

    // Restart button
    final restartButton = await _createMenuButton(
      'RESTART',
      Vector2(startX, startY + buttonHeight + buttonSpacing),
      Vector2(buttonWidth, buttonHeight),
      Colors.orange,
      () => restartGame(),
    );
    _menuButtons.add(restartButton);

    // Settings button
    final settingsButton = await _createMenuButton(
      'SETTINGS',
      Vector2(startX, startY + (buttonHeight + buttonSpacing) * 2),
      Vector2(buttonWidth, buttonHeight),
      Colors.blue,
      () => openSettings(),
    );
    _menuButtons.add(settingsButton);

    // Quit button
    final quitButton = await _createMenuButton(
      'QUIT',
      Vector2(startX, startY + (buttonHeight + buttonSpacing) * 3),
      Vector2(buttonWidth, buttonHeight),
      Colors.red,
      () => quitGame(),
    );
    _menuButtons.add(quitButton);
  }

  Future<SpriteComponent> _createMenuButton(
    String text,
    Vector2 position,
    Vector2 size,
    Color color,
    VoidCallback onTap,
  ) async {
    // Button background
    final buttonBackground = SpriteComponent()
      ..sprite = await _createButtonSprite(color)
      ..size = size
      ..position = position
      ..anchor = Anchor.topLeft;

    // Button text
    final buttonText = TextComponent(
      text: text,
      position: Vector2(size.x / 2, size.y / 2),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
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

    buttonBackground.add(buttonText);

    // Add hover effect (would need tap callbacks in real implementation)
    _addButtonEffects(buttonBackground, color, onTap);

    return buttonBackground;
  }

  Future<Sprite> _createButtonSprite(Color color) async {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);

    // Draw button background
    final paint = Paint()..color = color;
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 200, 50),
      const Radius.circular(10),
    );
    canvas.drawRRect(rect, paint);

    // Add highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.3);
    final highlightRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 200, 25),
      const Radius.circular(10),
    );
    canvas.drawRRect(highlightRect, highlightPaint);

    final picture = pictureRecorder.endRecording();
    return Sprite(picture);
  }

  void _addButtonEffects(SpriteComponent button, Color color, VoidCallback onTap) {
    // Add hover effect (would need actual input handling)
    button.add(
      ScaleEffect.by(
        Vector2.all(1.05),
        EffectController(
          duration: 0.2,
          reverseDuration: 0.2,
          infinite: true,
          curve: Curves.easeInOut,
        ),
      ),
    );
  }

  void show() {
    if (!_isVisible) {
      _isVisible = true;
      visible = true;

      // Fade in animation
      add(
        OpacityEffect.fadeIn(
          EffectController(
            duration: 0.3,
            curve: Curves.easeInOut,
          ),
        ),
      );

      // Scale animation for panel
      _backgroundPanel.scale = Vector2.all(0.8);
      _backgroundPanel.add(
        ScaleEffect.to(
          Vector2.all(1.0),
          EffectController(
            duration: 0.3,
            curve: Curves.elasticOut,
          ),
        ),
      );

      // Pause the game
      final riverGame = parent?.findFirstChild<RiverGame>();
      riverGame?.pauseGame();
    }
  }

  void hide() {
    if (_isVisible) {
      _isVisible = false;

      // Fade out animation
      add(
        OpacityEffect.fadeOut(
          EffectController(
            duration: 0.2,
            onComplete: () {
              visible = false;
            },
          ),
        ),
      );

      // Resume the game
      final riverGame = parent?.findFirstChild<RiverGame>();
      riverGame?.resumeGame();
    }
  }

  void resumeGame() {
    hide();
  }

  void restartGame() {
    final riverGame = parent?.findFirstChild<RiverGame>();
    riverGame?.restartGame();
    hide();
  }

  void openSettings() {
    // Settings functionality would be implemented here
    // For now, just hide the menu
    print('Settings clicked - not implemented yet');
  }

  void quitGame() {
    // Return to main menu
    final riverGame = parent?.findFirstChild<RiverGame>();
    riverGame?.gameStateManager.gameOver();
    hide();
  }

  @override
  bool onTapDown(TapDownInfo info) {
    // Check if tap is on any button
    final tapPosition = info.eventPosition.game;

    for (int i = 0; i < _menuButtons.length; i++) {
      final button = _menuButtons[i];
      final buttonRect = button.toRect();

      if (buttonRect.contains(tapPosition.toOffset())) {
        _handleButtonPress(i);
        return true;
      }
    }

    return false;
  }

  void _handleButtonPress(int buttonIndex) {
    switch (buttonIndex) {
      case 0: // Resume
        resumeGame();
        break;
      case 1: // Restart
        restartGame();
        break;
      case 2: // Settings
        openSettings();
        break;
      case 3: // Quit
        quitGame();
        break;
    }
  }
}