import 'package:flutter/material.dart';

import 'apparence.dart';
import 'modele.dart';

/// Une carte blanche à bord fin, avec une marge intérieure confortable.
class Carte extends StatelessWidget {
  const Carte({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(18)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

/// Un encadré coloré avec son icône : explication, mise en garde, information.
class Encadre extends StatelessWidget {
  const Encadre({super.key, required this.icone, required this.texte, this.titre, this.couleur = Couleurs.primaire, this.fond = Couleurs.primaireClair});

  const Encadre.prudence({super.key, required this.texte, this.titre = 'Réponse discutée'})
      : icone = Icons.report_outlined,
        couleur = Couleurs.prudence,
        fond = Couleurs.prudenceFond;

  final IconData icone;
  final String texte;
  final String? titre;
  final Color couleur;
  final Color fond;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icone, color: couleur, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (titre != null) Text(titre!, style: t.titleMedium?.copyWith(color: couleur)),
            if (titre != null) const SizedBox(height: 2),
            Text(texte, style: t.bodyMedium),
          ]),
        ),
      ]),
    );
  }
}

class BarreProgres extends StatelessWidget {
  const BarreProgres({super.key, required this.valeur});

  final double valeur;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: valeur.clamp(0, 1),
          minHeight: 7,
          backgroundColor: Couleurs.primaireClair,
          color: Couleurs.primaire,
        ),
      );
}

final _code = RegExp(r'^(\s{2,}|define |alert |snort |use |nmap |ldap|\}|.*->.*\(|olc)');

bool ressembleACode(String s) => _code.hasMatch(s);

/// Affiche l'énoncé ; les lignes de code (règles, configurations) passent en police fixe.
class Enonce extends StatelessWidget {
  const Enonce(this.texte, {super.key});

  final String texte;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final blocs = <Widget>[];
    final code = <String>[];
    void viderCode() {
      if (code.isEmpty) return;
      blocs.add(Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Couleurs.fond, borderRadius: BorderRadius.circular(10), border: Border.all(color: Couleurs.bord)),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Text(code.join('\n'), style: const TextStyle(fontFamily: 'monospace', fontSize: 13.5, height: 1.5, color: Couleurs.texte)),
        ),
      ));
      code.clear();
    }

    for (final l in texte.split('\n')) {
      if (ressembleACode(l)) {
        code.add(l);
      } else {
        viderCode();
        blocs.add(Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(l, style: t.titleLarge)));
      }
    }
    viderCode();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: blocs);
  }
}

enum EtatChoix { libre, choisi, juste, faux, oublie, neutre }

/// Une proposition de QCM. Après correction, la couleur s'accompagne toujours d'une icône et d'un mot.
class Proposition extends StatelessWidget {
  const Proposition({super.key, required this.texte, required this.etat, required this.multiple, this.onTap});

  final String texte;
  final EtatChoix etat;
  final bool multiple;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final (IconData icone, Color couleur, Color fond, Color bord, String? mot) = switch (etat) {
      EtatChoix.libre => (multiple ? Icons.check_box_outline_blank : Icons.radio_button_unchecked, Couleurs.texte2, Couleurs.carte, Couleurs.bord, null),
      EtatChoix.choisi => (multiple ? Icons.check_box : Icons.radio_button_checked, Couleurs.primaire, Couleurs.primaireClair, Couleurs.primaire, null),
      EtatChoix.juste => (Icons.check_circle, Couleurs.juste, Couleurs.justeFond, Couleurs.juste, 'Bonne réponse'),
      EtatChoix.faux => (Icons.cancel, Couleurs.faux, Couleurs.fauxFond, Couleurs.faux, 'Ton choix'),
      EtatChoix.oublie => (Icons.check_circle_outline, Couleurs.juste, Couleurs.carte, Couleurs.juste, 'Il fallait la cocher'),
      EtatChoix.neutre => (multiple ? Icons.check_box_outline_blank : Icons.radio_button_unchecked, Couleurs.bord, Couleurs.carte, Couleurs.bord, null),
    };
    final code = ressembleACode(texte);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: fond,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: bord, width: etat == EtatChoix.libre ? 1 : 1.6)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icone, color: couleur, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(texte, style: code ? const TextStyle(fontFamily: 'monospace', fontSize: 13.5, height: 1.45, color: Couleurs.texte) : t.bodyLarge),
                  if (mot != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(mot, style: t.bodySmall?.copyWith(color: couleur, fontWeight: FontWeight.w600))),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Explication, mise en garde et provenance, affichées après la réponse.
class Correction extends StatelessWidget {
  const Correction({super.key, required this.question, this.juste});

  final Question question;
  final bool? juste;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final q = question;
    final provenance = switch (q.corrige) {
      'ares' => "Pas de corrigé officiel : réponse établie d'après le cours ou le rapport de l'exposé.",
      'notes' => "Corrigé tiré de notes d'étudiant, vérifié question par question.",
      _ => null,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (juste != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            Icon(juste! ? Icons.check_circle : Icons.cancel, color: juste! ? Couleurs.juste : Couleurs.faux),
            const SizedBox(width: 8),
            Flexible(child: Text(juste! ? 'Juste' : 'Pas tout à fait', style: t.titleMedium?.copyWith(color: juste! ? Couleurs.juste : Couleurs.faux))),
          ]),
        ),
      if (q.explication != null && q.explication!.isNotEmpty) ...[
        Encadre(icone: Icons.lightbulb_outline, titre: 'Pourquoi', texte: q.explication!),
        const SizedBox(height: 10),
      ],
      if (q.prudence != null) ...[
        Encadre.prudence(texte: q.prudence!),
        const SizedBox(height: 10),
      ],
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.description_outlined, size: 18, color: Couleurs.texte2),
        const SizedBox(width: 6),
        Expanded(child: Text([q.origine, ?provenance].join('\n'), style: t.bodySmall)),
      ]),
    ]);
  }
}

class TitreSection extends StatelessWidget {
  const TitreSection(this.texte, {super.key});

  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
        child: Text(texte, style: Theme.of(context).textTheme.titleLarge),
      );
}
