import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/game_config.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/word_pair.dart';
import 'word_service.dart';

class GameService extends ChangeNotifier {
  GameService();

  final WordService wordService = WordService();
  GameConfig config = const GameConfig(
    playerCount: 6,
    civilianCount: 4,
    undercoverCount: 1,
    mrWhiteCount: 1,
  );
  final GameState state = GameState();
  WordPair? wordPair;
  final List<String> names = [];
  int _revealedIndex = 0;
  int _votingIndex = 0;
  bool _isTieRound = false;

  int get revealedIndex => _revealedIndex;
  int get votingIndex => _votingIndex;
  bool get isTieRound => _isTieRound;
  int get aliveCount => state.players.where((p) => p.isAlive).length;

  void setConfig(GameConfig value) {
    config = value;
    while (names.length < value.playerCount) {
      names.add('Joueur ${names.length + 1}');
    }
    if (names.length > value.playerCount) {
      names.removeRange(value.playerCount, names.length);
    }
    notifyListeners();
  }

  void setName(int index, String name) {
    names[index] = name.trim().isEmpty ? 'Joueur ${index + 1}' : name.trim();
  }

  Future<void> startGame({WordPair? customPair}) async {
    final random = Random();
    wordPair =
        customPair ??
        await wordService.randomPair(
          category: config.category,
          difficulty: config.difficulty,
        );

    state.players.clear();
    final roles = <PlayerRole>[
      ...List.filled(config.civilianCount, PlayerRole.civilian),
      ...List.filled(config.undercoverCount, PlayerRole.undercover),
      ...List.filled(config.mrWhiteCount, PlayerRole.mrWhite),
    ]..shuffle(random);

    for (var i = 0; i < config.playerCount; i++) {
      final role = roles[i];
      final secretWord = role == PlayerRole.civilian
          ? wordPair!.civilianWord
          : role == PlayerRole.undercover
          ? wordPair!.undercoverWord
          : null;
      state.players.add(
        Player(id: i, name: names[i], role: role, secretWord: secretWord),
      );
    }

    state.phase = GamePhase.roleDistribution;
    state.currentRound = 1;
    state.currentPlayerIndex = 0;
    state.descriptionIndex = 0;
    state.eliminationCount = 0;
    state.eliminatedPlayers.clear();
    state.votes.clear();
    state.winnerTeam = null;
    _revealedIndex = 0;
    _votingIndex = 0;
    _isTieRound = false;
    notifyListeners();
  }

  Future<void> replay() async {
    await startGame();
  }

  void resetToHome() {
    state.phase = GamePhase.setup;
    state.players.clear();
    wordPair = null;
    _revealedIndex = 0;
    notifyListeners();
  }

  void nextReveal() {
    _revealedIndex++;
    if (_revealedIndex >= state.players.length) {
      state.phase = GamePhase.description;
      state.descriptionIndex = 0;
    }
    notifyListeners();
  }

  void nextDescriptionPlayer() {
    final alive = state.players.where((p) => p.isAlive).toList();
    if (alive.isEmpty) return;
    state.descriptionIndex++;
    if (state.descriptionIndex >= alive.length) {
      state.phase = GamePhase.discussion;
    } else {
      state.currentPlayerIndex = alive[state.descriptionIndex].id;
    }
    notifyListeners();
  }

  void toVoting() {
    state.phase = GamePhase.voting;
    state.votes.clear();
    for (final player in state.players) {
      player.hasVoted = false;
    }
    _votingIndex = 0;
    _isTieRound = false;
    final first = state.players.where((p) => p.isAlive).first;
    state.currentPlayerIndex = first.id;
    notifyListeners();
  }

  void recordVote(int targetId) {
    final voterId = state.currentPlayerIndex;
    if (targetId == voterId) return;
    state.votes[targetId] = (state.votes[targetId] ?? 0) + 1;

    final alive = state.players.where((p) => p.isAlive).toList();
    final aliveIndex = alive.indexWhere((p) => p.id == voterId);
    if (aliveIndex + 1 < alive.length) {
      state.currentPlayerIndex = alive[aliveIndex + 1].id;
      notifyListeners();
      return;
    }
    _finishVote();
  }

  void recordTieVote(int targetId) {
    state.votes.clear();
    state.votes[targetId] = 1;
    _finishVote();
  }

  void _finishVote() {
    var maxVotes = 0;
    for (final count in state.votes.values) {
      if (count > maxVotes) maxVotes = count;
    }
    final tied = state.votes.entries
        .where((entry) => entry.value == maxVotes)
        .map((entry) => entry.key)
        .toList();

    if (tied.length > 1 && !_isTieRound) {
      state.eliminatedTieCandidates
        ..clear()
        ..addAll(tied);
      _isTieRound = true;
      state.phase = GamePhase.voting;
      state.votes.clear();
      final candidates = state.players
          .where((p) => tied.contains(p.id) && p.isAlive)
          .toList();
      _votingIndex = 0;
      state.currentPlayerIndex = candidates.first.id;
      notifyListeners();
      return;
    }

    if (tied.length > 1) {
      state.phase = GamePhase.elimination;
      state.eliminatedId = null;
      state.eliminatedRole = null;
      _isTieRound = false;
      notifyListeners();
      return;
    }

    if (tied.isEmpty) return;
    final eliminated = state.players.firstWhere((p) => p.id == tied.first);
    eliminated.isAlive = false;
    state.eliminatedPlayers.add(eliminated.id);
    state.eliminatedId = eliminated.id;
    state.eliminatedRole = eliminated.role;
    state.eliminationCount++;
    state.phase = GamePhase.elimination;
    _isTieRound = false;
    state.eliminatedTieCandidates.clear();
    notifyListeners();
  }

  bool get hasVictoryAfterElimination {
    final civs = state.players
        .where((p) => p.isAlive && p.role == PlayerRole.civilian)
        .length;
    final undercovers = state.players
        .where((p) => p.isAlive && p.role == PlayerRole.undercover)
        .length;
    final whites = state.players
        .where((p) => p.isAlive && p.role == PlayerRole.mrWhite)
        .length;

    if (undercovers == 0 && whites == 0) {
      state.winnerTeam = 'Civils';
      return true;
    }
    if (undercovers >= civs) {
      state.winnerTeam = 'Undercover';
      return true;
    }
    if (config.allowMrWhiteLastPlayer &&
        aliveCount == 1 &&
        state.players.where((p) => p.isAlive).single.role ==
            PlayerRole.mrWhite) {
      state.winnerTeam = 'Mr. White';
      return true;
    }
    return false;
  }

  void toDiscussion() {
    state.phase = GamePhase.discussion;
    notifyListeners();
  }

  void abandonWhiteGuess() {
    if (hasVictoryAfterElimination) {
      state.phase = GamePhase.victory;
    } else {
      state.currentRound++;
      state.descriptionIndex = 0;
      state.phase = GamePhase.description;
    }
    notifyListeners();
  }

  void continueAfterElimination() {
    if (hasVictoryAfterElimination) {
      state.phase = GamePhase.victory;
    } else {
      state.currentRound++;
      state.descriptionIndex = 0;
      final firstAlive = state.players.where((p) => p.isAlive).first;
      state.currentPlayerIndex = firstAlive.id;
      state.phase = GamePhase.description;
    }
    notifyListeners();
  }

  void prepareWhiteGuess() {
    state.phase = GamePhase.mrWhiteGuess;
    notifyListeners();
  }

  void submitWhiteGuess(String guess) {
    final correct =
        guess.trim().toLowerCase() ==
        wordPair!.civilianWord.trim().toLowerCase();
    if (correct) {
      state.winnerTeam = 'Mr. White';
    } else if (hasVictoryAfterElimination) {
      // hasVictoryAfterElimination already selected a team.
    } else {
      state.phase = GamePhase.description;
      state.currentRound++;
      state.descriptionIndex = 0;
      final firstAlive = state.players.where((p) => p.isAlive).first;
      state.currentPlayerIndex = firstAlive.id;
      notifyListeners();
      return;
    }
    state.phase = GamePhase.victory;
    notifyListeners();
  }
}
