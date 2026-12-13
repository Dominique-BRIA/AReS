import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'logique.dart';
import 'modele.dart';

class ResultatExamen {
  ResultatExamen({
    required this.quand,
    required this.format,
    required this.note,
    required this.max,
    required this.justes,
    required this.fausses,
    required this.absentes,
  });

  factory ResultatExamen.depuisJson(Map<String, dynamic> j) => ResultatExamen(
        quand: DateTime.parse(j['quand'] as String),
        format: j['format'] as String,
        note: (j['note'] as num).toDouble(),
        max: (j['max'] as num).toDouble(),
        justes: j['justes'] as int,
        fausses: j['fausses'] as int,
        absentes: j['absentes'] as int,
      );

  final DateTime quand;
  final String format;
  final double note;
  final double max;
  final int justes;
  final int fausses;
  final int absentes;

  double get sur20 => max <= 0 ? 0 : note / max * 20;

  Map<String, dynamic> versJson() => {
        'quand': quand.toIso8601String(),
        'format': format,
        'note': note,
        'max': max,
        'justes': justes,
        'fausses': fausses,
        'absentes': absentes,
      };
}

/// Tout ce que l'application retient entre deux ouvertures, enregistré sur le téléphone.
class Etat extends ChangeNotifier {
  Etat(this.contenu, this._prefs) {
    final s = _prefs.getString('suivi');
    if (s != null) {
      (jsonDecode(s) as Map<String, dynamic>).forEach((k, v) => suivi[k] = Suivi.depuisJson(v as Map<String, dynamic>));
    }
    final h = _prefs.getString('historique');
    if (h != null) {
      historique.addAll([for (final r in jsonDecode(h) as List) ResultatExamen.depuisJson(r as Map<String, dynamic>)]);
    }
    final d = _prefs.getString('dateEpreuve');
    dateEpreuve = d == null ? null : DateTime.parse(d);
    libelleEpreuve = _prefs.getString('libelleEpreuve') ?? 'SN';
    final b = _prefs.getString('bareme');
    bareme = b == null ? contenu.bareme : Bareme.depuisJson(jsonDecode(b) as Map<String, dynamic>);
  }

  final Contenu contenu;
  final SharedPreferences _prefs;
  final Map<String, Suivi> suivi = {};
  final List<ResultatExamen> historique = [];
  DateTime? dateEpreuve;
  late String libelleEpreuve;
  late Bareme bareme;

  static Etat of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EtatScope>()!.notifier!;

  void noter(Question q, bool juste) {
    final s = suivi.putIfAbsent(q.id, Suivi.new);
    s.vues++;
    if (juste) s.bonnes++;
    s.dernier = juste;
    s.quand = DateTime.now().millisecondsSinceEpoch;
    _sauverSuivi();
    notifyListeners();
  }

  void noterPlusieurs(Map<Question, bool> resultats) {
    final t = DateTime.now().millisecondsSinceEpoch;
    resultats.forEach((q, juste) {
      final s = suivi.putIfAbsent(q.id, Suivi.new);
      s.vues++;
      if (juste) s.bonnes++;
      s.dernier = juste;
      s.quand = t;
    });
    _sauverSuivi();
    notifyListeners();
  }

  void _sauverSuivi() => _prefs.setString('suivi', jsonEncode(suivi.map((k, v) => MapEntry(k, v.versJson()))));

  /// Part des questions dont la dernière réponse était juste.
  double maitrise(Iterable<Question> qs) {
    var n = 0, ok = 0;
    for (final q in qs) {
      n++;
      if (suivi[q.id]?.dernier == true) ok++;
    }
    return n == 0 ? 0 : ok / n;
  }

  int vues(Iterable<Question> qs) => qs.where((q) => suivi[q.id]?.dernier != null).length;

  List<Question> erreurs(Iterable<Question> qs) => [for (final q in qs) if (suivi[q.id]?.dernier == false) q];

  /// Le thème à réviser en priorité : celui qui pèse le plus aux épreuves et qu'on maîtrise le moins.
  ThemeRevision suggestion() {
    ThemeRevision? meilleur;
    var score = -1.0;
    for (final t in contenu.themes) {
      final s = t.poids * (1 - maitrise(contenu.duTheme(t.id)));
      if (s > score) {
        score = s;
        meilleur = t;
      }
    }
    return meilleur!;
  }

  void enregistrerExamen(ResultatExamen r) {
    historique.add(r);
    _prefs.setString('historique', jsonEncode([for (final h in historique) h.versJson()]));
    notifyListeners();
  }

  void reglerEpreuve(String libelle, DateTime? date) {
    libelleEpreuve = libelle;
    dateEpreuve = date;
    _prefs.setString('libelleEpreuve', libelle);
    if (date == null) {
      _prefs.remove('dateEpreuve');
    } else {
      _prefs.setString('dateEpreuve', date.toIso8601String());
    }
    notifyListeners();
  }

  void reglerBareme(Bareme b) {
    bareme = b;
    _prefs.setString('bareme', jsonEncode(b.versJson()));
    notifyListeners();
  }

  void baremeParDefaut() {
    bareme = contenu.bareme;
    _prefs.remove('bareme');
    notifyListeners();
  }

  void reinitialiser() {
    suivi.clear();
    historique.clear();
    _prefs.remove('suivi');
    _prefs.remove('historique');
    notifyListeners();
  }
}

class EtatScope extends InheritedNotifier<Etat> {
  const EtatScope({super.key, required Etat etat, required super.child}) : super(notifier: etat);
}
