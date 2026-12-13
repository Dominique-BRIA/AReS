import 'dart:math';

import 'package:flutter/material.dart';

import '../apparence.dart';
import '../composants.dart';
import '../etat.dart';
import '../logique.dart';
import '../modele.dart';
import 'session.dart';

const tailleSerie = 10;

/// Propose les trois façons de lancer une série sur un ensemble de questions.
Future<void> lancerSerie(BuildContext context, String titre, List<Question> pool) async {
  final etat = Etat.of(context);
  final erreurs = etat.erreurs(pool);
  final t = Theme.of(context).textTheme;
  final choix = await showModalBottomSheet<List<Question>>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Text(titre, style: t.titleLarge)),
          ListTile(
            leading: const Icon(Icons.auto_awesome_motion_outlined),
            title: Text('Série de ${min(tailleSerie, pool.length)} questions'),
            subtitle: const Text("D'abord celles que tu n'as jamais vues ou que tu as ratées"),
            onTap: () => Navigator.pop(c, choisirSession(pool, etat.suivi, tailleSerie, Random())),
          ),
          ListTile(
            leading: const Icon(Icons.format_list_numbered),
            title: Text('Toutes les questions (${pool.length})'),
            onTap: () => Navigator.pop(c, [...pool]..shuffle()),
          ),
          ListTile(
            enabled: erreurs.isNotEmpty,
            leading: const Icon(Icons.replay),
            title: Text(erreurs.isEmpty ? 'Aucune erreur à reprendre' : 'Mes erreurs (${erreurs.length})'),
            onTap: () => Navigator.pop(c, erreurs..shuffle()),
          ),
        ]),
      ),
    ),
  );
  if (choix == null || choix.isEmpty || !context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SessionPage(titre: titre, questions: choix)));
}

class EntrainementPage extends StatefulWidget {
  const EntrainementPage({super.key});

  @override
  State<EntrainementPage> createState() => _EntrainementPageState();
}

class _EntrainementPageState extends State<EntrainementPage> {
  bool _parTheme = true;

  @override
  Widget build(BuildContext context) {
    final etat = Etat.of(context);
    final c = etat.contenu;
    final groupes = {'annale': 'Épreuves passées', 'cours': 'Cours', 'expose': 'Exposés'};
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('Par thème'), icon: Icon(Icons.category_outlined)),
          ButtonSegment(value: false, label: Text('Par source'), icon: Icon(Icons.folder_open_outlined)),
        ],
        selected: {_parTheme},
        onSelectionChanged: (s) => setState(() => _parTheme = s.first),
      ),
      const SizedBox(height: 16),
      if (_parTheme)
        for (final t in c.themes)
          if (c.duTheme(t.id).isNotEmpty)
            _Ligne(
              icone: iconeTheme(t.icone),
              titre: t.titre,
              sousTitre: t.description,
              qs: c.duTheme(t.id),
              onTap: () => lancerSerie(context, t.titre, c.duTheme(t.id)),
            ),
      if (!_parTheme)
        for (final g in groupes.entries) ...[
          if (c.sources.any((s) => s.categorie == g.key)) TitreSection(g.value),
          for (final s in (c.sources.where((s) => s.categorie == g.key).toList()..sort((a, b) => b.annee != a.annee ? b.annee - a.annee : a.titre.compareTo(b.titre))))
            _Ligne(
              icone: switch (g.key) { 'annale' => Icons.assignment_outlined, 'cours' => Icons.menu_book_outlined, _ => Icons.co_present_outlined },
              titre: s.titre,
              sousTitre: s.remarque,
              qs: s.questions,
              onTap: () => lancerSerie(context, s.titre, s.questions),
            ),
        ],
    ]);
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({required this.icone, required this.titre, required this.qs, required this.onTap, this.sousTitre});

  final IconData icone;
  final String titre;
  final String? sousTitre;
  final List<Question> qs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final etat = Etat.of(context);
    final t = Theme.of(context).textTheme;
    final m = etat.maitrise(qs);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Carte(
        onTap: onTap,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: Couleurs.primaireClair, borderRadius: BorderRadius.circular(12)),
            child: Icon(icone, color: Couleurs.primaire),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titre, style: t.titleMedium),
              if (sousTitre != null) Text(sousTitre!, style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 10),
              BarreProgres(valeur: m),
              const SizedBox(height: 6),
              Text('${qs.length} questions · ${(m * 100).round()} % maîtrisées · ${etat.vues(qs)} vues', style: t.bodySmall),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Utilisé par l'accueil pour montrer la maîtrise d'un thème sans lancer de série.
double maitriseTheme(Etat etat, ThemeRevision t) => etat.maitrise(etat.contenu.duTheme(t.id));
