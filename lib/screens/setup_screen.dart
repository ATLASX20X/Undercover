import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_config.dart';
import '../models/word_pair.dart';
import '../services/game_service.dart';
import '../theme/app_theme.dart';
import 'player_names_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int players = 6;
  int undercover = 1;
  int white = 1;
  String category = 'Toutes';
  String difficulty = 'Tous';
  bool customWords = false;
  bool mrWhiteLast = false;
  final civilianController = TextEditingController();
  final undercoverController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final civilians = players - undercover - white;
    final valid = civilians >= 1;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Préparer la partie'),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.violet.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.folder_copy_rounded,
                        color: AppTheme.gold,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NOUVEAU DOSSIER',
                            style: TextStyle(
                              color: AppTheme.gold,
                              letterSpacing: 1.5,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text('Configurez votre enquête'),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppTheme.accent),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            _section('Nombre de joueurs', '$players'),
            Slider(
              value: players.toDouble(),
              min: 3,
              max: 20,
              divisions: 17,
              activeColor: AppTheme.violet,
              onChanged: (value) {
                setState(() {
                  players = value.round();
                  if (undercover + white >= players) undercover = players - 2;
                  if (undercover < 1) undercover = 1;
                });
              },
            ),
            _roleCounter(
              'Civils',
              civilians,
              AppTheme.cyan,
              Icons.groups_rounded,
              null,
            ),
            _roleCounter(
              'Undercover',
              undercover,
              AppTheme.coral,
              Icons.person_search_rounded,
              () => setState(
                () => undercover = (undercover - 1).clamp(1, players - 2),
              ),
              () => setState(
                () =>
                    undercover = (undercover + 1).clamp(1, players - white - 1),
              ),
            ),
            _roleCounter(
              'Mr. White',
              white,
              AppTheme.gold,
              Icons.visibility_off_rounded,
              () => setState(() => white = (white - 1).clamp(0, players - 2)),
              () => setState(
                () => white = (white + 1).clamp(0, players - undercover - 1),
              ),
            ),
            const SizedBox(height: 16),
            _section('Mot principal', category),
            DropdownButtonFormField<String>(
              initialValue: category,
              items:
                  const [
                        'Toutes',
                        'Nourriture',
                        'Boissons',
                        'Animaux',
                        'Nature',
                        'Transport',
                        'Métiers',
                        'Sports',
                        'Pays et villes',
                        'Technologie',
                        'Objets',
                        'École et études',
                        'Culture générale',
                        'Films et séries',
                        'Musique',
                        'Vêtements',
                        'Maison',
                        'Corps et santé',
                        'Loisirs',
                        'Météo et temps',
                        'Émotions et qualités',
                        'Sciences',
                        'Mythes et personnages',
                        'Voyage',
                        'Nature et jardin',
                        'Vie quotidienne',
                      ]
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
              onChanged: (value) => setState(() => category = value!),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: difficulty,
              decoration: const InputDecoration(labelText: 'Difficulté'),
              items: const ['Tous', 'Facile', 'Moyenne', 'Difficile']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => difficulty = value!),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mots personnalisés'),
              value: customWords,
              onChanged: (value) => setState(() => customWords = value),
            ),
            if (customWords) ...[
              TextField(
                controller: civilianController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Mot des Civils'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: undercoverController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Mot des Undercover',
                ),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mr. White gagne en étant dernier'),
              value: mrWhiteLast,
              onChanged: (value) => setState(() => mrWhiteLast = value),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed:
                  !valid ||
                      (customWords &&
                          (civilianController.text.trim().isEmpty ||
                              undercoverController.text.trim().isEmpty))
                  ? null
                  : () async {
                      final config = GameConfig(
                        playerCount: players,
                        civilianCount: civilians,
                        undercoverCount: undercover,
                        mrWhiteCount: white,
                        category: category,
                        difficulty: difficulty,
                        allowMrWhiteLastPlayer: mrWhiteLast,
                      );
                      final service = context.read<GameService>();
                      service.setConfig(config);
                      if (!mounted) return;
                      WordPair? customPair;
                      if (customWords) {
                        customPair = WordPair(
                          civilianWord: civilianController.text.trim(),
                          undercoverWord: undercoverController.text.trim(),
                          category: 'Personnalisée',
                        );
                      }
                      if (!context.mounted) return;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              PlayerNamesScreen(customPair: customPair),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppTheme.violet,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text('Saisir les noms des joueurs'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.cyan,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  Widget _roleCounter(
    String label,
    int value,
    Color color,
    IconData icon,
    VoidCallback? minus, [
    VoidCallback? plus,
  ]) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          if (minus != null)
            IconButton(
              onPressed: minus,
              icon: const Icon(Icons.remove_circle_outline),
            ),
          Text(
            '$value',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          if (plus != null)
            IconButton(
              onPressed: plus,
              icon: const Icon(Icons.add_circle_outline),
            ),
        ],
      ),
    ),
  );
}
