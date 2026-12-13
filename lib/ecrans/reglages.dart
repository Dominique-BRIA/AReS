import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../apparence.dart';
import '../composants.dart';
import '../etat.dart';
import '../logique.dart';
import '../modele.dart';

class ReglagesPage extends StatelessWidget {
  const ReglagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final etat = Etat.of(context);
    final t = Theme.of(context).textTheme;
    final b = etat.bareme;
    final c = etat.contenu;
    final loc = MaterialLocalizations.of(context);

    Future<void> choisirDate() async {
      final maintenant = DateTime.now();
      final d = await showDatePicker(
        context: context,
        initialDate: etat.dateEpreuve ?? maintenant.add(const Duration(days: 14)),
        firstDate: DateTime(maintenant.year - 1),
        lastDate: DateTime(maintenant.year + 2),
        helpText: "Date de l'épreuve",
      );
      if (d != null) etat.reglerEpreuve(etat.libelleEpreuve, d);
    }

    Widget pas(String libelle, double valeur, void Function(double) changer) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text(libelle, style: t.bodyLarge)),
            IconButton(onPressed: () => changer(valeur - 0.25), icon: const Icon(Icons.remove_circle_outline), tooltip: 'Moins'),
            SizedBox(width: 52, child: Text(valeur > 0 ? '+${fr(valeur)}' : fr(valeur), textAlign: TextAlign.center, style: t.titleMedium)),
            IconButton(onPressed: () => changer(valeur + 0.25), icon: const Icon(Icons.add_circle_outline), tooltip: 'Plus'),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
          const TitreSection('Ton épreuve'),
          Carte(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [ButtonSegment(value: 'CC', label: Text('CC')), ButtonSegment(value: 'SN', label: Text('SN')), ButtonSegment(value: 'Rattrapage', label: Text('Rattrapage'))],
                  selected: {etat.libelleEpreuve},
                  onSelectionChanged: (s) => etat.reglerEpreuve(s.first, etat.dateEpreuve),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text(etat.dateEpreuve == null ? 'Choisir la date' : loc.formatFullDate(etat.dateEpreuve!)),
                trailing: etat.dateEpreuve == null
                    ? null
                    : IconButton(onPressed: () => etat.reglerEpreuve(etat.libelleEpreuve, null), icon: const Icon(Icons.close), tooltip: 'Effacer la date'),
                onTap: choisirDate,
              ),
            ]),
          ),
          const TitreSection('Barème des examens blancs'),
          Carte(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Règle-le sur celui annoncé pour ton épreuve. Par défaut, celui du SN 2025.", style: t.bodySmall),
              const SizedBox(height: 6),
              pas('Bonne réponse', b.bonne, (v) => etat.reglerBareme(Bareme(bonne: v, mauvaise: b.mauvaise, absente: b.absente))),
              pas('Mauvaise réponse', b.mauvaise, (v) => etat.reglerBareme(Bareme(bonne: b.bonne, mauvaise: v, absente: b.absente))),
              pas('Sans réponse', b.absente, (v) => etat.reglerBareme(Bareme(bonne: b.bonne, mauvaise: b.mauvaise, absente: v))),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: etat.baremeParDefaut, child: const Text('Revenir au barème par défaut'))),
            ]),
          ),
          const TitreSection('Ta progression'),
          Carte(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(kIsWeb ? 'Elle reste dans ce navigateur, sur cet appareil. Rien n\'est envoyé sur Internet.' : 'Elle reste sur ce téléphone. Rien n\'est envoyé sur Internet.', style: t.bodyMedium),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Couleurs.faux),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (d) => AlertDialog(
                      title: const Text('Tout effacer ?'),
                      content: const Text('Tes réponses et tes examens blancs seront supprimés.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
                        TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Effacer')),
                      ],
                    ),
                  );
                  if (ok == true) etat.reinitialiser();
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Effacer ma progression'),
              ),
            ]),
          ),
          const TitreSection('À propos'),
          Carte(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/images/logo.jpg', semanticLabel: 'Logo AReS, application de révision de réseau, développée par Dominique BRIA')),
              const SizedBox(height: 14),
              Text('AReS : Application de Révision de ReSeau', style: t.titleMedium),
              Text('Développée par Dominique BRIA', style: t.bodySmall),
              const SizedBox(height: 6),
              Text(
                '${c.questions.length} questions issues de ${c.sources.length} sources : épreuves passées, cours et exposés '
                'de 4e année de Génie Informatique (ENSPY).',
                style: t.bodyMedium,
              ),
              const SizedBox(height: 12),
              const Encadre(
                icone: Icons.verified_outlined,
                texte: "Chaque correction indique d'où vient sa réponse : corrigé officiel, notes d'étudiant vérifiées, "
                    "ou réponse établie d'après le cours quand aucun corrigé n'existait. Une réponse discutable est signalée.",
              ),
              const SizedBox(height: 12),
              if (kIsWeb) Text("L'application Android se télécharge sur github.com/Dominique-BRIA/AReS/releases", style: t.bodySmall),
              Text('Pour corriger une question ou ajouter les épreuves de ton année : github.com/Dominique-BRIA/AReS', style: t.bodySmall),
            ]),
          ),
        ]),
      ),
    );
  }
}
