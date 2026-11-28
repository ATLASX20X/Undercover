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
  int _revealCycle = 0;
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
    final isMrWhite = player.role == PlayerRole.mrWhite;
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.folder_special_rounded, color: AppTheme.gold),
        title: Text('Dossier • ${index + 1}/${service.state.players.length}'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (index + 1) / service.state.players.length,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: AppTheme.line,
                  color: AppTheme.gold,
                ),
                const SizedBox(height: 28),
                const Icon(
                  Icons.phonelink_lock_rounded,
                  color: AppTheme.accent,
                  size: 30,
                ),
                const SizedBox(height: 10),
                Text(
                  'PASSE LE DOSSIER À',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppTheme.gold,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                  ),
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
                          key: ValueKey('secret-${player.id}-$_revealCycle'),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 34,
                            horizontal: 20,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: LinearGradient(
                              colors: _roleColors(
                                isMrWhite
                                    ? PlayerRole.mrWhite
                                    : PlayerRole.civilian,
                              ),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: .18),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isMrWhite
                                      ? _roleIcon(PlayerRole.mrWhite)
                                      : Icons.chat_bubble_outline_rounded,
                                  size: 32,
                                  color: Colors.white,
                                ),
                              ),
                              if (isMrWhite) ...[
                                const SizedBox(height: 14),
                                Text(
                                  player.roleLabel,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ] else ...[
                                const SizedBox(height: 14),
                                Text(
                                  player.secretWord ?? '',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ],
                            ],
                          ),
                        )
                      : Container(
                          key: ValueKey('hidden-${player.id}-$_revealCycle'),
                          width: double.infinity,
                          height: 190,
                          decoration: BoxDecoration(
                            color: AppTheme.card,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: AppTheme.violet),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.lock_person_rounded,
                                size: 58,
                                color: AppTheme.accent,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'DOSSIER SCELLÉ',
                                style: TextStyle(
                                  color: AppTheme.gold,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () {
                    if (!_revealed) {
                      setState(() {
                        _revealed = true;
                        _revealCycle++;
                      });
                    } else {
                      setState(() {
                        _revealed = false;
                        _revealCycle++;
                      });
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
                  child: Text(
                    _revealed
                        ? 'Masquer ma carte et passer au joueur suivant'
                        : 'Révéler mon rôle',
                  ),
                ),
              ],
            ),
          ),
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

  IconData _roleIcon(PlayerRole role) => switch (role) {
    PlayerRole.civilian => Icons.groups_rounded,
    PlayerRole.undercover => Icons.person_search_rounded,
    PlayerRole.mrWhite => Icons.visibility_off_rounded,
  };

  Widget _description(BuildContext context, GameService service) {
    final alive = service.descriptionPlayers;
    final current = alive.isEmpty
        ? null
        : alive[service.state.descriptionIndex.clamp(0, alive.length - 1)];
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.record_voice_over_rounded),
        title: Text('Tour ${service.state.currentRound} • Indices'),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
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
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 26,
                  horizontal: 18,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.line),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.record_voice_over_rounded,
                      size: 38,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'C’EST À TOI DE JOUER',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.gold,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      current?.name ?? '',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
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
                      ? 'Terminer les indices et passer à la discussion'
                      : 'Indice donné — passer à ${alive[service.state.descriptionIndex + 1].name}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _discussion(BuildContext context, GameService service) {
    final alive = service.state.players.where((p) => p.isAlive).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Discussion'), centerTitle: true),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppTheme.line),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.forum_rounded,
                      color: AppTheme.accent,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INTERROGATOIRE • TOUR ${service.state.currentRound}',
                            style: const TextStyle(
                              color: AppTheme.gold,
                              letterSpacing: 1.1,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${alive.length} agents encore en jeu'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: alive
                      .map(
                        (p) => Chip(
                          avatar: const Icon(
                            Icons.person_outline_rounded,
                            size: 16,
                            color: AppTheme.accent,
                          ),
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
                onPressed: () {
                  setState(() => _selectedTarget = null);
                  service.toVoting();
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: AppTheme.coral,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  alive.length == 2
                      ? 'Terminer la discussion et passer à la décision finale'
                      : 'Terminer la discussion et ouvrir le vote',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _voting(BuildContext context, GameService service) {
    final alive = service.state.players.where((p) => p.isAlive).toList();
    final selected = _selectedTarget == null
        ? null
        : service.state.players.firstWhere((p) => p.id == _selectedTarget);
    return Scaffold(
      appBar: AppBar(title: const Text('Vote du groupe'), centerTitle: true),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Qui le groupe décide-t-il d’éliminer ?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Discutez et choisissez ensemble, puis touchez le nom de la personne.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.18,
                  ),
                  itemCount: alive.length,
                  itemBuilder: (_, index) {
                    final player = alive[index];
                    final selected = _selectedTarget == player.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => _selectedTarget = player.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppTheme.panelHighlight
                              : AppTheme.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected ? AppTheme.gold : AppTheme.line,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundColor: selected
                                  ? AppTheme.gold
                                  : AppTheme.accent.withValues(alpha: .14),
                              child: Text(
                                player.name.isEmpty
                                    ? '?'
                                    : player.name.substring(0, 1).toUpperCase(),
                                style: TextStyle(
                                  color: selected
                                      ? AppTheme.ink
                                      : AppTheme.accent,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              player.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              selected
                                  ? 'CIBLE SÉLECTIONNÉE'
                                  : 'TOUCHER POUR CHOISIR',
                              style: TextStyle(
                                fontSize: 9,
                                letterSpacing: 1,
                                color: selected
                                    ? AppTheme.gold
                                    : Colors.white54,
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
                onPressed: selected == null
                    ? null
                    : () {
                        service.eliminateByGroupVote(selected.id);
                        setState(() => _selectedTarget = null);
                      },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  selected == null
                      ? 'Sélectionne un joueur'
                      : 'Éliminer ${selected.name} et révéler son rôle',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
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
        body: SafeArea(
          top: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Aucune élimination',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  const Text('Le vote du groupe n’a désigné personne.'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: service.continueAfterElimination,
                    child: const Text('Reprendre les indices'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Révélation')),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: AppTheme.coral.withValues(alpha: .5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.coral.withValues(alpha: .08),
                      blurRadius: 28,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: AppTheme.coral.withValues(alpha: .12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.coral.withValues(alpha: .35),
                        ),
                      ),
                      child: Icon(
                        _roleIcon(eliminated.role),
                        size: 38,
                        color: AppTheme.coral,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'SUSPECT IDENTIFIÉ',
                      style: TextStyle(
                        color: AppTheme.gold,
                        letterSpacing: 2,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      eliminated.name,
                      textAlign: TextAlign.center,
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
                  ],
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
                      ? 'Deviner le mot des Civils'
                      : 'Voir si la partie continue',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _whiteGuess(BuildContext context, GameService service) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dernière chance')),
      body: SafeArea(
        top: false,
        child: Padding(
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
              if (service.isFinalMrWhiteGuess) ...[
                const SizedBox(height: 8),
                const Text(
                  'S’il trouve, Mr. White gagne. Sinon, le dernier joueur gagne.',
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 22),
              TextField(
                controller: _guessController,
                textAlign: TextAlign.center,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(hintText: 'Votre réponse'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _guessController.text.trim().isEmpty
                    ? null
                    : () => service.submitWhiteGuess(_guessController.text),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.ink,
                ),
                child: const Text('Valider ma réponse'),
              ),
              if (!service.isFinalMrWhiteGuess)
                TextButton(
                  onPressed: service.abandonWhiteGuess,
                  child: const Text('Ne pas deviner et reprendre la partie'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _victory(BuildContext context, GameService service) {
    final winner = service.state.winnerTeam ?? 'Civils';
    final isDraw = winner == 'Égalité';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                size: 88,
                color: AppTheme.gold,
              ),
              const SizedBox(height: 12),
              const Text(
                'AFFAIRE RÉSOLUE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.gold,
                  letterSpacing: 3,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isDraw ? 'Match nul' : 'Victoire',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                isDraw ? 'Aucun camp ne l’emporte' : winner,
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
              ...service.state.players.map(
                (p) => Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    dense: true,
                    leading: Icon(
                      p.isAlive ? Icons.person : Icons.person_off,
                      color: p.isAlive ? AppTheme.cyan : Colors.grey,
                    ),
                    title: Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      p.roleLabel,
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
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
