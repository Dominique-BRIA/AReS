import 'dart:math';

import 'package:ares/logique.dart';
import 'package:ares/modele.dart';
import 'package:flutter_test/flutter_test.dart';

import 'contenu_test.dart' show chargerDepuisDisque;

void main() {
  final c = chargerDepuisDisque();
  const b = Bareme(bonne: 0.5, mauvaise: -1, absente: 0);

  test('corriger distingue juste, faux et sans réponse', () {
    final q = c.questions.firstWhere((q) => q.estQcm && !q.multiple);
    expect(corriger(q, {}), Issue.absente);
    expect(corriger(q, {q.reponses.first}), Issue.juste);
    final fausse = List.generate(q.choix.length, (i) => i).firstWhere((i) => !q.reponses.contains(i));
    expect(corriger(q, {fausse}), Issue.faux);
  });

  test('une question à plusieurs réponses exige toutes les bonnes et elles seules', () {
    final q = c.questions.firstWhere((q) => q.reponses.length > 1);
    expect(corriger(q, {q.reponses.first}), Issue.faux);
    expect(corriger(q, q.reponses.toSet()), Issue.juste);
  });

  test('le barème du SN 2025 est appliqué', () {
    expect(noter([Issue.juste, Issue.juste, Issue.faux, Issue.absente], b), 0);
    expect(noter(List.filled(20, Issue.juste), b), 10);
  });

  test("l'examen tire le bon nombre de questions, sans doublon ni question à plusieurs réponses", () {
    for (final f in c.formats) {
      final t = tirerExamen(c, f.questions, Random(1));
      expect(t.length, f.questions);
      expect(t.toSet().length, t.length);
      expect(t.every(admiseEnExamen), isTrue);
    }
  });

  test("l'examen respecte à peu près le poids des thèmes", () {
    final t = tirerExamen(c, 40, Random(2));
    final snmp = t.where((q) => q.theme == 'snmp').length;
    final moderne = t.where((q) => q.theme == 'moderne').length;
    expect(snmp, greaterThan(moderne));
  });

  test('une série présente d\'abord les questions jamais vues, puis les ratées', () {
    final pool = c.duTheme('snmp');
    final suivi = {for (final q in pool) q.id: Suivi(vues: 1, bonnes: 1, dernier: true, quand: 1)};
    suivi.remove(pool[0].id);
    suivi[pool[1].id] = Suivi(vues: 1, dernier: false, quand: 1);
    final s = choisirSession(pool, suivi, 2, Random(3));
    expect(s.toSet(), {pool[0], pool[1]});
  });

  test("l'ordre des propositions reste fixe quand une proposition renvoie aux autres", () {
    final q = c.questions.firstWhere((q) => q.ordreFixe);
    expect(ordreChoix(q, Random(4)), List.generate(q.choix.length, (i) => i));
  });

  test('les nombres s\'écrivent à la française', () {
    expect(fr(6.5), '6,5');
    expect(fr(10), '10');
    expect(fr(-1), '-1');
    expect(fr(0.25), '0,25');
  });
}
