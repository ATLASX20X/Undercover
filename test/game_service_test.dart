import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:undercover/models/game_config.dart';
import 'package:undercover/models/game_state.dart';
import 'package:undercover/models/player.dart';
import 'package:undercover/models/word_pair.dart';
import 'package:undercover/services/game_service.dart';

void main() {
  test('first speaking order is shuffled and Mr. White is not first', () async {
    final service = GameService(random: Random(42));
    service.setConfig(
      const GameConfig(
        playerCount: 6,
        civilianCount: 4,
        undercoverCount: 1,
        mrWhiteCount: 1,
      ),
    );
    for (var i = 0; i < 6; i++) {
      service.setName(i, 'Joueur ${i + 1}');
    }

    await service.startGame(
      customPair: const WordPair(
        civilianWord: 'Chocolat',
        undercoverWord: 'Bonbon',
        category: 'Personnalisee',
      ),
    );

    final firstRoundOrder = service.descriptionPlayers;
    expect(firstRoundOrder, hasLength(6));
    expect(firstRoundOrder.first.role, isNot(PlayerRole.mrWhite));
    expect(
      firstRoundOrder.map((player) => player.id).toSet(),
      service.state.players.map((player) => player.id).toSet(),
    );

    service.continueAfterElimination();
    expect(
      service.descriptionPlayers.map((player) => player.id),
      isNot(equals(firstRoundOrder.map((player) => player.id))),
    );
  });

  test('custom game distributes all roles and secret words', () async {
    final service = GameService();
    service.setConfig(
      const GameConfig(
        playerCount: 6,
        civilianCount: 4,
        undercoverCount: 1,
        mrWhiteCount: 1,
      ),
    );
    for (var i = 0; i < 6; i++) {
      service.setName(i, 'Joueur ${i + 1}');
    }

    await service.startGame(
      customPair: const WordPair(
        civilianWord: 'Chocolat',
        undercoverWord: 'Bonbon',
        category: 'Personnalisee',
      ),
    );

    expect(service.state.players.length, 6);
    expect(
      service.state.players.where((p) => p.role == PlayerRole.civilian).length,
      4,
    );
    expect(
      service.state.players
          .where((p) => p.role == PlayerRole.undercover)
          .length,
      1,
    );
    expect(
      service.state.players.where((p) => p.role == PlayerRole.mrWhite).length,
      1,
    );
    expect(
      service.state.players
          .where((p) => p.role == PlayerRole.civilian)
          .every((p) => p.secretWord == 'Chocolat'),
      true,
    );
    expect(
      service.state.players
          .where((p) => p.role == PlayerRole.undercover)
          .every((p) => p.secretWord == 'Bonbon'),
      true,
    );
  });

  test(
    'civilians win after all undercovers are eliminated, even with White',
    () {
      final service = GameService();
      service.setConfig(
        const GameConfig(
          playerCount: 4,
          civilianCount: 2,
          undercoverCount: 1,
          mrWhiteCount: 1,
        ),
      );
      service.wordPair = const WordPair(
        civilianWord: 'Chat',
        undercoverWord: 'Chien',
        category: 'Animaux',
      );
      service.state.players
        ..add(
          Player(
            id: 0,
            name: 'A',
            role: PlayerRole.civilian,
            secretWord: 'Chat',
          ),
        )
        ..add(
          Player(
            id: 1,
            name: 'B',
            role: PlayerRole.civilian,
            secretWord: 'Chat',
          ),
        )
        ..add(
          Player(
            id: 2,
            name: 'C',
            role: PlayerRole.undercover,
            secretWord: 'Chien',
            isAlive: false,
          ),
        )
        ..add(Player(id: 3, name: 'D', role: PlayerRole.mrWhite));

      expect(service.hasVictoryAfterElimination, true);
      expect(service.state.winnerTeam, 'Civils');
    },
  );

  test(
    'equal living counts do not end the game before a camp is eliminated',
    () {
      final service = GameService();
      service.setConfig(
        const GameConfig(
          playerCount: 4,
          civilianCount: 2,
          undercoverCount: 2,
          mrWhiteCount: 0,
        ),
      );
      service.state.players
        ..add(
          Player(
            id: 0,
            name: 'A',
            role: PlayerRole.civilian,
            secretWord: 'Chat',
          ),
        )
        ..add(
          Player(
            id: 1,
            name: 'B',
            role: PlayerRole.civilian,
            secretWord: 'Chat',
          ),
        )
        ..add(
          Player(
            id: 2,
            name: 'C',
            role: PlayerRole.undercover,
            secretWord: 'Chien',
          ),
        )
        ..add(
          Player(
            id: 3,
            name: 'D',
            role: PlayerRole.undercover,
            secretWord: 'Chien',
          ),
        );

      expect(service.hasVictoryAfterElimination, false);

      service.state.players[0].isAlive = false;
      service.state.players[1].isAlive = false;
      expect(service.hasVictoryAfterElimination, true);
      expect(service.state.winnerTeam, 'Undercover');
    },
  );

  test('the last civilian and undercover result in a draw, not a vote', () {
    final service = GameService();
    service.state.players
      ..add(Player(id: 0, name: 'Civil', role: PlayerRole.civilian))
      ..add(Player(id: 1, name: 'Undercover', role: PlayerRole.undercover));

    service.toVoting();

    expect(service.state.phase, GamePhase.victory);
    expect(service.state.winnerTeam, 'Égalité');
  });

  test('a final Mr White versus civilian guess decides the winner', () {
    final service = GameService();
    service.wordPair = const WordPair(
      civilianWord: 'Chat',
      undercoverWord: 'Chien',
      category: 'Animaux',
    );
    service.state.players
      ..add(Player(id: 0, name: 'Civil', role: PlayerRole.civilian))
      ..add(Player(id: 1, name: 'White', role: PlayerRole.mrWhite));

    service.toVoting();
    expect(service.state.phase, GamePhase.mrWhiteGuess);
    expect(service.isFinalMrWhiteGuess, true);
    expect(service.abandonWhiteGuess, throwsStateError);

    service.submitWhiteGuess('Chien');

    expect(service.state.phase, GamePhase.victory);
    expect(service.state.winnerTeam, 'Civils');
  });

  test('Mr White wins the final duel by guessing correctly', () {
    final service = GameService();
    service.wordPair = const WordPair(
      civilianWord: 'Chat',
      undercoverWord: 'Chien',
      category: 'Animaux',
    );
    service.state.players
      ..add(Player(id: 0, name: 'Undercover', role: PlayerRole.undercover))
      ..add(Player(id: 1, name: 'White', role: PlayerRole.mrWhite));

    service.continueAfterElimination();
    expect(service.state.phase, GamePhase.mrWhiteGuess);

    service.submitWhiteGuess('chat');

    expect(service.state.phase, GamePhase.victory);
    expect(service.state.winnerTeam, 'Mr. White');
  });

  test('the undercover wins if Mr White misses their final word', () {
    final service = GameService();
    service.wordPair = const WordPair(
      civilianWord: 'Chat',
      undercoverWord: 'Chien',
      category: 'Animaux',
    );
    service.state.players
      ..add(Player(id: 0, name: 'Undercover', role: PlayerRole.undercover))
      ..add(Player(id: 1, name: 'White', role: PlayerRole.mrWhite));

    service.continueAfterElimination();
    service.submitWhiteGuess('Oiseau');

    expect(service.state.phase, GamePhase.victory);
    expect(service.state.winnerTeam, 'Undercover');
  });

  test('an eliminated Mr White does not block the remaining camp victory', () {
    final service = GameService();
    service.state.players
      ..add(Player(id: 0, name: 'Civil', role: PlayerRole.civilian))
      ..add(
        Player(
          id: 1,
          name: 'Undercover',
          role: PlayerRole.undercover,
          isAlive: false,
        ),
      )
      ..add(
        Player(
          id: 2,
          name: 'White',
          role: PlayerRole.mrWhite,
          isAlive: false,
        ),
      );

    expect(service.hasVictoryAfterElimination, true);
    expect(service.state.winnerTeam, 'Civils');
  });

  test('group vote immediately eliminates selected living player', () {
    final service = GameService();
    service.state.players
      ..add(Player(id: 0, name: 'Alice', role: PlayerRole.civilian))
      ..add(Player(id: 1, name: 'Sam', role: PlayerRole.undercover))
      ..add(Player(id: 2, name: 'Lou', role: PlayerRole.civilian));
    service.toVoting();

    service.eliminateByGroupVote(1);

    expect(service.state.phase.name, 'elimination');
    expect(service.state.eliminatedId, 1);
    expect(service.state.eliminatedRole, PlayerRole.undercover);
    expect(service.state.players[1].isAlive, isFalse);
    expect(service.state.players[0].isAlive, isTrue);
  });

  test('group vote rejects players who are already eliminated', () {
    final service = GameService();
    service.state.players
      ..add(Player(id: 0, name: 'Alice', role: PlayerRole.civilian))
      ..add(Player(id: 2, name: 'Lou', role: PlayerRole.civilian))
      ..add(Player(id: 3, name: 'Mina', role: PlayerRole.undercover))
      ..add(
        Player(id: 1, name: 'Sam', role: PlayerRole.undercover, isAlive: false),
      );
    service.toVoting();

    expect(() => service.eliminateByGroupVote(1), throwsStateError);
  });
}
