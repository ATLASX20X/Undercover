class GameConfig {
  const GameConfig({
    required this.playerCount,
    required this.civilianCount,
    required this.undercoverCount,
    required this.mrWhiteCount,
    this.category = 'Toutes',
    this.difficulty = 'Tous',
    this.allowMrWhiteLastPlayer = false,
  });

  final int playerCount;
  final int civilianCount;
  final int undercoverCount;
  final int mrWhiteCount;
  final String category;
  final String difficulty;
  final bool allowMrWhiteLastPlayer;

  bool get isValid =>
      playerCount >= 3 &&
      playerCount <= 20 &&
      civilianCount >= 1 &&
      civilianCount + undercoverCount + mrWhiteCount == playerCount;
}
