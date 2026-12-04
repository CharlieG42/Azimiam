import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/mini_base.dart';
import '../services/service_base.dart';
import '../state/catalogue.dart';
import '../widgets/aide_ia_aliment.dart';
import '../widgets/dialog_nouvel_aliment.dart';
import '../widgets/dialogue_confirmation.dart';

/// Écran « Mes aliments » (v0.8.4, ouvert depuis les réglages) : gestion
/// des aliments personnalisés du catalogue.
///
/// - Liste les aliments ajoutés par l'utilisateur (automatiquement depuis
///   un ajout libre, ou manuellement ici) ;
/// - Toucher un aliment ouvre sa fiche en modification (nom, alias,
///   valeurs /100 g) ;
/// - Bouton « + » : création manuelle, avec suggestion IA des valeurs ;
/// - Swipe : suppression, avec confirmation (v0.7.6).
///
/// Stateless : l'état vit dans le provider [Catalogue], les fiches
/// (dialogues) gèrent leur propre état.
class AlimentsPersoEcran extends StatelessWidget {
  const AlimentsPersoEcran({super.key});

  Future<void> _ajouter(BuildContext context) async {
    // Messenger capturé AVANT le dialogue : snackbar fiable même si
    // le contexte du dialogue est fermé à la reprise (leçon v0.8.2).
    final messenger = ScaffoldMessenger.of(context);
    final cree = await showDialog<AlimentCree>(
      context: context,
      builder: (context) => DialogNouvelAliment(
        onDemandeIa: (nom) => suggererValeursIa(context, nom),
        onValide: (nom, alias, valeurs) => context
            .read<Catalogue>()
            .ajouter(nom: nom, alias: alias, valeurs: valeurs),
      ),
    );
    if (cree == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text('« ${cree.nom} » ajouté au catalogue.')),
    );
  }

  Future<void> _modifier(BuildContext context, Aliment aliment) async {
    final messenger = ScaffoldMessenger.of(context);
    final modifie = await showDialog<AlimentCree>(
      context: context,
      builder: (context) => DialogNouvelAliment(
        titre: 'Modifier l\'aliment',
        nomInitial: aliment.nom,
        aliasInitial: aliment.alias.join(', '),
        valeursInitiales: aliment.valeurs,
        onDemandeIa: (nom) => suggererValeursIa(context, nom),
        onValide: (nom, alias, valeurs) => context.read<Catalogue>().modifier(
              aliment: aliment,
              nom: nom,
              alias: alias,
              valeurs: valeurs,
            ),
      ),
    );
    if (modifie == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text('« ${modifie.nom} » mis à jour.')),
    );
  }

  Future<void> _supprimer(BuildContext context, Aliment aliment) async {
    await context.read<Catalogue>().supprimer(aliment);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('« ${aliment.nom} » retiré du catalogue')),
    );
  }

  Future<void> _exporter(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    // Compteur capturé AVANT l'await : le message reste exact même si
    // le catalogue change pendant l'export.
    final nbAliments = context.read<Catalogue>().perso.length;
    try {
      final contenu = await ServiceBase.instance.exporterAlimentsPerso();
      // Utiliser share_plus pour proposer l'envoi par mail/cloud
      // (nécessite le package share_plus)
      // Pour l'instant, on affiche un snackbar avec le JSON et on copie
      // dans le presse-papiers pour que l'utilisateur puisse coller.
      await Clipboard.setData(ClipboardData(text: contenu));
      messenger.showSnackBar(
        SnackBar(
          content: Text('Catalogue exporté ($nbAliments aliments). '
              'Collez-le dans un fichier ou un mail.'),
          duration: const Duration(seconds: 8),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Échec de l\'export : $e')),
      );
    }
  }

  Future<void> _importer(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ctrl = TextEditingController();
    final importe = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importer un catalogue'),
        content: TextField(
          controller: ctrl,
          maxLines: 10,
          decoration: const InputDecoration(
            labelText: 'Collez le JSON exporté ici',
            hintText: '[{"nom":"...", "alias":[], "kcal":..., "proteines":..., "glucides":..., "lipides":...}]',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Importer'),
          ),
        ],
      ),
    );
    if (importe != true) return;
    try {
      final nb = await ServiceBase.instance.importerAlimentsPerso(ctrl.text);
      messenger.showSnackBar(
        SnackBar(
          content: Text('$nb aliments importés. Rafraîchissez la liste.')),
        );
      // Rafraîchir le catalogue
      await context.read<Catalogue>().charger();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Échec de l\'import : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<Catalogue>();
    final perso = catalogue.perso;

    return Scaffold(
      appBar: AppBar(
        title: Text('Mes aliments (${perso.length})'),
        actions: [
          IconButton(
            key: const Key('exporterAlimentsPerso'),
            icon: const Icon(Icons.save_alt),
            tooltip: 'Exporter',
            onPressed: () => _exporter(context),
          ),
          IconButton(
            key: const Key('importerAlimentsPerso'),
            icon: const Icon(Icons.upload_file),
            tooltip: 'Importer',
            onPressed: () => _importer(context),
          ),
        ],
      ),
      body: perso.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Aucun aliment personnel pour l\'instant.\n\n'
                  'Les aliments créés depuis un ajout libre ou depuis le '
                  'catalogue apparaissent ici. Touchez « Ajouter un '
                  'aliment » pour en créer un : l\'IA peut suggérer les '
                  'valeurs pour 100 g à partir du nom.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: perso.length,
              itemBuilder: (context, i) {
                final aliment = perso[i];
                final alias = aliment.alias.join(', ');
                return Dismissible(
                  key: ValueKey('perso-${aliment.id}'),
                  direction: DismissDirection.endToStart,
                  // Confirmation AVANT le dismissal (pattern v0.7.6) :
                  // un refus laisse la tuile en place.
                  confirmDismiss: (_) async => await confirmerSuppression(
                      context,
                      message:
                          'Supprimer « ${aliment.nom} » du catalogue ?'),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child:
                        const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) => _supprimer(context, aliment),
                  child: ListTile(
                    key: ValueKey('tuile-perso-${aliment.id}'),
                    leading: Icon(Icons.bookmark,
                        color: Colors.amber.shade700),
                    title: Text(aliment.nom),
                    subtitle: Text(
                      '${aliment.valeurs.kcal.round()} kcal / 100 g · '
                      'P ${aliment.valeurs.proteines.round()} g · '
                      'G ${aliment.valeurs.glucides.round()} g · '
                      'L ${aliment.valeurs.lipides.round()} g'
                      '${alias.isEmpty ? '' : ' · Alias : $alias'}',
                    ),
                    onTap: () => _modifier(context, aliment),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('fabAjouterPerso'),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un aliment'),
        onPressed: () => _ajouter(context),
      ),
    );
  }
}
