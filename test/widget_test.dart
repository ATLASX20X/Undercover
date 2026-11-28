// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ombre_des_mots/app.dart';
import 'package:ombre_des_mots/services/game_service.dart';

void main() {
  testWidgets('Home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GameService(),
        child: const UndercoverApp(),
      ),
    );
    expect(find.text('UNDERCOVER'), findsOneWidget);
    expect(find.text('Lancer une partie'), findsOneWidget);
  });
}
