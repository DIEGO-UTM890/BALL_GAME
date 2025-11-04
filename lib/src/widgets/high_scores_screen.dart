
import 'package:flutter/material.dart';

import '../brick_breaker.dart';
import '../services/score_service.dart';

class HighScoresScreen extends StatefulWidget {
  const HighScoresScreen({super.key, required this.game});

  final BrickBreaker game;

  @override
  State<HighScoresScreen> createState() => _HighScoresScreenState();
}

class _HighScoresScreenState extends State<HighScoresScreen> {
  final _scoreService = ScoreService();
  late Future<List<HighScore>> _highScores;

  @override
  void initState() {
    super.initState();
    _highScores = _scoreService.getHighScores();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        color: const Color(0xffa9d6e5).withOpacity(0.9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'High Scores',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<HighScore>>(
              future: _highScores,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No high scores yet!');
                }
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final score = snapshot.data![index];
                    return ListTile(
                      title: Text(
                        score.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      trailing: Text(
                        '${score.score}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                widget.game.playState = PlayState.welcome;
              },
              child: const Text('Back to Menu'),
            ),
          ],
        ),
      ),
    );
  }
}
