import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/player.dart';
import '../models/game_state.dart';
import '../services/game_service.dart';
import '../theme/app_theme.dart';

class GameFlowScreen extends StatefulWidget {
  const GameFlowScreen({super.key});
  @override
  State<GameFlowScreen> createState() => _GameFlowScreenState();
}

class _GameFlowScreenState extends State<GameFlowScreen> {
  bool _revealed = false;
  int? _selectedTarget;
  final _guessController = TextEditingController();

  @override
  void dispose() {
    _guessController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameService>();
    switch (service.state.phase) {
      case GamePhase.roleDistribution:
        return _roleDistribution(context, service);
      case GamePhase.description:
        return _description(context, service);
      case GamePhase.discussion:
        return _discussion(context, service);
      case GamePhase.voting:
        return _voting(context, service);
      case GamePhase.elimination:
        return _elimination(context, service);
      case GamePhase.mrWhiteGuess:
        return _whiteGuess(context, service);
      case GamePhase.victory:
        return _victory(context, service);
      case GamePhase.setup:
      case GamePhase.playerNames:
        return const SizedBox();
    }
  }

  Widget _roleDistribution(BuildContext context, GameService service) {
    final index = service.revealedIndex;
    if (index >= service.state.players.length) return const SizedBox();
    final player = service.state.players[index];
    return Scaffold(
      appBar: AppBar(
        title: Text('Carte ${index + 1} / ${service.state.players.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            Text(
              'Passe le téléphone à',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Text(
              player.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 34),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: _revealed
                  ? Container(
                      key: const ValueKey('secret'),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 34,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: LinearGradient(
                          colors: _roleColors(player.role),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            player.roleLabel,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            player.secretWord ?? 'Aucun mot secret',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      key: const ValueKey('hidden'),
                      width: double.infinity,
                      height: 190,
                      decoration: BoxDecoration(
                        color: AppTheme.card,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: AppTheme.violet),
                      ),
                      child: const Icon(
                        Icons.lock_rounded,
                        size: 64,
                        color: AppTheme.violet,
                      ),
                    ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                if (!_revealed) {
                  setState(() => _revealed = true);
                } else {
                  setState(() => _revealed = false);
                  service.nextReveal();
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppTheme.violet,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(_revealed ? 'Masquer et passer' : 'Révéler mon rôle'),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _roleColors(PlayerRole role) => switch (role) {
    PlayerRole.civilian => [
      AppTheme.cyan.withValues(alpha: .55),
      AppTheme.card,
    ],
    PlayerRole.undercover => [
      AppTheme.coral.withValues(alpha: .65),
      AppTheme.card,
    ],
    PlayerRole.mrWhite => [AppTheme.gold.withValues(alpha: .55), AppTheme.card],
  };

  Widget _description(BuildContext context, GameService service) {
    final alive = service.state.players.where((p) => p.isAlive).toList();
    final current = alive.isEmpty
        ? null
        : alive[service.state.descriptionIndex.clamp(0, alive.length - 1)];
    return Scaffold(
      appBar: AppBar(
        title: Text('Tour ${service.state.currentRound}'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: alive.isEmpty
                  ? 0
                  : (service.state.descriptionIndex + 1) / alive.length,
              minHeight: 7,
              borderRadius: BorderRadius.circular(10),
              color: AppTheme.cyan,
            ),
            const SizedBox(height: 42),
            const Text('C’est au tour de', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Text(
              current?.name ?? '',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const Spacer(),
            Text(
              '${service.state.descriptionIndex + 1} / ${alive.length}',
              style: const TextStyle(color: AppTheme.cyan),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (service.state.descriptionIndex + 1 >= alive.length) {
                  service.toDiscussion();
                } else {
                  service.nextDescriptionPlayer();
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppTheme.violet,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(
                service.state.descriptionIndex + 1 >= alive.length
                    ? 'Passer à la discussion'
                    : 'Indice donné',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _discussion(BuildContext context, GameService service) {
    final alive = service.state.players.where((p) => p.isAlive).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Discussion'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tour ${service.state.currentRound}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.cyan),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: alive
                    .map(
                      (p) => Chip(
                        label: Text(p.name),
                        backgroundColor: AppTheme.card,
                        side: BorderSide(
                          color: AppTheme.violet.withValues(alpha: .35),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            ElevatedButton(
              onPressed: service.toVoting,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppTheme.coral,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text('Passer au vote'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _voting(BuildContext context, GameService service) {
    final alive = service.state.players.where((p) => p.isAlive).toList();
    final candidates = service.isTieRound
        ? alive
              .where(
                (p) => service.state.eliminatedTieCandidates.contains(p.id),
              )
              .toList()
        : alive;
    final voter = service.state.players.firstWhere(
      (p) => p.id == service.state.currentPlayerIndex,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(service.isTieRound ? 'Vote de départage' : 'Vote'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${voter.name}, choisis un joueur',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                ),
                itemCount: candidates.length,
                itemBuilder: (_, index) {
                  final player = candidates[index];
                  final disabled = player.id == voter.id;
                  final selected = _selectedTarget == player.id;
                  return InkWell(
                    onTap: disabled
                        ? null
                        : () => setState(() => _selectedTarget = player.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.violet : AppTheme.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: disabled
                              ? Colors.grey.shade800
                              : AppTheme.violet,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_rounded,
                            size: 36,
                            color: disabled ? Colors.grey : Colors.white,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            player.name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: disabled ? Colors.grey : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: _selectedTarget == null
                  ? null
                  : () {
                      final target = _selectedTarget!;
                      setState(() => _selectedTarget = null);
                      if (service.isTieRound) {
                        service.recordTieVote(target);
                      } else {
                        service.recordVote(target);
                      }
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppTheme.coral,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text('Valider mon vote'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _elimination(BuildContext context, GameService service) {
    final eliminated = service.state.eliminatedId == null
        ? null
        : service.state.players.firstWhere(
            (p) => p.id == service.state.eliminatedId,
          );
    if (eliminated == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Résultat')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Égalité persistante',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Personne n’est éliminé pour ce tour.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: service.continueAfterElimination,
                  child: const Text('Continuer'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Révélation')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.visibility_rounded,
              size: 74,
              color: AppTheme.coral,
            ),
            const SizedBox(height: 18),
            Text(
              eliminated.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              eliminated.roleLabel,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: _roleColors(eliminated.role).first,
              ),
            ),
            const SizedBox(height: 34),
            ElevatedButton(
              onPressed: () {
                if (eliminated.role == PlayerRole.mrWhite) {
                  service.prepareWhiteGuess();
                } else {
                  service.continueAfterElimination();
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppTheme.violet,
              ),
              child: Text(
                eliminated.role == PlayerRole.mrWhite
                    ? 'Mr. White tente sa chance'
                    : 'Continuer',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _whiteGuess(BuildContext context, GameService service) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dernière chance')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Mr. White peut deviner le mot des Civils',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _guessController,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: 'Votre réponse'),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => service.submitWhiteGuess(_guessController.text),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppTheme.gold,
                foregroundColor: AppTheme.ink,
              ),
              child: const Text('Valider la devinette'),
            ),
            TextButton(
              onPressed: () {
                service.abandonWhiteGuess();
              },
              child: const Text('Abandonner'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _victory(BuildContext context, GameService service) {
    final winner = service.state.winnerTeam ?? 'Civils';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(
                Icons.emoji_events_rounded,
                size: 88,
                color: AppTheme.gold,
              ),
              const SizedBox(height: 18),
              Text(
                'Victoire',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                winner,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 24),
              Text(
                'Mot Civil : ${service.wordPair?.civilianWord ?? '—'}',
                textAlign: TextAlign.center,
              ),
              Text(
                'Mot Undercover : ${service.wordPair?.undercoverWord ?? '—'}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                'Tours joués : ${service.state.currentRound}',
                textAlign: TextAlign.center,
              ),
              Text(
                'Joueurs éliminés : ${service.state.eliminatedPlayers.length}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: service.state.players
                      .map(
                        (p) => ListTile(
                          leading: Icon(
                            p.isAlive ? Icons.person : Icons.person_off,
                            color: p.isAlive ? AppTheme.cyan : Colors.grey,
                          ),
                          title: Text(p.name),
                          trailing: Text(p.roleLabel),
                        ),
                      )
                      .toList(),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  await service.replay();
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  backgroundColor: AppTheme.violet,
                ),
                child: const Text('Rejouer'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: service.resetToHome,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
                child: const Text('Nouvelle partie'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
