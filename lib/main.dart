import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apparence.dart';
import 'ecrans/accueil.dart';
import 'ecrans/entrainement.dart';
import 'ecrans/examen.dart';
import 'ecrans/reglages.dart';
import 'etat.dart';
import 'modele.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final contenu = await Contenu.charger(rootBundle);
  final prefs = await SharedPreferences.getInstance();
  runApp(AresApp(etat: Etat(contenu, prefs)));
}

class AresApp extends StatelessWidget {
  const AresApp({super.key, required this.etat});

  final Etat etat;

  @override
  Widget build(BuildContext context) => EtatScope(
        etat: etat,
        child: MaterialApp(
          title: 'AReS',
          debugShowCheckedModeBanner: false,
          theme: apparence(),
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // Sur un grand écran (version web), l'application garde une largeur de lecture confortable.
          builder: (context, child) => ColoredBox(
            color: Couleurs.fond,
            child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: child)),
          ),
          home: const Coquille(),
        ),
      );
}

class Coquille extends StatefulWidget {
  const Coquille({super.key});

  @override
  State<Coquille> createState() => _CoquilleState();
}

class _CoquilleState extends State<Coquille> {
  int _onglet = 0;

  static const _titres = ['AReS', "S'entraîner", 'Examen blanc'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      AccueilPage(versExamen: () => setState(() => _onglet = 2)),
      const EntrainementPage(),
      const ExamenAccueil(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titres[_onglet]),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReglagesPage())),
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Réglages',
          ),
        ],
      ),
      body: SafeArea(child: IndexedStack(index: _onglet, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _onglet,
        onDestinationSelected: (i) => setState(() => _onglet = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: "S'entraîner"),
          NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: 'Examen blanc'),
        ],
      ),
    );
  }
}
