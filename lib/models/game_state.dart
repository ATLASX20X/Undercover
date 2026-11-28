import 'player.dart';

enum GamePhase {
  setup,
  playerNames,
  roleDistribution,
  description,
  discussion,
  voting,
  elimination,
  mrWhiteGuess,
  victory,
}

class GameState {
  GameState();

  GamePhase phase = GamePhase.setup;
  int currentRound = 1;
  int currentPlayerIndex = 0;
  int descriptionIndex = 0;
  int eliminationCount = 0;
  PlayerRole? eliminatedRole;
  int? eliminatedId;
  String? winnerTeam;
  final List<int> descriptionOrder = [];
  final List<Player> players = [];
  final List<int> eliminatedPlayers = [];
}
