import 'package:flutter_test/flutter_test.dart';
import 'package:ombre_des_mots/services/word_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads the expanded local word database', () async {
    final pairs = await WordService().loadWords();

    expect(pairs.length, greaterThanOrEqualTo(312));
    expect(
      pairs.map((pair) => pair.category).toSet(),
      containsAll(const [
        'Nourriture',
        'Boissons',
        'Animaux',
        'Transport',
        'Sports',
        'Pays et villes',
        'Technologie',
        'Objets',
        'Musique',
        'Maison',
        'Loisirs',
        'Voyage',
      ]),
    );
    expect(
      pairs.any(
        (pair) =>
            pair.civilianWord == 'Pizza' && pair.undercoverWord == 'Quiche',
      ),
      isTrue,
    );
  });

  test('random selection respects category and difficulty filters', () async {
    final pair = await WordService().randomPair(
      category: 'Boissons',
      difficulty: 'Facile',
    );

    expect(pair.category, 'Boissons');
    expect(pair.difficulty, 'Facile');
  });
}
