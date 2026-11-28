class WordPair {
  const WordPair({
    required this.civilianWord,
    required this.undercoverWord,
    required this.category,
    this.difficulty = 'Moyenne',
  });

  final String civilianWord;
  final String undercoverWord;
  final String category;
  final String difficulty;
}
