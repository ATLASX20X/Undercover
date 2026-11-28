import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/word_pair.dart';

class WordService {
  List<WordPair>? _pairs;
  final List<String> _recentPairs = [];

  Future<List<WordPair>> loadWords() async {
    if (_pairs != null) return _pairs!;
    final jsonText = await rootBundle.loadString('assets/words.json');
    final decoded = jsonDecode(jsonText) as List<dynamic>;
    _pairs = decoded
        .map(
          (item) => WordPair(
            civilianWord: item['civilianWord'] as String,
            undercoverWord: item['undercoverWord'] as String,
            category: item['category'] as String,
            difficulty: item['difficulty'] as String,
          ),
        )
        .toList();
    return _pairs!;
  }

  Future<WordPair> randomPair({
    String category = 'Toutes',
    String difficulty = 'Tous',
  }) async {
    final all = await loadWords();
    var candidates = all.where((pair) {
      final categoryOk = category == 'Toutes' || pair.category == category;
      final difficultyOk =
          difficulty == 'Tous' || pair.difficulty == difficulty;
      return categoryOk && difficultyOk;
    }).toList();
    candidates = candidates
        .where(
          (pair) => !_recentPairs.contains(
            '${pair.civilianWord}|${pair.undercoverWord}',
          ),
        )
        .toList();
    candidates = candidates.isEmpty ? all : candidates;
    candidates.shuffle();
    final selected = candidates.first;
    _recentPairs.add('${selected.civilianWord}|${selected.undercoverWord}');
    if (_recentPairs.length > 10) _recentPairs.removeAt(0);
    return selected;
  }
}
