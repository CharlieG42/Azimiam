import 'package:flutter/material.dart';

import '../models/valeurs.dart';
import '../services/service_ia.dart';
import '../services/service_reglages.dart';

/// Suggère les valeurs /100 g d'un aliment via la couche IA configurée
/// dans les réglages (v0.8.4 : aide au remplissage de la fiche d'un
/// aliment personnalisé).
///
/// Affiche elle-même les erreurs (snackbar) et renvoie null en cas
/// d'échec : prévue comme callback [DialogNouvelAliment.onDemandeIa].
/// Le messenger est capturé AVANT l'await : le dialogue peut être fermé
/// pendant que la requête IA est en vol (leçon v0.8.2).
Future<ValeursNutritionnelles?> suggererValeursIa(
  BuildContext context,
  String nom,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final reglages = await ServiceReglages.charger();
    if (reglages.cleApi.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content:
              Text('Renseignez la clé API dans les réglages pour utiliser l\'IA.'),
        ),
      );
      return null;
    }
    final service = ServiceIa(
      cleApi: reglages.cleApi,
      baseUrl: reglages.baseUrl,
      modele: reglages.modele,
    );
    return await service.proposerValeurs(nom);
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(ServiceIa.messageErreur(e))),
    );
    return null;
  }
}
