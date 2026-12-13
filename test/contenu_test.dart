import 'dart:io';

import 'package:ares/apparence.dart';
import 'package:ares/logique.dart';
import 'package:ares/modele.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ces tests protègent le contenu : quiconque ajoute des questions les fait passer avant de publier.
Contenu chargerDepuisDisque() {
  final fichiers = <String, String>{};
  for (final f in Directory('assets/questions').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
    final nom = f.uri.pathSegments.last;
    fichiers[nom.substring(0, nom.length - 5)] = f.readAsStringSync();
  }
  return Contenu.depuisTextes(File('assets/contenu.json').readAsStringSync(), fichiers);
}

void main() {
  final c = chargerDepuisDisque();

  test('le contenu se charge et contient des questions', () {
    expect(c.sources, isNotEmpty);
    expect(c.questions.length, greaterThan(100));
  });

  test('chaque identifiant est unique', () {
    final vus = <String>{};
    for (final q in c.questions) {
      expect(vus.add(q.id), isTrue, reason: 'identifiant en double : ${q.id}');
    }
  });

  test('chaque thème existe et chaque icône est connue', () {
    for (final t in c.themes) {
      expect(iconesThemes.containsKey(t.icone), isTrue, reason: 'icône inconnue : ${t.icone}');
    }
    for (final q in c.questions) {
      expect(c.theme(q.theme), isNotNull, reason: '${q.id} : thème inconnu ${q.theme}');
    }
  });

  test('chaque QCM a des propositions et des réponses valides', () {
    for (final q in c.questions) {
      expect(q.enonce.trim(), isNotEmpty, reason: q.id);
      expect(q.type, anyOf('qcm', 'ouverte'), reason: q.id);
      if (q.estQcm) {
        expect(q.choix.length, greaterThanOrEqualTo(2), reason: q.id);
        expect(q.reponses, isNotEmpty, reason: q.id);
        expect(q.reponses.toSet().length, q.reponses.length, reason: '${q.id} : réponse répétée');
        for (final r in q.reponses) {
          expect(r >= 0 && r < q.choix.length, isTrue, reason: '${q.id} : réponse $r hors des propositions');
        }
        expect(q.choix.map((x) => x.trim().toLowerCase()).toSet().length, q.choix.length, reason: '${q.id} : propositions en double');
      } else {
        expect(q.reponse?.trim(), isNotEmpty, reason: '${q.id} : question ouverte sans réponse');
      }
      expect(q.corrige, anyOf('officiel', 'ares', 'notes'), reason: q.id);
    }
  });

  test('le contenu ne contient pas de restes de mise en page', () {
    final suspect = RegExp(r'\\(textbf|texttt|item)|[\x00-\x08\x0b\x0c\x0e-\x1f\ufffd]');
    for (final q in c.questions) {
      for (final s in [q.enonce, ...q.choix, q.explication ?? '', q.reponse ?? '']) {
        expect(suspect.hasMatch(s), isFalse, reason: '${q.id} : « $s »');
      }
    }
  });

  test('les formats d\'examen sont réalisables', () {
    final admises = c.questions.where(admiseEnExamen).length;
    for (final f in c.formats) {
      expect(f.questions, lessThanOrEqualTo(admises), reason: f.id);
      expect(f.minutes, greaterThan(0));
    }
  });
}
