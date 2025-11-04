import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flame_audio/flame_audio.dart';

import 'components/components.dart';
import 'config.dart';
import 'services/score_service.dart';

enum PlayState { welcome, playing, gameOver, won, highScores, enterName }

class BrickBreaker extends FlameGame
    with HasCollisionDetection, KeyboardEvents, TapCallbacks {
  BrickBreaker()
      : super(
          camera: CameraComponent.withFixedResolution(
            width: gameWidth,
            height: gameHeight,
          ),
        );

  final ValueNotifier<int> score = ValueNotifier(0);
  final _scoreService = ScoreService();
  final rand = math.Random();
  double get width => size.x;
  double get height => size.y;

  late PlayState _playState;
  PlayState get playState => _playState;
  set playState(PlayState playState) {
    _playState = playState;
    overlays.clear();
    switch (playState) {
      case PlayState.welcome:
      case PlayState.gameOver:
      case PlayState.won:
      case PlayState.highScores:
      case PlayState.enterName:
        overlays.add(playState.name);
        break;
      case PlayState.playing:
        break;
    }
  }

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();

    camera.viewfinder.anchor = Anchor.topLeft;

    world.add(PlayArea());

    playState = PlayState.welcome;

    await FlameAudio.audioCache.loadAll(['music2.mp3', 'win.mp3']);

    FlameAudio.loop('music2.mp3');
  }

  void startGame() {
    if (playState == PlayState.playing) return;

    world.removeAll(world.children.query<Ball>());
    world.removeAll(world.children.query<Bat>());
    world.removeAll(world.children.query<Brick>());

    playState = PlayState.playing;
    score.value = 0;

    world.add(
      Ball(
        difficultyModifier: difficultyModifier,
        radius: ballRadius,
        position: size / 2,
        velocity: Vector2(
          (rand.nextDouble() - 0.5) * width,
          height * 0.2,
        ).normalized()..scale((height / 4) * 1.40),
      ),
    );

    world.add(
      Bat(
        size: Vector2(batWidth, batHeight),
        cornerRadius: const Radius.circular(ballRadius / 2),
        position: Vector2(width / 2, height * 0.95),
      ),
    );

    world.addAll([
      for (var i = 0; i < brickColors.length; i++)
        for (var j = 1; j <= 5; j++)
          Brick(
            position: Vector2(
              (i + 0.5) * brickWidth + (i + 1) * brickGutter,
              (j + 2.0) * brickHeight + j * brickGutter,
            ),
            color: brickColors[i],
          ),
    ]);
  }

  Future<void> endGame(bool won) async {
    if (won) {
      FlameAudio.play('win.mp3');
    }

    world.removeAll(world.children.query<Ball>());
    world.removeAll(world.children.query<Bat>());

    try {
      if (await _scoreService.isHighScore(score.value)) {
        playState = PlayState.enterName;
      } else {
        playState = won ? PlayState.won : PlayState.gameOver;
      }
    } catch (e) {
      // If there's an error checking the high score (e.g., network issue),
      // just default to the standard game over/won screen.
      print('Error checking high score: $e');
      playState = won ? PlayState.won : PlayState.gameOver;
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (playState == PlayState.welcome ||
        playState == PlayState.gameOver ||
        playState == PlayState.won) {
      startGame();
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    super.onKeyEvent(event, keysPressed);
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        world.children.query<Bat>().first.moveBy(-batStep);
        break;
      case LogicalKeyboardKey.arrowRight:
        world.children.query<Bat>().first.moveBy(batStep);
        break;
      case LogicalKeyboardKey.space:
      case LogicalKeyboardKey.enter:
        if (playState == PlayState.welcome ||
            playState == PlayState.gameOver ||
            playState == PlayState.won) {
          startGame();
        }
        break;
    }
    return KeyEventResult.handled;
  }

  @override
  Color backgroundColor() => const Color(0xfff2e8cf);
}