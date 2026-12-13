import 'dart:convert';

import 'package:flutter/services.dart';

/// Points gagnés ou perdus par question lors d'un examen blanc.
class Bareme {
  const Bareme({required this.bonne, required this.mauvaise, required this.absente});

  factory Bareme.depuisJson(Map<String, dynamic> j) => Bareme(
        bonne: (j['bonne'] as num).toDouble(),
        mauvaise: (j['mauvaise'] as num).toDouble(),
        absente: (j['absente'] as num).toDouble(),
      );

  final double bonne;
  final double mauvaise;
  final double absente;

  Map<String, dynamic> versJson() => {'bonne': bonne, 'mauvaise': mauvaise, 'absente': absente};
}

class ThemeRevision {
  ThemeRevision.depuisJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        titre = j['titre'] as String,
        description = j['description'] as String,
        icone = j['icone'] as String,
        poids = (j['poids'] as num).toDouble();

  final String id;
  final String titre;
  final String description;
  final String icone;

  /// Importance du thème aux épreuves : sert aux suggestions et au tirage des examens blancs.
  final double poids;
}

class FormatExamen {
  FormatExamen.depuisJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        titre = j['titre'] as String,
        description = j['description'] as String,
        questions = j['questions'] as int,
        minutes = j['minutes'] as int;

  final String id;
  final String titre;
  final String description;
  final int questions;
  final int minutes;
}

/// Un fichier de questions : une épreuve, un exposé ou le cours.
class Source {
  Source(this.id, Map<String, dynamic> j)
      : titre = j['titre'] as String,
        categorie = j['categorie'] as String,
        annee = j['annee'] as int,
        remarque = j['remarque'] as String?;

  final String id;
  final String titre;
  final String categorie;
  final int annee;
  final String? remarque;
  final List<Question> questions = [];
}

class Question {
  Question.depuisJson(Map<String, dynamic> j, this.source)
      : id = j['id'] as String,
        theme = j['theme'] as String,
        type = j['type'] as String,
        enonce = j['enonce'] as String,
        choix = ((j['choix'] as List?) ?? const []).cast<String>(),
        reponses = ((j['reponses'] as List?) ?? const []).cast<int>(),
        reponse = j['reponse'] as String?,
        explication = j['explication'] as String?,
        prudence = j['prudence'] as String?,
        detail = j['detail'] as String?,
        corrige = (j['corrige'] as String?) ?? 'officiel',
        ordreFixe = (j['ordreFixe'] as bool?) ?? false,
        plusieurs = (j['plusieurs'] as bool?) ?? false;

  final String id;
  final String theme;

  /// « qcm » ou « ouverte ».
  final String type;
  final String enonce;
  final List<String> choix;
  final List<int> reponses;

  /// Réponse modèle d'une question ouverte.
  final String? reponse;
  final String? explication;

  /// Avertissement quand le corrigé est discutable.
  final String? prudence;
  final String? detail;

  /// « officiel », « ares » (établi par l'application) ou « notes » (notes d'étudiant vérifiées).
  final String corrige;
  final bool ordreFixe;

  /// Vrai quand l'énoncé annonce que plusieurs réponses peuvent être justes, même s'il n'y en a qu'une.
  final bool plusieurs;
  final Source source;

  bool get estQcm => type == 'qcm';
  bool get multiple => plusieurs || reponses.length > 1;

  String get origine => detail == null ? source.titre : '${source.titre}, $detail';
}

class Contenu {
  Contenu._(this.themes, this.formats, this.bareme, this.sources);

  /// Construit le contenu à partir de contenu.json et des fichiers de questions (nom → texte JSON).
  factory Contenu.depuisTextes(String contenu, Map<String, String> fichiers) {
    final j = jsonDecode(contenu) as Map<String, dynamic>;
    final sources = <Source>[];
    final noms = fichiers.keys.toList()..sort();
    for (final nom in noms) {
      final f = jsonDecode(fichiers[nom]!) as Map<String, dynamic>;
      final s = Source(nom, f);
      for (final q in f['questions'] as List) {
        s.questions.add(Question.depuisJson(q as Map<String, dynamic>, s));
      }
      sources.add(s);
    }
    return Contenu._(
      [for (final t in j['themes'] as List) ThemeRevision.depuisJson(t as Map<String, dynamic>)],
      [for (final e in j['examens'] as List) FormatExamen.depuisJson(e as Map<String, dynamic>)],
      Bareme.depuisJson(j['bareme'] as Map<String, dynamic>),
      sources,
    );
  }

  static const dossier = 'assets/questions/';

  /// Charge tout fichier JSON déposé dans assets/questions : en ajouter un ne demande aucun code.
  static Future<Contenu> charger(AssetBundle bundle) async {
    final manifeste = await AssetManifest.loadFromAssetBundle(bundle);
    final fichiers = <String, String>{};
    for (final a in manifeste.listAssets()) {
      if (a.startsWith(dossier) && a.endsWith('.json')) {
        fichiers[a.substring(dossier.length, a.length - 5)] = await bundle.loadString(a);
      }
    }
    return Contenu.depuisTextes(await bundle.loadString('assets/contenu.json'), fichiers);
  }

  final List<ThemeRevision> themes;
  final List<FormatExamen> formats;
  final Bareme bareme;
  final List<Source> sources;

  late final List<Question> questions = [for (final s in sources) ...s.questions];
  late final Map<String, Question> parId = {for (final q in questions) q.id: q};

  ThemeRevision? theme(String id) {
    for (final t in themes) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<Question> duTheme(String id) => [for (final q in questions) if (q.theme == id) q];
}
