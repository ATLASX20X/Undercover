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
  final List<Player> players = [];
  final Map<int, int> votes = {};
  final List<int> eliminatedPlayers = [];
  final List<int> eliminatedTieCandidates = [];
}
