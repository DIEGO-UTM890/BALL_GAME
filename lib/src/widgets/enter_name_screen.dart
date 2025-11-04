
import 'package:flutter/material.dart';

import '../brick_breaker.dart';
import '../services/score_service.dart';

class EnterNameScreen extends StatefulWidget {
  const EnterNameScreen({super.key, required this.game});

  final BrickBreaker game;

  @override
  State<EnterNameScreen> createState() => _EnterNameScreenState();
}

class _EnterNameScreenState extends State<EnterNameScreen> {
  final _textController = TextEditingController();
  final _scoreService = ScoreService();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        color: const Color(0xffa9d6e5).withOpacity(0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'New High Score: ${widget.game.score.value}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Enter your name',
                border: OutlineInputBorder(),
              ),
              maxLength: 10,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await _scoreService.saveHighScore(
                  _textController.text,
                  widget.game.score.value,
                );
                widget.game.playState = PlayState.highScores;
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
