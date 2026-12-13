import 'dart:math';

import 'package:flutter/material.dart';

import '../apparence.dart';
import '../composants.dart';
import '../etat.dart';
import '../logique.dart';
import '../modele.dart';

/// Une série d'entraînement : une question à la fois, corrigée tout de suite.
class SessionPage extends StatefulWidget {
  const SessionPage({super.key, required this.titre, required this.questions});

  final String titre;
  final List<Question> questions;

  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> {
  final _r = Random();
  late final List<List<int>> _ordres = [for (final q in widget.questions) ordreChoix(q, _r)];
  final _resultats = <Question, bool>{};
  final _defilement = ScrollController();
  int _i = 0;
  Set<int> _choix = {};
  bool _corrige = false;
  bool _revele = false;
  bool _fini = false;

  Question get _q => widget.questions[_i];

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  void _valider(bool juste) {
    Etat.of(context).noter(_q, juste);
    setState(() {
      _resultats[_q] = juste;
      _corrige = true;
    });
  }

  void _suivante() {
    setState(() {
      if (_i + 1 >= widget.questions.length) {
        _fini = true;
      } else {
        _i++;
        _choix = {};
        _corrige = false;
        _revele = false;
      }
    });
    if (_defilement.hasClients) _defilement.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.questions.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titre),
        bottom: _fini
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(28),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(children: [
                    Expanded(child: BarreProgres(valeur: (_i + (_corrige ? 1 : 0)) / n)),
                    const SizedBox(width: 12),
                    Text('${_i + 1} / $n', style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
              ),
      ),
      body: SafeArea(child: _fini ? _bilan(context) : _question(context)),
    );
  }

  Widget _question(BuildContext context) {
    final q = _q;
    final t = Theme.of(context).textTheme;
    final corps = <Widget>[
      Enonce(q.enonce),
      const SizedBox(height: 6),
    ];
    if (q.estQcm) {
      if (q.multiple) {
        corps.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            const Icon(Icons.checklist, size: 18, color: Couleurs.texte2),
            const SizedBox(width: 6),
            Flexible(child: Text('Plusieurs réponses possibles', style: t.bodySmall)),
          ]),
        ));
      }
      final multiple = q.multiple;
      for (final i in _ordres[_i]) {
        EtatChoix e;
        if (!_corrige) {
          e = _choix.contains(i) ? EtatChoix.choisi : EtatChoix.libre;
        } else if (q.reponses.contains(i)) {
          e = _choix.contains(i) ? EtatChoix.juste : EtatChoix.oublie;
        } else {
          e = _choix.contains(i) ? EtatChoix.faux : EtatChoix.neutre;
        }
        corps.add(Proposition(
          texte: q.choix[i],
          etat: e,
          multiple: multiple,
          onTap: _corrige
              ? null
              : () => setState(() {
                    if (multiple) {
                      _choix.contains(i) ? _choix.remove(i) : _choix.add(i);
                    } else {
                      _choix = {i};
                    }
                  }),
        ));
      }
      if (_corrige) corps.addAll([const SizedBox(height: 8), Correction(question: q, juste: _resultats[q])]);
    } else {
      if (!_revele) {
        corps.add(const Encadre(icone: Icons.edit_note, texte: "Formule ta réponse dans ta tête ou sur une feuille, puis compare avec le corrigé."));
      } else {
        corps.addAll([
          Carte(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.task_alt, color: Couleurs.primaire, size: 20),
                const SizedBox(width: 8),
                Flexible(child: Text('Réponse attendue', style: t.titleMedium?.copyWith(color: Couleurs.primaire))),
              ]),
              const SizedBox(height: 8),
              Enonce(q.reponse ?? ''),
            ]),
          ),
          const SizedBox(height: 10),
          if (_corrige) Correction(question: q, juste: _resultats[q]) else Correction(question: q),
        ]);
      }
    }

    Widget bas;
    if (!q.estQcm && !_revele) {
      bas = FilledButton.icon(onPressed: () => setState(() => _revele = true), icon: const Icon(Icons.visibility_outlined), label: const Text('Voir la réponse'));
    } else if (!q.estQcm && !_corrige) {
      bas = Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _valider(false), icon: const Icon(Icons.replay), label: const Text('À revoir'))),
        const SizedBox(width: 12),
        Expanded(child: FilledButton.icon(onPressed: () => _valider(true), icon: const Icon(Icons.check), label: const Text('Je savais'))),
      ]);
    } else if (!_corrige) {
      bas = FilledButton(onPressed: _choix.isEmpty ? null : () => _valider(corriger(q, _choix) == Issue.juste), child: const Text('Valider'));
    } else {
      final derniere = _i + 1 >= widget.questions.length;
      bas = FilledButton.icon(
        onPressed: _suivante,
        icon: Icon(derniere ? Icons.flag_outlined : Icons.arrow_forward),
        label: Text(derniere ? 'Voir le bilan' : 'Question suivante'),
      );
    }

    return Column(children: [
      Expanded(
        child: ListView(controller: _defilement, padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: corps),
      ),
      Container(
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Couleurs.bord))),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: SizedBox(width: double.infinity, child: bas),
      ),
    ]);
  }

  Widget _bilan(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final justes = _resultats.values.where((v) => v).length;
    final ratees = [for (final e in _resultats.entries) if (!e.value) e.key];
    final total = _resultats.length;
    final message = total == 0
        ? 'Aucune question faite.'
        : justes == total
            ? 'Tout est juste. Ces questions reviendront plus tard, pour vérifier que tu les retiens.'
            : justes / total >= 0.7
                ? "Bon travail. Reprends les questions ratées tant qu'elles sont fraîches."
                : 'Ces questions reviendront en priorité lors de tes prochaines séries.';
    return ListView(padding: const EdgeInsets.all(20), children: [
      Carte(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Bilan de la série', style: t.titleMedium?.copyWith(color: Couleurs.texte2)),
          const SizedBox(height: 6),
          Text('$justes / $total', style: t.headlineMedium),
          const SizedBox(height: 10),
          BarreProgres(valeur: total == 0 ? 0 : justes / total),
          const SizedBox(height: 12),
          Text(message, style: t.bodyLarge),
        ]),
      ),
      if (ratees.isNotEmpty) ...[
        const TitreSection('À revoir'),
        for (final q in ratees)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Carte(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(q.enonce, style: t.bodyLarge, maxLines: 4, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                if (q.estQcm)
                  for (final r in q.reponses)
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.check_circle, size: 18, color: Couleurs.juste),
                      const SizedBox(width: 8),
                      Expanded(child: Text(q.choix[r], style: t.bodyMedium)),
                    ]),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
            builder: (_) => SessionPage(titre: 'Mes erreurs', questions: ratees..shuffle()),
          )),
          icon: const Icon(Icons.replay),
          label: Text('Refaire les ${ratees.length} erreurs'),
        ),
      ],
      const SizedBox(height: 10),
      OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Terminer')),
    ]);
  }
}
