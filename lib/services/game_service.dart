import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/game_config.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/word_pair.dart';
import 'word_service.dart';

class GameService extends ChangeNotifier {
  GameService({Random? random}) : _random = random ?? Random();

  final Random _random;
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

  int get revealedIndex => _revealedIndex;
  int get aliveCount => state.players.where((p) => p.isAlive).length;
  bool get isFinalMrWhiteGuess {
    final alive = state.players.where((player) => player.isAlive).toList();
    return alive.length == 2 &&
        alive.any((player) => player.role == PlayerRole.mrWhite) &&
        alive.any(
          (player) =>
              player.role == PlayerRole.civilian ||
              player.role == PlayerRole.undercover,
        );
  }

  List<Player> get descriptionPlayers {
    final playersById = {for (final player in state.players) player.id: player};
    return state.descriptionOrder
        .map((id) => playersById[id])
        .whereType<Player>()
        .where((player) => player.isAlive)
        .toList();
  }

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
    ]..shuffle(_random);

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

    _prepareDescriptionOrder(firstRound: true);
    state.phase = GamePhase.roleDistribution;
    state.currentRound = 1;
    state.descriptionIndex = 0;
    state.eliminationCount = 0;
    state.eliminatedPlayers.clear();
    state.winnerTeam = null;
    _revealedIndex = 0;
    notifyListeners();
  }

  Future<void> replay() async {
    await startGame();
  }

  void resetToHome() {
    state.phase = GamePhase.setup;
    state.players.clear();
    state.descriptionOrder.clear();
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
    final alive = descriptionPlayers;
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
    if (aliveCount < 2) {
      throw StateError('Il faut au moins deux joueurs vivants pour voter.');
    }
    if (isFinalMrWhiteGuess) {
      state.phase = GamePhase.mrWhiteGuess;
    } else if (hasVictoryAfterElimination) {
      state.phase = GamePhase.victory;
    } else {
      state.phase = GamePhase.voting;
    }
    notifyListeners();
  }

  void eliminateByGroupVote(int targetId) {
    if (state.phase != GamePhase.voting) {
      throw StateError('Le vote n’est pas ouvert.');
    }
    final eliminated = state.players.firstWhere(
      (player) => player.id == targetId,
      orElse: () => throw ArgumentError.value(
        targetId,
        'targetId',
        'Joueur introuvable.',
      ),
    );
    if (!eliminated.isAlive) {
      throw StateError('Ce joueur a déjà été éliminé.');
    }
    eliminated.isAlive = false;
    state.eliminatedPlayers.add(eliminated.id);
    state.eliminatedId = eliminated.id;
    state.eliminatedRole = eliminated.role;
    state.eliminationCount++;
    state.phase = GamePhase.elimination;
    notifyListeners();
  }

  bool get hasVictoryAfterElimination {
    state.winnerTeam = null;
    if (isFinalMrWhiteGuess) return false;

    final alive = state.players.where((p) => p.isAlive).toList();
    if (alive.length == 2 &&
        alive.any((p) => p.role == PlayerRole.civilian) &&
        alive.any((p) => p.role == PlayerRole.undercover)) {
      state.winnerTeam = 'Égalité';
      return true;
    }

    final civs = state.players
        .where((p) => p.isAlive && p.role == PlayerRole.civilian)
        .length;
    final undercovers = state.players
        .where((p) => p.isAlive && p.role == PlayerRole.undercover)
        .length;

    if (undercovers == 0 && civs > 0) {
      state.winnerTeam = 'Civils';
      return true;
    }
    if (civs == 0 && undercovers > 0) {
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
    if (isFinalMrWhiteGuess) {
      throw StateError(
        'La décision finale de Mr White ne peut pas être ignorée.',
      );
    }
    if (hasVictoryAfterElimination) {
      state.phase = GamePhase.victory;
    } else {
      _startNextRound();
    }
    notifyListeners();
  }

  void continueAfterElimination() {
    if (isFinalMrWhiteGuess) {
      state.phase = GamePhase.mrWhiteGuess;
    } else if (hasVictoryAfterElimination) {
      state.phase = GamePhase.victory;
    } else {
      _startNextRound();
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
    if (isFinalMrWhiteGuess) {
      final opponent = state.players.singleWhere(
        (player) => player.isAlive && player.role != PlayerRole.mrWhite,
      );
      state.winnerTeam = correct
          ? 'Mr. White'
          : opponent.role == PlayerRole.civilian
          ? 'Civils'
          : 'Undercover';
      state.phase = GamePhase.victory;
      notifyListeners();
      return;
    }
    if (correct) {
      state.winnerTeam = 'Mr. White';
    } else if (hasVictoryAfterElimination) {
      // hasVictoryAfterElimination already selected a team.
    } else {
      _startNextRound();
      notifyListeners();
      return;
    }
    state.phase = GamePhase.victory;
    notifyListeners();
  }

  void _startNextRound() {
    state.currentRound++;
    _prepareDescriptionOrder();
    state.descriptionIndex = 0;
    state.phase = GamePhase.description;
  }

  void _prepareDescriptionOrder({bool firstRound = false}) {
    final order = state.players.where((player) => player.isAlive).toList();
    if (firstRound) {
      final firstCandidates =
          order.where((player) => player.role != PlayerRole.mrWhite).toList()
            ..shuffle(_random);
      final firstPlayer = firstCandidates.first;
      order.remove(firstPlayer);
      order.shuffle(_random);
      order.insert(0, firstPlayer);
    } else {
      order.shuffle(_random);
    }
    state.descriptionOrder
      ..clear()
      ..addAll(order.map((player) => player.id));
    if (order.isNotEmpty) {
      state.currentPlayerIndex = order.first.id;
    }
  }
}
