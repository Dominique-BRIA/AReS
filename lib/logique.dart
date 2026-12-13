import 'dart:math';

import 'package:flutter/foundation.dart';

import 'modele.dart';

/// Ce que l'élève sait d'une question.
class Suivi {
  Suivi({this.vues = 0, this.bonnes = 0, this.dernier, this.quand = 0});

  factory Suivi.depuisJson(Map<String, dynamic> j) => Suivi(
        vues: j['v'] as int,
        bonnes: j['b'] as int,
        dernier: j['d'] as bool?,
        quand: j['t'] as int,
      );

  int vues;
  int bonnes;

  /// Résultat de la dernière tentative ; null si jamais vue.
  bool? dernier;
  int quand;

  Map<String, dynamic> versJson() => {'v': vues, 'b': bonnes, 'd': dernier, 't': quand};
}

enum Issue { juste, faux, absente }

Issue corriger(Question q, Set<int> choisis) {
  if (choisis.isEmpty) return Issue.absente;
  return setEquals(choisis, q.reponses.toSet()) ? Issue.juste : Issue.faux;
}

double noter(Iterable<Issue> issues, Bareme b) {
  var n = 0.0;
  for (final i in issues) {
    n += switch (i) { Issue.juste => b.bonne, Issue.faux => b.mauvaise, Issue.absente => b.absente };
  }
  return n;
}

/// Ordre d'affichage des propositions : mélangé, sauf quand une proposition renvoie aux autres.
List<int> ordreChoix(Question q, Random r) {
  final o = List<int>.generate(q.choix.length, (i) => i);
  if (!q.ordreFixe && q.choix.length > 2) o.shuffle(r);
  return o;
}

/// Priorité de révision : jamais vue, puis ratée, puis peu réussie, puis ancienne.
int priorite(Suivi? s) {
  if (s == null || s.dernier == null) return 0;
  if (s.dernier == false) return 1;
  return 2 + min(s.bonnes, 3);
}

List<Question> choisirSession(List<Question> pool, Map<String, Suivi> suivi, int n, Random r) {
  final l = [...pool]..shuffle(r);
  l.sort((a, b) {
    final c = priorite(suivi[a.id]).compareTo(priorite(suivi[b.id]));
    if (c != 0) return c;
    return (suivi[a.id]?.quand ?? 0).compareTo(suivi[b.id]?.quand ?? 0);
  });
  return l.take(n).toList()..shuffle(r);
}

/// Questions admises en examen blanc : QCM à une seule bonne réponse, comme aux vraies épreuves.
bool admiseEnExamen(Question q) => q.estQcm && !q.multiple;

/// Tire n questions en respectant le poids de chaque thème (méthode du plus fort reste).
List<Question> tirerExamen(Contenu c, int n, Random r) {
  final par = <String, List<Question>>{};
  for (final q in c.questions.where(admiseEnExamen)) {
    par.putIfAbsent(q.theme, () => []).add(q);
  }
  for (final l in par.values) {
    l.shuffle(r);
  }
  final actifs = [for (final t in c.themes) if (t.poids > 0 && (par[t.id]?.isNotEmpty ?? false)) t];
  final total = actifs.fold<double>(0, (s, t) => s + t.poids);
  final quota = <String, int>{};
  final restes = <MapEntry<String, double>>[];
  for (final t in actifs) {
    final exact = n * t.poids / total;
    quota[t.id] = exact.floor();
    restes.add(MapEntry(t.id, exact - exact.floor()));
  }
  restes.sort((a, b) => b.value.compareTo(a.value));
  var manque = n - quota.values.fold(0, (s, v) => s + v);
  for (final e in restes) {
    if (manque <= 0) break;
    quota[e.key] = quota[e.key]! + 1;
    manque--;
  }
  final tirage = <Question>[];
  for (final t in actifs) {
    tirage.addAll(par[t.id]!.take(quota[t.id]!));
  }
  if (tirage.length < n) {
    final reste = [for (final l in par.values) ...l]..removeWhere(tirage.contains);
    reste.shuffle(r);
    tirage.addAll(reste.take(n - tirage.length));
  }
  return tirage..shuffle(r);
}

/// Écrit un nombre à la française : 6,5 et non 6.5.
String fr(double x) {
  final t = x == x.roundToDouble() ? x.toStringAsFixed(0) : x.toStringAsFixed(2).replaceAll(RegExp(r'0$'), '');
  return t.replaceAll('.', ',');
}
