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
        itemCount: controllers.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextField(
            controller: controllers[index],
            decoration: InputDecoration(
              labelText: 'Joueur ${index + 1}',
              prefixIcon: CircleAvatar(
                radius: 10,
                backgroundColor: AppTheme.violet.withValues(alpha: .3),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
        ),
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
