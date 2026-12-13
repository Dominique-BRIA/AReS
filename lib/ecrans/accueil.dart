import 'dart:math';

import 'package:flutter/material.dart';

import '../apparence.dart';
import '../composants.dart';
import '../etat.dart';
import '../logique.dart';
import 'entrainement.dart';
import 'reglages.dart';
import 'session.dart';

class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key, required this.versExamen});

  final VoidCallback versExamen;

  @override
  Widget build(BuildContext context) {
    final etat = Etat.of(context);
    final c = etat.contenu;
    final t = Theme.of(context).textTheme;
    final s = etat.suggestion();
    final mS = etat.maitrise(c.duTheme(s.id));
    final vues = etat.vues(c.questions);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      _CompteARebours(),
      const SizedBox(height: 12),
      Carte(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.flag_outlined, color: Couleurs.primaire, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text('À réviser maintenant', style: t.titleMedium?.copyWith(color: Couleurs.primaire))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Icon(iconeTheme(s.icone), color: Couleurs.texte, size: 28),
            const SizedBox(width: 12),
            Expanded(child: Text(s.titre, style: t.titleLarge)),
          ]),
          const SizedBox(height: 6),
          Text(
            mS == 0
                ? "C'est l'un des thèmes qui tombent le plus, et tu ne l'as pas encore travaillé."
                : "Il tombe souvent, et tu le maîtrises à ${(mS * 100).round()} %.",
            style: t.bodyLarge,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => SessionPage(titre: s.titre, questions: choisirSession(c.duTheme(s.id), etat.suivi, tailleSerie, Random())),
              )),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Faire 10 questions'),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Carte(
        onTap: versExamen,
        child: Row(children: [
          const Icon(Icons.timer_outlined, color: Couleurs.primaire),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Examen blanc', style: t.titleMedium),
              Text(
                etat.historique.isEmpty
                    ? 'Temps limité et note négative, comme le jour J.'
                    : 'Dernier : ${fr((etat.historique.last.sur20 * 4).round() / 4)} sur 20',
                style: t.bodySmall,
              ),
            ]),
          ),
          const Icon(Icons.chevron_right, color: Couleurs.texte2),
        ]),
      ),
      const TitreSection('Ta maîtrise par thème'),
      Carte(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
        child: Column(children: [
          for (final th in c.themes)
            if (c.duTheme(th.id).isNotEmpty)
              InkWell(
                onTap: () => lancerSerie(context, th.titre, c.duTheme(th.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(children: [
                    Icon(iconeTheme(th.icone), color: Couleurs.primaire, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(th.titre, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                          Text('${(maitriseTheme(etat, th) * 100).round()} %', style: t.bodySmall),
                        ]),
                        const SizedBox(height: 6),
                        BarreProgres(valeur: maitriseTheme(etat, th)),
                      ]),
                    ),
                  ]),
                ),
              ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
        child: Text('$vues questions travaillées sur ${c.questions.length}. Une question est maîtrisée quand ta dernière réponse était juste.', style: t.bodySmall),
      ),
    ]);
  }
}

class _CompteARebours extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final etat = Etat.of(context);
    final t = Theme.of(context).textTheme;
    final d = etat.dateEpreuve;
    void ouvrir() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReglagesPage()));
    if (d == null) {
      return Carte(
        onTap: ouvrir,
        child: Row(children: [
          const Icon(Icons.event_outlined, color: Couleurs.primaire),
          const SizedBox(width: 12),
          Expanded(child: Text('Indique la date de ton épreuve pour suivre le temps qui reste.', style: t.bodyLarge)),
          const Icon(Icons.chevron_right, color: Couleurs.texte2),
        ]),
      );
    }
    final aujourdhui = DateUtils.dateOnly(DateTime.now());
    final jours = DateUtils.dateOnly(d).difference(aujourdhui).inDays;
    final texte = jours > 1
        ? 'dans $jours jours'
        : jours == 1
            ? 'demain'
            : jours == 0
                ? "aujourd'hui"
                : 'passé';
    return Container(
      decoration: BoxDecoration(color: Couleurs.primaire, borderRadius: BorderRadius.circular(14)),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: ouvrir,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              const Icon(Icons.event_outlined, color: Colors.white, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${etat.libelleEpreuve} $texte', style: t.headlineSmall?.copyWith(color: Colors.white)),
                  Text(MaterialLocalizations.of(context).formatFullDate(d), style: t.bodyMedium?.copyWith(color: const Color(0xFFCFE3E1))),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
