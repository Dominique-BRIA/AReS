import 'package:flutter/material.dart';

/// Peu de couleurs, chacune avec un rôle : le bleu nuit du logo guide, le vert et le rouge
/// ne servent qu'à dire juste ou faux, toujours accompagnés d'une icône.
class Couleurs {
  static const primaire = Color(0xFF0B2A5E);
  static const primaireClair = Color(0xFFE6EEF9);
  static const fond = Color(0xFFF5F7FA);
  static const carte = Colors.white;
  static const bord = Color(0xFFDDE4EE);
  static const texte = Color(0xFF13203A);
  static const texte2 = Color(0xFF56627A);
  /// Le bleu vif du logo, pour la progression.
  static const accent = Color(0xFF1A73E8);
  static const juste = Color(0xFF1D7A4D);
  static const justeFond = Color(0xFFE7F3EC);
  static const faux = Color(0xFFB3261E);
  static const fauxFond = Color(0xFFFBECEA);
  static const prudence = Color(0xFF7A5200);
  static const prudenceFond = Color(0xFFFFF3D6);
}

ThemeData apparence() {
  final cs = ColorScheme.fromSeed(seedColor: Couleurs.primaire).copyWith(
    primary: Couleurs.primaire,
    onPrimary: Colors.white,
    primaryContainer: Couleurs.primaireClair,
    onPrimaryContainer: Couleurs.primaire,
    secondaryContainer: Couleurs.primaireClair,
    onSecondaryContainer: Couleurs.primaire,
    surface: Couleurs.carte,
    onSurface: Couleurs.texte,
    onSurfaceVariant: Couleurs.texte2,
    outline: Couleurs.bord,
    outlineVariant: Couleurs.bord,
    surfaceContainerHighest: Couleurs.primaireClair,
    error: Couleurs.faux,
  );
  const base = TextStyle(color: Couleurs.texte, height: 1.45);
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor: Couleurs.fond,
    textTheme: TextTheme(
      headlineMedium: base.copyWith(fontSize: 26, fontWeight: FontWeight.w700, height: 1.2),
      headlineSmall: base.copyWith(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25),
      titleLarge: base.copyWith(fontSize: 19, fontWeight: FontWeight.w600, height: 1.3),
      titleMedium: base.copyWith(fontSize: 16.5, fontWeight: FontWeight.w600),
      bodyLarge: base.copyWith(fontSize: 16.5),
      bodyMedium: base.copyWith(fontSize: 15),
      bodySmall: base.copyWith(fontSize: 13.5, color: Couleurs.texte2),
      labelLarge: base.copyWith(fontSize: 15, fontWeight: FontWeight.w600, height: 1.2),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Couleurs.fond,
      foregroundColor: Couleurs.texte,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(color: Couleurs.texte, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      color: Couleurs.carte,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Couleurs.bord),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 50),
        side: const BorderSide(color: Couleurs.bord),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Couleurs.primaireClair,
      elevation: 0,
    ),
    dividerTheme: const DividerThemeData(color: Couleurs.bord, space: 1),
    listTileTheme: const ListTileThemeData(iconColor: Couleurs.primaire),
  );
}

/// Icônes des thèmes : contenu.json ne peut nommer que celles-ci.
const iconesThemes = <String, IconData>{
  'lan': Icons.lan_outlined,
  'radar': Icons.radar,
  'account_tree': Icons.account_tree_outlined,
  'router': Icons.router_outlined,
  'badge': Icons.badge_outlined,
  'monitoring': Icons.monitor_heart_outlined,
  'shield': Icons.shield_outlined,
  'hub': Icons.hub_outlined,
  'storage': Icons.storage_outlined,
  'cloud': Icons.cloud_outlined,
  'lock': Icons.lock_outline,
  'school': Icons.school_outlined,
};

IconData iconeTheme(String nom) => iconesThemes[nom] ?? Icons.topic_outlined;
