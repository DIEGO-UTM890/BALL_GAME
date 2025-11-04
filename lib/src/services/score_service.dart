
import 'package:supabase_flutter/supabase_flutter.dart';

class HighScore {
  HighScore({required this.name, required this.score});

  final String name;
  final int score;

  factory HighScore.fromJson(Map<String, dynamic> json) {
    return HighScore(name: json['name'], score: json['score']);
  }
}

class ScoreService {
  final _supabase = Supabase.instance.client;
  static const _maxScores = 5;

  Future<List<HighScore>> getHighScores() async {
    final response = await _supabase
        .from('scores')
        .select('name, score')
        .order('score', ascending: false)
        .limit(_maxScores);

    return response.map((data) => HighScore.fromJson(data)).toList();
  }

  Future<void> saveHighScore(String name, int score) async {
    await _supabase.from('scores').insert({'name': name, 'score': score});
  }

  Future<bool> isHighScore(int score) async {
    if (score <= 0) return false;
    final scores = await getHighScores();
    if (scores.length < _maxScores) {
      return true;
    }
    return score > scores.last.score;
  }
}
