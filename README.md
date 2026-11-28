# Undercover

Jeu mobile Flutter de bluff et de deduction pour 3 a 20 joueurs reunis autour d'un seul appareil. Les roles et mots restent locaux au telephone.

## Demarrage

Prerequis : Flutter 3.47 ou plus recent, Android Studio pour Android, et macOS/Xcode pour compiler la version iOS.

```powershell
flutter pub get
flutter run
```

## Jouer une partie

1. Choisissez le nombre de joueurs, les roles et les mots.
2. Saisissez les noms des participants.
3. Chaque joueur regarde son role en prive, puis masque sa carte.
4. Donnez les indices a voix haute, puis discutez.
5. Le groupe choisit ensemble une cible sur l'ecran de vote.
6. Confirmez l'elimination : le nom et le role de la cible sont reveles.
7. Mr. White peut tenter de deviner le mot des Civils.

## Tests

```powershell
flutter test
flutter analyze
```

## Android

Lancer sur appareil ou emulateur :

```powershell
flutter run
```

Generer l'APK de production :

```powershell
flutter build apk --release
```

Le fichier se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.

## iOS

Depuis macOS, ouvrez le projet dans Xcode pour configurer la signature :

```bash
flutter build ios --release
open ios/Runner.xcworkspace
```

## Organisation et dependances

- `lib/models` : joueurs, configuration et etat de partie
- `lib/services` : distribution des roles, mots et regles
- `lib/screens` : ecrans du jeu
- `lib/theme` : identite visuelle
- `assets/words.json` : base locale de paires de mots, hors ligne
- `assets/app_icon.png` : image source modifiable pour l'illustration et l'icone de l'application
- Les variantes Android/iOS de l'icone sont generees depuis cette image avec :

```powershell
dart run flutter_launcher_icons
```

- Les autres pictogrammes de l'interface sont des icones vectorielles Flutter (`Icons.*`), modifiables depuis les ecrans dans `lib/screens`.
- `provider` : gestion d'etat (licence MIT)
- `cupertino_icons` : icones iOS (licence MIT)
- `flutter_launcher_icons` : generation des icones natives (licence MIT)
