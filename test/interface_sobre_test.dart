import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Règle de l'interface : de vraies icônes, jamais d'émoji ni d'autocollant.
/// Ce test parcourt le code, le contenu et la page web, pour que la règle tienne aussi
/// quand de nouvelles questions sont ajoutées.
final _emoji = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}\u{1F1E6}-\u{1F1FF}]',
  unicode: true,
);

void main() {
  test('le détecteur reconnaît bien les émojis', () {
    for (final e in ['\u{1F600}', '\u{1F4DA}', '\u{2705}', '\u{1F525}']) {
      expect(_emoji.hasMatch('texte $e'), isTrue, reason: e);
    }
    expect(_emoji.hasMatch('Sonde → Groupe « guillemets » é à ç'), isFalse);
  });

  test("aucun émoji ni autocollant dans l'application", () {
    final fichiers = [
      ...Directory('lib').listSync(recursive: true),
      ...Directory('assets').listSync(recursive: true),
      File('web/index.html'),
      File('web/manifest.json'),
    ].whereType<File>().where((f) => RegExp(r'\.(dart|json|html)$').hasMatch(f.path));
    final fautes = <String>[];
    for (final f in fichiers) {
      final lignes = f.readAsLinesSync();
      for (var i = 0; i < lignes.length; i++) {
        if (_emoji.hasMatch(lignes[i])) fautes.add('${f.path}:${i + 1}');
      }
    }
    expect(fautes, isEmpty, reason: 'Émoji trouvé ; utilise une icône Material à la place.');
  });
}
