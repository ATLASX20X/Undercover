import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/game_service.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import 'setup_screen.dart';
import 'game_flow_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameService>();
    if (service.state.phase != GamePhase.setup) {
      return const GameFlowScreen();
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  tooltip: 'Paramètres',
                  onPressed: () => _showRules(context),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ),
              const Spacer(),
              Container(
                height: 190,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.violet.withValues(alpha: .42),
                      AppTheme.ink,
                    ],
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.visibility_off_rounded,
                    size: 94,
                    color: AppTheme.cyan,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'OMBRE',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge
                    ?.copyWith(letterSpacing: 8, color: Colors.white),
              ),
              Text(
                '& MOTS',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(letterSpacing: 10, color: AppTheme.violet),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SetupScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.violet,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(58),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  'Nouvelle partie',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _showRules(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: AppTheme.card),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('Règles du jeu'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRules(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.card,
      showDragHandle: true,
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'But du jeu',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 12),
            Text(
              'Les Civils connaissent le mot principal. Les Undercover connaissent un mot proche. Mr. White ne reçoit aucun mot.',
            ),
            SizedBox(height: 12),
            Text(
              'Après les indices, discutez puis votez. Les Civils gagnent en éliminant tous les adversaires. Les Undercover gagnent lorsqu’ils égalent ou dépassent les Civils.',
            ),
          ],
        ),
      ),
    );
  }
}
