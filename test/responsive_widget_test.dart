import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ombre_des_mots/models/game_state.dart';
import 'package:ombre_des_mots/models/player.dart';
import 'package:ombre_des_mots/models/word_pair.dart';
import 'package:ombre_des_mots/screens/game_flow_screen.dart';
import 'package:ombre_des_mots/screens/home_screen.dart';
import 'package:ombre_des_mots/screens/setup_screen.dart';
import 'package:ombre_des_mots/services/game_service.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('home and setup screens fit a compact phone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GameService(),
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'home');

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GameService(),
        child: const MaterialApp(home: SetupScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'setup');
  });

  testWidgets('game phases fit a compact phone viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final phase in [
      GamePhase.roleDistribution,
      GamePhase.description,
      GamePhase.discussion,
      GamePhase.voting,
      GamePhase.elimination,
      GamePhase.mrWhiteGuess,
      GamePhase.victory,
    ]) {
      final service = _serviceFor(phase);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: service,
          child: MaterialApp(home: GameFlowScreen(key: ValueKey(phase.name))),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'phase: ${phase.name}');
    }
  });

  testWidgets('rapidly moving between secret cards does not duplicate keys', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = _serviceFor(GamePhase.roleDistribution);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: service,
        child: const MaterialApp(home: GameFlowScreen()),
      ),
    );
    await tester.pump();

    await tester.ensureVisible(find.text('Révéler mon rôle'));
    await tester.tap(find.text('Révéler mon rôle'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.ensureVisible(
      find.text('Masquer ma carte et passer au joueur suivant'),
    );
    await tester.tap(find.text('Masquer ma carte et passer au joueur suivant'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
  });
}

GameService _serviceFor(GamePhase phase) {
  final service = GameService();
  service.wordPair = const WordPair(
    civilianWord: 'Chocolat',
    undercoverWord: 'Bonbon',
    category: 'Nourriture',
  );
  service.state
    ..phase = phase
    ..winnerTeam = 'Civils'
    ..eliminatedId = 2
    ..players.addAll([
      Player(
        id: 0,
        name: 'Alice',
        role: PlayerRole.civilian,
        secretWord: 'Chocolat',
      ),
      Player(
        id: 1,
        name: 'Morgan',
        role: PlayerRole.undercover,
        secretWord: 'Bonbon',
      ),
      Player(
        id: 2,
        name: 'Sam',
        role: PlayerRole.mrWhite,
        isAlive: phase != GamePhase.elimination,
      ),
    ]);
  return service;
}
