import 'package:flutter_test/flutter_test.dart';
import 'package:ombre_des_mots/models/game_config.dart';
import 'package:ombre_des_mots/models/player.dart';
import 'package:ombre_des_mots/models/word_pair.dart';
import 'package:ombre_des_mots/services/game_service.dart';

void main() {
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

  test('civilians win after all adversaries are eliminated', () {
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
        Player(id: 0, name: 'A', role: PlayerRole.civilian, secretWord: 'Chat'),
      )
      ..add(
        Player(id: 1, name: 'B', role: PlayerRole.civilian, secretWord: 'Chat'),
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
      ..add(Player(id: 3, name: 'D', role: PlayerRole.mrWhite, isAlive: false));

    expect(service.hasVictoryAfterElimination, true);
    expect(service.state.winnerTeam, 'Civils');
  });

  test('undercover win at equal or greater living count', () {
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
        Player(id: 0, name: 'A', role: PlayerRole.civilian, secretWord: 'Chat'),
      )
      ..add(
        Player(id: 1, name: 'B', role: PlayerRole.civilian, secretWord: 'Chat'),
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

    expect(service.hasVictoryAfterElimination, true);
    expect(service.state.winnerTeam, 'Undercover');
  });

  test('group vote immediately eliminates selected living player', () {
    final service = GameService();
    service.state.players
      ..add(Player(id: 0, name: 'Alice', role: PlayerRole.civilian))
      ..add(Player(id: 1, name: 'Sam', role: PlayerRole.undercover));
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
      ..add(
        Player(id: 1, name: 'Sam', role: PlayerRole.undercover, isAlive: false),
      );
    service.toVoting();

    expect(() => service.eliminateByGroupVote(1), throwsStateError);
  });
}
