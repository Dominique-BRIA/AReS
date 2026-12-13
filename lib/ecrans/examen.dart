import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../apparence.dart';
import '../composants.dart';
import '../etat.dart';
import '../logique.dart';
import '../modele.dart';

/// Choix du format de l'examen blanc.
class ExamenAccueil extends StatelessWidget {
  const ExamenAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    final etat = Etat.of(context);
    final t = Theme.of(context).textTheme;
    final b = etat.bareme;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      Text("Les conditions de l'épreuve : temps limité, aucune correction avant la fin, et la note négative.", style: t.bodyLarge),
      const SizedBox(height: 14),
      Encadre(
        icone: Icons.balance_outlined,
        titre: 'Barème',
        texte: 'Bonne réponse : ${_signe(b.bonne)}. Mauvaise réponse : ${_signe(b.mauvaise)}. Sans réponse : ${_signe(b.absente)}.'
            '${b.mauvaise < 0 ? "\nQuand tu hésites, « Je ne réponds pas » peut te faire gagner des points." : ""}',
      ),
      const TitreSection('Choisis un format'),
      for (final f in etat.contenu.formats)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Carte(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ExamenPage(format: f))),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: Couleurs.primaireClair, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.timer_outlined, color: Couleurs.primaire),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(f.titre, style: t.titleMedium),
                  Text('${f.description} · ${f.minutes} min', style: t.bodySmall),
                ]),
              ),
              const Icon(Icons.chevron_right, color: Couleurs.texte2),
            ]),
          ),
        ),
      if (etat.historique.isNotEmpty) ...[
        const TitreSection('Tes derniers examens'),
        Carte(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: [
            for (final h in etat.historique.reversed.take(6))
              ListTile(
                leading: const Icon(Icons.history),
                title: Text('${fr(h.note)} / ${fr(h.max)}  ·  ${fr(_arrondi(h.sur20))} sur 20'),
                subtitle: Text('${h.format} · ${_date(h.quand)} · ${h.fausses} erreur${h.fausses > 1 ? 's' : ''}, ${h.absentes} sans réponse'),
              ),
          ]),
        ),
      ],
    ]);
  }
}

String _signe(double x) => x > 0 ? '+${fr(x)}' : fr(x);
double _arrondi(double x) => (x * 4).round() / 4;
String _date(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

class ExamenPage extends StatefulWidget {
  const ExamenPage({super.key, required this.format});

  final FormatExamen format;

  @override
  State<ExamenPage> createState() => _ExamenPageState();
}

class _ExamenPageState extends State<ExamenPage> {
  final _r = Random();
  List<Question> _qs = [];
  late List<List<int>> _ordres;
  late List<Set<int>> _choix;
  late Duration _reste;
  Timer? _minuteur;
  int _i = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_qs.isNotEmpty) return;
    _qs = tirerExamen(Etat.of(context).contenu, widget.format.questions, _r);
    _ordres = [for (final q in _qs) ordreChoix(q, _r)];
    _choix = [for (final _ in _qs) <int>{}];
    _reste = Duration(minutes: widget.format.minutes);
    _minuteur = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _reste -= const Duration(seconds: 1));
      if (_reste <= Duration.zero) _rendre();
    });
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    super.dispose();
  }

  void _rendre() {
    _minuteur?.cancel();
    final etat = Etat.of(context);
    final issues = [for (var k = 0; k < _qs.length; k++) corriger(_qs[k], _choix[k])];
    final b = etat.bareme;
    final r = ResultatExamen(
      quand: DateTime.now(),
      format: widget.format.titre,
      note: noter(issues, b),
      max: _qs.length * b.bonne,
      justes: issues.where((i) => i == Issue.juste).length,
      fausses: issues.where((i) => i == Issue.faux).length,
      absentes: issues.where((i) => i == Issue.absente).length,
    );
    etat.enregistrerExamen(r);
    etat.noterPlusieurs({
      for (var k = 0; k < _qs.length; k++)
        if (issues[k] != Issue.absente) _qs[k]: issues[k] == Issue.juste,
    });
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => ResultatPage(resultat: r, questions: _qs, choix: _choix, issues: issues, bareme: b),
    ));
  }

  Future<void> _confirmerRendre() async {
    final vides = _choix.where((c) => c.isEmpty).length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Rendre la copie ?'),
        content: Text(vides == 0 ? 'Tu as répondu à toutes les questions.' : '$vides question${vides > 1 ? 's restent' : ' reste'} sans réponse.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Continuer')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Rendre')),
        ],
      ),
    );
    if (ok == true && mounted) _rendre();
  }

  Future<void> _confirmerAbandon() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Abandonner l'examen ?"),
        content: const Text("Tes réponses ne seront pas notées."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Continuer')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Abandonner')),
        ],
      ),
    );
    if (ok == true && mounted) Navigator.of(context).pop();
  }

  void _vueEnsemble() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Wrap(spacing: 10, runSpacing: 10, children: [
            for (var k = 0; k < _qs.length; k++)
              SizedBox(
                width: 48,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                    backgroundColor: _choix[k].isEmpty ? Colors.white : Couleurs.primaireClair,
                    side: BorderSide(color: k == _i ? Couleurs.primaire : Couleurs.bord, width: k == _i ? 2 : 1),
                  ),
                  onPressed: () {
                    Navigator.pop(c);
                    setState(() => _i = k);
                  },
                  child: Text('${k + 1}'),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final q = _qs[_i];
    final faites = _choix.where((c) => c.isNotEmpty).length;
    final presse = _reste.inMinutes < 5;
    final mm = _reste.inMinutes.toString().padLeft(2, '0');
    final ss = (_reste.inSeconds % 60).toString().padLeft(2, '0');
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (fait, _) {
        if (!fait) _confirmerAbandon();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Row(children: [
            Icon(Icons.timer_outlined, color: presse ? Couleurs.faux : Couleurs.texte2, size: 22),
            const SizedBox(width: 6),
            Text('$mm:$ss', style: TextStyle(color: presse ? Couleurs.faux : Couleurs.texte, fontFeatures: const [FontFeature.tabularFigures()])),
          ]),
          actions: [
            IconButton(onPressed: _vueEnsemble, icon: const Icon(Icons.grid_view_outlined), tooltip: "Vue d'ensemble"),
            Padding(padding: const EdgeInsets.only(right: 8), child: TextButton(onPressed: _confirmerRendre, child: const Text('Rendre'))),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(28),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(children: [
                Expanded(child: BarreProgres(valeur: faites / _qs.length)),
                const SizedBox(width: 12),
                Text('Question ${_i + 1} / ${_qs.length}', style: t.bodySmall),
              ]),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
                Enonce(q.enonce),
                const SizedBox(height: 6),
                for (final i in _ordres[_i])
                  Proposition(
                    texte: q.choix[i],
                    etat: _choix[_i].contains(i) ? EtatChoix.choisi : EtatChoix.libre,
                    multiple: false,
                    onTap: () => setState(() => _choix[_i] = _choix[_i].contains(i) ? {} : {i}),
                  ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _choix[_i].isEmpty ? null : () => setState(() => _choix[_i] = {}),
                    icon: const Icon(Icons.do_not_disturb_on_outlined),
                    label: const Text('Je ne réponds pas'),
                  ),
                ),
              ]),
            ),
            Container(
              decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Couleurs.bord))),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _i == 0 ? null : () => setState(() => _i--),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Précédente'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _i + 1 < _qs.length
                      ? FilledButton.icon(onPressed: () => setState(() => _i++), icon: const Icon(Icons.arrow_forward), label: const Text('Suivante'))
                      : FilledButton.icon(onPressed: _confirmerRendre, icon: const Icon(Icons.done_all), label: const Text('Rendre')),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class ResultatPage extends StatelessWidget {
  const ResultatPage({super.key, required this.resultat, required this.questions, required this.choix, required this.issues, required this.bareme});

  final ResultatExamen resultat;
  final List<Question> questions;
  final List<Set<int>> choix;
  final List<Issue> issues;
  final Bareme bareme;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final r = resultat;
    final perte = r.fausses * (bareme.absente - bareme.mauvaise);
    final conseil = r.fausses == 0
        ? 'Aucune erreur : ta prudence a payé.'
        : perte > 0
            ? 'Tes ${r.fausses} erreur${r.fausses > 1 ? 's' : ''} t\'ont coûté ${fr(perte)} point${perte > 1 ? 's' : ''} par rapport à une abstention. '
                'En ne répondant qu\'aux questions sûres, tu aurais pu viser ${fr(r.note + perte)} / ${fr(r.max)}.'
            : 'Une erreur ne coûte rien de plus qu\'une absence avec ce barème : réponds à tout.';
    return Scaffold(
      appBar: AppBar(title: const Text('Résultat')),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          Carte(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.format, style: t.titleMedium?.copyWith(color: Couleurs.texte2)),
              const SizedBox(height: 4),
              Text('${fr(r.note)} / ${fr(r.max)}', style: t.headlineMedium),
              Text('soit ${fr(_arrondi(r.sur20))} sur 20', style: t.bodyLarge?.copyWith(color: Couleurs.texte2)),
              const SizedBox(height: 16),
              Row(children: [
                _Compte(icone: Icons.check_circle, couleur: Couleurs.juste, n: r.justes, libelle: 'justes'),
                _Compte(icone: Icons.cancel, couleur: Couleurs.faux, n: r.fausses, libelle: 'fausses'),
                _Compte(icone: Icons.do_not_disturb_on_outlined, couleur: Couleurs.texte2, n: r.absentes, libelle: 'sans réponse'),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          Encadre(icone: Icons.insights_outlined, titre: 'Ce que ça t\'apprend', texte: conseil),
          const TitreSection('Correction'),
          for (var k = 0; k < questions.length; k++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Carte(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    leading: Icon(
                      switch (issues[k]) { Issue.juste => Icons.check_circle, Issue.faux => Icons.cancel, Issue.absente => Icons.do_not_disturb_on_outlined },
                      color: switch (issues[k]) { Issue.juste => Couleurs.juste, Issue.faux => Couleurs.faux, Issue.absente => Couleurs.texte2 },
                    ),
                    title: Text('${k + 1}. ${questions[k].enonce}', maxLines: 2, overflow: TextOverflow.ellipsis, style: t.bodyMedium),
                    childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    children: [
                      Enonce(questions[k].enonce),
                      const SizedBox(height: 6),
                      for (var i = 0; i < questions[k].choix.length; i++)
                        Proposition(
                          texte: questions[k].choix[i],
                          multiple: false,
                          etat: questions[k].reponses.contains(i)
                              ? (choix[k].contains(i) ? EtatChoix.juste : EtatChoix.oublie)
                              : (choix[k].contains(i) ? EtatChoix.faux : EtatChoix.neutre),
                        ),
                      Correction(question: questions[k]),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Terminer')),
        ]),
      ),
    );
  }
}

class _Compte extends StatelessWidget {
  const _Compte({required this.icone, required this.couleur, required this.n, required this.libelle});

  final IconData icone;
  final Color couleur;
  final int n;
  final String libelle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Row(children: [
        Icon(icone, color: couleur, size: 20),
        const SizedBox(width: 6),
        Flexible(child: Text('$n $libelle', style: t.bodyMedium)),
      ]),
    );
  }
}
