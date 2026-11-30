import 'package:flutter_test/flutter_test.dart';
import 'package:azimiam/services/service_ia.dart';

void main() {
  group('ServiceIa.parseJsonItems', () {
    test('tableau JSON pur', () {
      final r = ServiceIa.parseJsonItems(
          '[{"nom": "Poulet grillé", "grammes": 150, "confiance": 0.8}]');
      expect(r.length, 1);
      expect(r[0].nom, 'Poulet grillé');
      expect(r[0].grammes, 150);
      expect(r[0].confiance, 0.8);
    });

    test('JSON dans des fences markdown', () {
      final r = ServiceIa.parseJsonItems(
          '```json\n[{"nom": "Riz", "grammes": 200, "confiance": 0.7}]\n```');
      expect(r.length, 1);
      expect(r[0].nom, 'Riz');
      expect(r[0].grammes, 200);
    });

    test('texte autour du JSON', () {
      final r = ServiceIa.parseJsonItems(
          'Voici mon analyse :\n[{"nom": "Pomme", "grammes": 150, "confiance": 0.9}]\nBonne journée !');
      expect(r.length, 1);
      expect(r[0].nom, 'Pomme');
    });

    test('objet avec liste embarquée', () {
      final r = ServiceIa.parseJsonItems(
          '{"aliments": [{"nom": "Riz", "grammes": 200, "confiance": 0.5}]}');
      expect(r.length, 1);
      expect(r[0].nom, 'Riz');
    });

    test('objet aliment unique sans tableau', () {
      final r = ServiceIa.parseJsonItems('{"nom": "Banane", "grammes": 118}');
      expect(r.length, 1);
      expect(r[0].nom, 'Banane');
      expect(r[0].grammes, 118);
    });

    test('variantes de noms de champs', () {
      final r = ServiceIa.parseJsonItems(
          '[{"food": "Banana", "quantity_g": 118, "confidence": 0.6}]');
      expect(r.length, 1);
      expect(r[0].nom, 'Banana');
      expect(r[0].grammes, 118);
      expect(r[0].confiance, 0.6);
    });

    test('grammes en chaîne avec unité et virgule décimale', () {
      final r = ServiceIa.parseJsonItems(
          '[{"nom": "Pain", "grammes": "40 g"}, {"nom": "Yaourt", "quantite": "125,5"}]');
      expect(r.length, 2);
      expect(r[0].grammes, 40);
      expect(r[1].grammes, 125.5);
    });

    test('ignore les entrées invalides', () {
      final r = ServiceIa.parseJsonItems(
          '[{"nom": "", "grammes": 10}, {"nom": "X", "grammes": 0}, {"grammes": 50}, 42]');
      expect(r, isEmpty);
    });

    test('confiance bornée entre 0 et 1', () {
      final r = ServiceIa.parseJsonItems(
          '[{"nom": "Pizza", "grammes": 300, "confiance": 1.7}, {"nom": "Frites", "grammes": 100, "confiance": -0.2}]');
      expect(r[0].confiance, 1.0);
      expect(r[1].confiance, 0.0);
    });

    test('lève FormatException si aucun JSON', () {
      expect(() => ServiceIa.parseJsonItems('Je ne vois aucune nourriture.'),
          throwsFormatException);
    });
  });

  group('ServiceIa.filtre non-comestibles (v0.8.4)', () {
    test('estNonComestible reconnaît les objets renvoyés à tort', () {
      expect(ServiceIa.estNonComestible('Emballage plastique'), isTrue);
      expect(ServiceIa.estNonComestible('Papier aluminium'), isTrue);
      expect(ServiceIa.estNonComestible('Étiquettes alimentaires'), isTrue);
      expect(ServiceIa.estNonComestible('Barquette en carton'), isTrue);
    });

    test('estNonComestible laisse passer les vrais aliments', () {
      expect(ServiceIa.estNonComestible('Poulet grillé'), isFalse);
      expect(ServiceIa.estNonComestible('Brioche de Noël'), isFalse);
      expect(ServiceIa.estNonComestible('Cassoulet'), isFalse);
    });

    test('parseJsonItems écarte les objets non comestibles du repas', () {
      // Cas réel signalé par Charlie : l'analyse d'une brioche emballée
      // listait emballage, étiquettes et papier aluminium.
      final r = ServiceIa.parseJsonItems(
          '[{"nom": "Brioche de Noël", "grammes": 200, "confiance": 0.7},'
          ' {"nom": "Chocolat au lait", "grammes": 30, "confiance": 0.6},'
          ' {"nom": "Emballage plastique", "grammes": 5, "confiance": 0.9},'
          ' {"nom": "Étiquettes alimentaires", "grammes": 3, "confiance": 0.9},'
          ' {"nom": "Papier aluminium", "grammes": 8, "confiance": 0.9}]');
      expect(r.length, 2);
      expect(r.map((a) => a.nom), containsAll(['Brioche de Noël', 'Chocolat au lait']));
    });
  });

  group('ServiceIa.parseProposition (valeurs suggérées, v0.8.4)', () {
    test('objet JSON pur', () {
      final v = ServiceIa.parseProposition(
          '{"kcal": 250, "proteines": 26, "glucides": 0, "lipides": 15}');
      expect(v.kcal, 250);
      expect(v.proteines, 26);
      expect(v.glucides, 0);
      expect(v.lipides, 15);
    });

    test('fences markdown et texte autour', () {
      final v = ServiceIa.parseProposition(
          'Voici les valeurs :\n```json\n{"kcal": 357, "proteines": 7, "glucides": 51, "lipides": 12}\n```\nBon appétit !');
      expect(v.kcal, 357);
      expect(v.glucides, 51);
    });

    test('bornes réalistes : kcal plafonnées, macros bornés', () {
      final v = ServiceIa.parseProposition(
          '{"kcal": 5000, "proteines": -3, "glucides": 120, "lipides": 40}');
      expect(v.kcal, 900);
      expect(v.proteines, 0);
      expect(v.glucides, 100);
      expect(v.lipides, 40);
    });

    test('réponse d\'erreur du modèle jette AiException', () {
      expect(() => ServiceIa.parseProposition('{"erreur": "inconnu"}'),
          throwsA(isA<AiException>()));
    });

    test('sans calories : AiException', () {
      expect(() => ServiceIa.parseProposition('{"proteines": 3}'),
          throwsA(isA<AiException>()));
    });
  });
}
