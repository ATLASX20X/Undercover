import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:undercover/models/game_state.dart';
import 'package:undercover/models/player.dart';
import 'package:undercover/models/word_pair.dart';
import 'package:undercover/screens/game_flow_screen.dart';
import 'package:undercover/screens/home_screen.dart';
import 'package:undercover/screens/setup_screen.dart';
import 'package:undercover/services/game_service.dart';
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

  testWidgets('role distribution hides civilian and undercover roles', (
    tester,
  ) async {
    final service = _serviceFor(GamePhase.roleDistribution);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: service,
        child: const MaterialApp(home: GameFlowScreen()),
      ),
    );

    Future<void> revealAndCheck({
      required String expectedText,
      required bool isMrWhite,
    }) async {
      await tester.tap(find.text('Révéler mon rôle'));
      await tester.pumpAndSettle();
      expect(find.text(expectedText), findsOneWidget);
      expect(find.text('Civil'), findsNothing);
      expect(find.text('Undercover'), findsNothing);
      expect(find.text('Mr. White'), isMrWhite ? findsOneWidget : findsNothing);
    }

    await revealAndCheck(expectedText: 'Chocolat', isMrWhite: false);
    await tester.tap(find.text('Masquer ma carte et passer au joueur suivant'));
    await tester.pumpAndSettle();
    await revealAndCheck(expectedText: 'Bonbon', isMrWhite: false);
    await tester.tap(find.text('Masquer ma carte et passer au joueur suivant'));
    await tester.pumpAndSettle();
    await revealAndCheck(expectedText: 'Mr. White', isMrWhite: true);
    expect(find.text('Aucun mot secret'), findsNothing);
  });

  testWidgets('roles are revealed after elimination and at game end', (
    tester,
  ) async {
    final service = _serviceFor(GamePhase.elimination);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: service,
        child: const MaterialApp(home: GameFlowScreen()),
      ),
    );
    expect(find.text('Mr. White'), findsOneWidget);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: _serviceFor(GamePhase.victory),
        child: const MaterialApp(home: GameFlowScreen()),
      ),
    );
    expect(find.text('Civil'), findsOneWidget);
    expect(find.text('Undercover'), findsOneWidget);
    expect(find.text('Mr. White'), findsOneWidget);
  });

  testWidgets('the final tie has a draw result', (tester) async {
    final service = _serviceFor(GamePhase.victory)
      ..state.winnerTeam = 'Égalité';
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: service,
        child: const MaterialApp(home: GameFlowScreen()),
      ),
    );

    expect(find.text('Match nul'), findsOneWidget);
    expect(find.text('Aucun camp ne l’emporte'), findsOneWidget);
  });

  testWidgets('two opposing players go to the final decision, not a vote', (
    tester,
  ) async {
    final service = _serviceFor(GamePhase.discussion);
    service.state.players[2].isAlive = false;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: service,
        child: const MaterialApp(home: GameFlowScreen()),
      ),
    );

    expect(
      find.text('Terminer la discussion et passer à la décision finale'),
      findsOneWidget,
    );
    await tester.tap(
      find.text('Terminer la discussion et passer à la décision finale'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Match nul'), findsOneWidget);
    expect(find.text('Vote du groupe'), findsNothing);
  });

  testWidgets('bottom actions clear the Android navigation inset', (
    tester,
  ) async {
    const navigationInset = 48.0;
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: navigationInset);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    Widget appWithInset(Widget home) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: const EdgeInsets.only(bottom: navigationInset),
          viewPadding: const EdgeInsets.only(bottom: navigationInset),
        ),
        child: child!,
      ),
      home: home,
    );

    Future<void> expectActionAboveInset(Widget app, String actionText) async {
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      final button = find.widgetWithText(ElevatedButton, actionText);
      final listView = find.byType(ListView);
      for (
        var attempt = 0;
        attempt < 5 &&
            button.evaluate().isEmpty &&
            listView.evaluate().isNotEmpty;
        attempt++
      ) {
        await tester.drag(listView.first, const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(button).bottom,
        lessThanOrEqualTo(800 - navigationInset),
        reason: actionText,
      );
      expect(tester.takeException(), isNull, reason: actionText);
    }

    for (final (phase, actionText) in [
      (GamePhase.roleDistribution, 'Révéler mon rôle'),
      (GamePhase.description, 'Indice donné — passer à Morgan'),
      (GamePhase.discussion, 'Terminer la discussion et ouvrir le vote'),
      (GamePhase.voting, 'Sélectionne un joueur'),
      (GamePhase.elimination, 'Deviner le mot des Civils'),
      (GamePhase.mrWhiteGuess, 'Valider ma réponse'),
      (GamePhase.victory, 'Rejouer'),
    ]) {
      await expectActionAboveInset(
        ChangeNotifierProvider.value(
          value: _serviceFor(phase),
          child: appWithInset(const GameFlowScreen()),
        ),
        actionText,
      );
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
    ..descriptionOrder.addAll([0, 1, 2])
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
