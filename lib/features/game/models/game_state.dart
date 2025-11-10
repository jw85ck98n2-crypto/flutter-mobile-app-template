import 'package:freezed_annotation/freezed_annotation.dart';
import 'power_up_type.dart';

part 'game_state.freezed.dart';
part 'game_state.g.dart';

@freezed
class GameState with _$GameState {
  const factory GameState({
    @Default(0) int score,
    @Default(3) int lives,
    @Default(0) int coins,
    @Default(0) int distance,
    @Default(GameStatus.menu) GameStatus status,
    @Default(0) double highScore,
    @Default(1) double speedMultiplier,
    @Default(1) int coinMultiplier,
    @Default(false) bool hasShield,
    @Default(false) bool hasMagnet,
    @Default(false) bool hasSpeedBoost,
    @Default(Duration.zero) Duration shieldRemaining,
    @Default(Duration.zero) Duration magnetRemaining,
    @Default(Duration.zero) Duration speedBoostRemaining,
    @Default(Duration.zero) Duration coinMultiplierRemaining,
    @Default([]) List<PowerUpType> activePowerUps,
    @Default(0) int obstaclesAvoided,
    @Default(0) int coinsCollected,
    @Default(0) int powerUpsCollected,
    @Default(1) int level,
    @Default(0.0) double difficulty,
    @Default(0.0) double riverSpeed,
  }) = _GameState;

  factory GameState.fromJson(Map<String, dynamic> json) => _$GameStateFromJson(json);
}

enum GameStatus {
  menu,
  playing,
  paused,
  gameOver,
  restarting,
}

extension GameStatusExtension on GameStatus {
  bool get isPlaying => this == GameStatus.playing;
  bool get isPaused => this == GameStatus.paused;
  bool get isGameOver => this == GameStatus.gameOver;
  bool get isMenu => this == GameStatus.menu;
  bool get canRestart => this == GameStatus.gameOver || this == GameStatus.menu;
}