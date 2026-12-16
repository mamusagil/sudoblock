/// Number of Place blocks games that are free before the paywall appears.
const int freePlaceGames = 5;

class PremiumState {
  const PremiumState({this.isPremium = false, this.freeGamesUsed = 0});

  final bool isPremium;
  final int freeGamesUsed;

  int get freeGamesLeft =>
      (freePlaceGames - freeGamesUsed).clamp(0, freePlaceGames);

  bool get canStartPlaceGame => isPremium || freeGamesLeft > 0;

  bool get canPlayFalling => isPremium;

  PremiumState copyWith({bool? isPremium, int? freeGamesUsed}) => PremiumState(
    isPremium: isPremium ?? this.isPremium,
    freeGamesUsed: freeGamesUsed ?? this.freeGamesUsed,
  );
}
