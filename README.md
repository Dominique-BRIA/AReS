# AReS

![Logo AReS](assets/images/logo.jpg)

**AReS** (Application de Révision de ReSeau), développée par Dominique BRIA, est une application Android pour préparer le CC et le SN du cours d'administration des réseaux (4e année de Génie Informatique, ENSPY).

Elle fonctionne sans Internet et sans compte. Ta progression reste sur ton téléphone.

## Installer l'application

1. Ouvre la page [Releases](https://github.com/Dominique-BRIA/AReS/releases) et télécharge `AReS.apk` dans la dernière version.
2. Ouvre le fichier sur ton téléphone. Android te demande d'autoriser l'installation depuis cette source : accepte.
3. Pour mettre à jour, installe la nouvelle version par-dessus l'ancienne : ta progression est conservée.

## Utiliser la version web

La même application fonctionne dans un navigateur, sur ordinateur comme sur téléphone, sans rien installer. Elle est publiée sur Vercel. Ta progression reste alors dans ce navigateur : elle n'est pas partagée avec l'application Android.

## Ce qu'elle propose

- **Accueil.** Le compte à rebours jusqu'à ton épreuve, ta maîtrise de chaque thème, et le thème à travailler maintenant. Il est choisi selon ce qui tombe le plus et ce que tu maîtrises le moins.
- **S'entraîner.** Des séries de 10 questions, par thème ou par source (épreuves passées, cours, exposés). La correction s'affiche tout de suite, avec l'explication et la provenance. Les questions jamais vues ou ratées passent en premier.
- **Examen blanc.** Les conditions de l'épreuve : temps limité, aucune correction avant la fin, et le barème avec note négative (par défaut +0,5 / −1 / 0, comme au SN 2025). À la fin, l'application te dit combien tes erreurs t'ont coûté par rapport à une abstention.

## D'où viennent les questions

| Source | Contenu |
| --- | --- |
| Épreuves passées | SN 2019, SN 2024, CC 2025, SN 2025 |
| Cours 2026 | Questions de théorie (FCAPS, CMIP, ASN.1, MIB, NETCONF…) |
| Exposés 2026 | Les QCM des 15 exposés |

Chaque correction indique d'où vient sa réponse :

- **corrigé officiel** : celui de l'enseignant ou des auteurs de l'exposé ;
- **notes d'étudiant vérifiées** : le SN 2019, dont seul un corrigé d'étudiant existait ;
- **réponse établie d'après le cours** : quand aucun corrigé n'existait.

Une réponse discutable est signalée par un encadré « Réponse discutée ». Le CC 2025 n'existe que sous forme de corrigé : ses énoncés ont été reconstitués à partir des bonnes réponses.

## Faire vivre l'application d'une année sur l'autre

Le contenu ne demande aucune ligne de code. Tout se trouve dans `assets/`.

### Ajouter les questions d'une épreuve ou d'un exposé

Crée un fichier dans `assets/questions/`, par exemple `annales-sn-2027.json`. L'application charge automatiquement tous les fichiers de ce dossier.

```json
{
  "titre": "SN 2027",
  "categorie": "annale",
  "annee": 2027,
  "remarque": "Facultatif : une phrase affichée sous le titre.",
  "questions": [
    {
      "id": "sn2027-01",
      "theme": "snmp",
      "type": "qcm",
      "enonce": "Quel port reçoit les traps SNMP ?",
      "choix": ["161", "162", "514", "80"],
      "reponses": [1],
      "explication": "161 pour les requêtes, 162 pour les traps.",
      "detail": "question 1"
    },
    {
      "id": "sn2027-e1",
      "theme": "ids",
      "type": "ouverte",
      "enonce": "Comparez un IDS et un IPS.",
      "reponse": "L'IDS observe et alerte ; l'IPS est en ligne et bloque."
    }
  ]
}
```

| Champ | Rôle |
| --- | --- |
| `categorie` | `annale`, `cours` ou `expose` : range la source dans l'onglet « Par source » |
| `id` | Unique dans toute l'application. Ne le change plus une fois publié : la progression des élèves y est attachée |
| `theme` | Un identifiant de thème de `assets/contenu.json` |
| `reponses` | Les positions des bonnes réponses, en partant de 0 |
| `corrige` | Facultatif : `ares` si tu as établi la réponse toi-même, `notes` pour des notes d'étudiant. Par défaut : corrigé officiel |
| `prudence` | Facultatif : explique pourquoi la réponse attendue se discute |
| `plusieurs` | Facultatif : `true` si l'énoncé annonce plusieurs bonnes réponses possibles |
| `ordreFixe` | Facultatif : `true` pour ne pas mélanger les propositions (« Toutes ces réponses ») |

Les propositions sont mélangées à l'affichage : écris-les dans n'importe quel ordre.

### Adapter les thèmes, le barème et les formats d'examen

`assets/contenu.json` contient :

- **les thèmes**, avec leur `poids` : le nombre de questions du thème aux épreuves récentes. Il sert à proposer le thème à réviser et à composer les examens blancs. Mets-le à jour quand tu ajoutes une épreuve ;
- **les formats d'examen** (nombre de questions et durée) ;
- **le barème par défaut**. Chaque élève peut aussi le changer dans les réglages.

Les icônes de thème autorisées sont listées dans `lib/apparence.dart`.

### Vérifier avant de publier

```bash
flutter test
```

Les tests refusent un identifiant en double, une réponse hors des propositions, un thème inconnu ou une question ouverte sans corrigé.

## Publier une nouvelle version

GitHub Actions s'en charge (`.github/workflows/android.yml`).

- **À chaque envoi sur `main`** : analyse du code, tests, puis construction de l'APK, téléchargeable dans l'onglet **Actions** du dépôt (artefact `AReS-apk`).
- **Pour publier une version** : crée une étiquette, par exemple `git tag v1.1.0 && git push origin v1.1.0`. L'APK est alors joint à une nouvelle page de **Releases**.

### La version web

À chaque envoi sur `main`, après les tests, GitHub Actions construit le site (artefact `AReS-web`) et le déploie sur Vercel si le secret `VERCEL_TOKEN` existe.

1. Sur vercel.com, ouvre **Account Settings**, puis **Tokens**, et crée un jeton.
2. Dans le dépôt GitHub, ouvre **Settings**, **Secrets and variables**, puis **Actions**, et ajoute ce jeton sous le nom `VERCEL_TOKEN`.

Au premier déploiement, Vercel crée un projet nommé `ares`. Le lien du site s'affiche dans le résumé de l'exécution, sur l'onglet **Actions**.

### La clé de signature

Android n'accepte une mise à jour que si elle est signée avec la même clé que la version installée. Le workflow lit deux secrets du dépôt :

| Secret | Contenu |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Le fichier `ares.jks`, encodé en base64 |
| `ANDROID_KEYSTORE_PASSWORD` | Son mot de passe |

Conserve le fichier `ares.jks` et son mot de passe en lieu sûr, hors du dépôt. Sans eux, une nouvelle version ne pourra plus s'installer par-dessus l'ancienne : chaque élève devra désinstaller l'application et perdra sa progression.

## Développer

```bash
flutter pub get
flutter run
```

| Fichier | Rôle |
| --- | --- |
| `lib/modele.dart` | Lecture du contenu |
| `lib/logique.dart` | Correction, barème, choix des questions, tirage des examens |
| `lib/etat.dart` | Progression et réglages enregistrés sur le téléphone |
| `lib/apparence.dart` | Couleurs, typographie, icônes |
| `lib/ecrans/` | Accueil, entraînement, examen blanc, réglages |
| `outils/icone.py` | Construit l'icône de l'application à partir de l'emblème du logo (`outils/embleme.png`) |

L'interface reste sobre : de vraies icônes, aucun émoji ni autocollant, et des couleurs qui ont chacune un rôle : le bleu nuit du logo guide, le bleu vif montre la progression. Le vert et le rouge ne servent qu'à dire juste ou faux, toujours accompagnés d'une icône et d'un mot.
