import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azimiam/data/mini_base.dart';
import 'package:azimiam/models/valeurs.dart';
import 'package:azimiam/screens/aliments_perso_ecran.dart';
import 'package:azimiam/state/catalogue.dart';

/// Catalogue factice : enregistre les appels au lieu de toucher SQLite
/// (indisponible en test de widgets).
class CatalogueFaux extends Catalogue {
  final supprimes = <String>[];
  final ajoutes = <String>[];
  final modifies = <String>[];

  @override
  Future<String?> ajouter({
    required String nom,
    required List<String> alias,
    required ValeursNutritionnelles valeurs,
  }) async {
    ajoutes.add(nom);
    return null;
  }

  @override
  Future<String?> modifier({
    required Aliment aliment,
    required String nom,
    required List<String> alias,
    required ValeursNutritionnelles valeurs,
  }) async {
    modifies.add(nom);
    return null;
  }

  @override
  Future<void> supprimer(Aliment aliment) async {
    supprimes.add(aliment.nom);
    perso.removeWhere((a) => a.id == aliment.id);
    notifyListeners();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Aliment perso(int id, String nom, double kcal) => Aliment(
        nom,
        ['alias $id'],
        ValeursNutritionnelles(
            kcal: kcal, proteines: 5, glucides: 10, lipides: 3),
        perso: true,
        id: id,
      );

  CatalogueFaux catalogueAvecDeux() {
    final c = CatalogueFaux();
    c.perso = [perso(7, 'Gâteau de mamie', 320), perso(8, 'Couscous royal', 180)];
    c.tous = [...c.perso];
    return c;
  }

  Widget hote(Catalogue catalogue) => ChangeNotifierProvider<Catalogue>.value(
        value: catalogue,
        child: const MaterialApp(home: AlimentsPersoEcran()),
      );

  testWidgets(
      'liste les aliments perso avec compteur, valeurs et alias (v0.8.4)',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(hote(catalogueAvecDeux()));
    await tester.pumpAndSettle();

    expect(find.text('Mes aliments (2)'), findsOneWidget);
    expect(find.text('Gâteau de mamie'), findsOneWidget);
    expect(find.text('Couscous royal'), findsOneWidget);
    expect(find.textContaining('320 kcal / 100 g'), findsOneWidget);
    expect(find.textContaining('Alias : alias 7'), findsOneWidget);
  });

  testWidgets('écran vide : message d\'invitation', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(hote(CatalogueFaux()));
    await tester.pumpAndSettle();

    expect(find.text('Mes aliments (0)'), findsOneWidget);
    expect(find.textContaining('Aucun aliment personnel'), findsOneWidget);
    expect(find.textContaining('l\'IA peut suggérer'), findsOneWidget);
  });

  testWidgets('toucher un aliment ouvre la fiche pré-remplie et enregistre',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final catalogue = catalogueAvecDeux();
    await tester.pumpWidget(hote(catalogue));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gâteau de mamie'));
    await tester.pumpAndSettle();

    expect(find.text('Modifier l\'aliment'), findsOneWidget);
    // La fiche est pré-remplie : nom, alias, valeurs.
    expect(
        tester.widget<TextField>(find.byKey(const Key('champNomAliment')))
            .controller
            ?.text,
        'Gâteau de mamie');
    expect(
        tester.widget<TextField>(find.widgetWithText(
                TextField, 'Alias de recherche (optionnel)'))
            .controller
            ?.text,
        'alias 7');
    expect(
        tester.widget<TextField>(find.widgetWithText(TextField, 'Calories / 100 g *'))
            .controller
            ?.text,
        '320');

    await tester.enterText(
        find.widgetWithText(TextField, 'Calories / 100 g *'), '350');
    await tester.pump();
    await tester.tap(find.byKey(const Key('boutonEnregistrerAliment')));
    await tester.pumpAndSettle();

    // La fiche s'est refermée, la modification est enregistrée,
    // le snackbar confirme.
    expect(find.byKey(const Key('dialogNouvelAliment')), findsNothing);
    expect(catalogue.modifies, ['Gâteau de mamie']);
    expect(find.textContaining('« Gâteau de mamie » mis à jour.'), findsOneWidget);
  });

  testWidgets(
      'le bouton + ouvre la fiche de création ; l\'IA sans clé API prévient',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final catalogue = catalogueAvecDeux();
    await tester.pumpWidget(hote(catalogue));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('fabAjouterPerso')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dialogNouvelAliment')), findsOneWidget);
    expect(find.text('Ajouter un aliment au catalogue'), findsOneWidget);

    // Suggestion IA sans clé API configurée : message clair, pas de
    // tentative réseau.
    await tester.enterText(
        find.byKey(const Key('champNomAliment')), 'Broccoli');
    await tester.pump();
    await tester.tap(find.byKey(const Key('boutonSuggererIa')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Renseignez la clé API'), findsOneWidget);

    // Laisse expirer ce premier snackbar : le ScaffoldMessenger ne
    // montre qu'un message à la fois, le suivant serait en file
    // d'attente sinon.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Création manuelle classique : fonctionne sans IA.
    await tester.enterText(
        find.widgetWithText(TextField, 'Calories / 100 g *'), '34');
    await tester.pump();
    await tester.tap(find.byKey(const Key('boutonEnregistrerAliment')));
    await tester.pumpAndSettle();
    expect(catalogue.ajoutes, ['Broccoli']);
    expect(find.textContaining('« Broccoli » ajouté au catalogue.'),
        findsOneWidget);
  });

  testWidgets('swipe gauche : suppression confirmée seulement', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final catalogue = catalogueAvecDeux();
    await tester.pumpWidget(hote(catalogue));
    await tester.pumpAndSettle();

    await tester.drag(
        find.byKey(const ValueKey('tuile-perso-7')), const Offset(-500, 0));
    await tester.pumpAndSettle();

    // Confirmation demandée (pattern v0.7.6).
    expect(find.textContaining('Supprimer « Gâteau de mamie »'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmerSuppression')));
    await tester.pumpAndSettle();

    expect(catalogue.supprimes, ['Gâteau de mamie']);
    expect(find.textContaining('« Gâteau de mamie » retiré du catalogue'),
        findsOneWidget);
    expect(find.text('Mes aliments (1)'), findsOneWidget);
  });
}
