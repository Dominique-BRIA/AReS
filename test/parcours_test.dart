import 'package:ares/etat.dart';
import 'package:ares/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'contenu_test.dart' show chargerDepuisDisque;

Future<Etat> etatDeTest() async {
  SharedPreferences.setMockInitialValues({});
  return Etat(chargerDepuisDisque(), await SharedPreferences.getInstance());
}

void main() {
  testWidgets('une série d\'entraînement se joue de bout en bout', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final etat = await etatDeTest();
    await tester.pumpWidget(AresApp(etat: etat));
    await tester.pumpAndSettle();
    expect(find.text('À réviser maintenant'), findsOneWidget);

    await tester.tap(find.text('Faire 10 questions'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i++) {
      final ouverte = find.text('Voir la réponse');
      if (ouverte.evaluate().isNotEmpty) {
        await tester.tap(ouverte);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Je savais'));
      } else {
        await tester.tap(find.byIcon(Icons.radio_button_unchecked).evaluate().isNotEmpty ? find.byIcon(Icons.radio_button_unchecked).first : find.byIcon(Icons.check_box_outline_blank).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Valider'));
      }
      await tester.pumpAndSettle();
      final suite = find.text('Question suivante');
      await tester.ensureVisible(suite.evaluate().isNotEmpty ? suite : find.text('Voir le bilan'));
      await tester.tap(suite.evaluate().isNotEmpty ? suite : find.text('Voir le bilan'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Bilan de la série'), findsOneWidget);
    expect(etat.vues(etat.contenu.questions), 10);
  });

  testWidgets('un examen blanc court se rend et se note', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final etat = await etatDeTest();
    await tester.pumpWidget(AresApp(etat: etat));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Examen blanc').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('SN').first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byIcon(Icons.radio_button_unchecked).first);
    await tester.pump();
    await tester.tap(find.text('Rendre').first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.widgetWithText(FilledButton, 'Rendre'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Résultat'), findsOneWidget);
    expect(etat.historique.length, 1);
    expect(etat.historique.single.absentes, 19);
  });
}
