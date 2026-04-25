import 'package:shared_preferences/shared_preferences.dart';

/// Persists the all-time best score across launches.
class ScoreStore {
  ScoreStore._();

  static const String _bestKey = 'stack_jump_best_score';
  static const String _coinsKey = 'stack_jump_total_coins';

  static Future<int> bestScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_bestKey) ?? 0;
  }

  static Future<int> totalCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_coinsKey) ?? 0;
  }

  static Future<bool> recordRun({required int score, required int coins}) async {
    final prefs = await SharedPreferences.getInstance();
    final prev = prefs.getInt(_bestKey) ?? 0;
    final newBest = score > prev;
    if (newBest) {
      await prefs.setInt(_bestKey, score);
    }
    final prevCoins = prefs.getInt(_coinsKey) ?? 0;
    await prefs.setInt(_coinsKey, prevCoins + coins);
    return newBest;
  }
}
