import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/word_pair.dart';
import '../services/game_service.dart';
import '../theme/app_theme.dart';

class PlayerNamesScreen extends StatefulWidget {
  const PlayerNamesScreen({super.key, this.customPair});
  final WordPair? customPair;

  @override
  State<PlayerNamesScreen> createState() => _PlayerNamesScreenState();
}

class _PlayerNamesScreenState extends State<PlayerNamesScreen> {
  late List<TextEditingController> controllers;

  @override
  void initState() {
    super.initState();
    final service = context.read<GameService>();
    controllers = List.generate(
      service.config.playerCount,
      (i) => TextEditingController(
        text: service.names.isEmpty ? 'Joueur ${i + 1}' : service.names[i],
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Qui joue ?'), centerTitle: true),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        itemCount: controllers.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.violet.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.badge_rounded,
                        color: AppTheme.gold,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'FICHES DES JOUEURS',
                            style: TextStyle(
                              color: AppTheme.gold,
                              letterSpacing: 1.4,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${controllers.length} agents à identifier'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          final playerIndex = index - 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              controller: controllers[playerIndex],
              decoration: InputDecoration(
                labelText: 'Joueur ${playerIndex + 1}',
                prefixIcon: CircleAvatar(
                  radius: 10,
                  backgroundColor: AppTheme.violet.withValues(alpha: .3),
                  child: Text(
                    '${playerIndex + 1}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: ElevatedButton(
            onPressed: () async {
              for (var i = 0; i < controllers.length; i++) {
                service.setName(i, controllers[i].text);
              }
              await service.startGame(customPair: widget.customPair);
              if (!context.mounted) return;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: AppTheme.violet,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text('Distribuer les rôles'),
          ),
        ),
      ),
    );
  }
}
