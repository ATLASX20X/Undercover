enum PlayerRole { civilian, undercover, mrWhite }

class Player {
  Player({
    required this.id,
    required this.name,
    this.role = PlayerRole.civilian,
    this.secretWord,
    this.isAlive = true,
  });

  final int id;
  String name;
  PlayerRole role;
  String? secretWord;
  bool isAlive;
  bool hasVoted = false;

  String get roleLabel => switch (role) {
    PlayerRole.civilian => 'Civil',
    PlayerRole.undercover => 'Undercover',
    PlayerRole.mrWhite => 'Mr. White',
  };
}
