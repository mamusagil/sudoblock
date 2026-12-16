import 'package:shared_preferences/shared_preferences.dart';

import 'premium_state.dart';

class PremiumStorage {
  static const _premiumKey = 'premium_unlocked';
  static const _gamesKey = 'premium_free_games_used';

  Future<PremiumState> load() async {
    final prefs = await SharedPreferences.getInstance();
    return PremiumState(
      isPremium: prefs.getBool(_premiumKey) ?? false,
      freeGamesUsed: prefs.getInt(_gamesKey) ?? 0,
    );
  }

  Future<void> savePremium(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, value);
  }

  Future<void> saveFreeGamesUsed(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_gamesKey, value);
  }
}
