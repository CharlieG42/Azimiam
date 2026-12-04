import 'package:flutter/material.dart';

/// Dialogue de saisie d'un nom court (modèles de repas, v0.8.5).
///
/// Le TextEditingController vit DANS le dialogue (StatefulWidget) : il
/// n'est libéré qu'au démontage réel, une fois l'animation de fermeture
/// terminée. Le libérer juste après showDialog (ancien pattern) détruisait
/// le contrôleur alors que le champ encore affiché mettait à jour son
/// curseur, ce qui faisait planter le rendu à la fermeture.
///
/// Renvoie le texte saisi (trimmé), ou null si le dialogue est refermé
/// sans validation (Annuler, appui hors dialogue, bouton retour).
Future<String?> demanderNom(
  BuildContext context, {
  Key? cle,
  Key? cleBouton,
  required String titre,
  required String valeurInitiale,
  String libelle = 'Nom du modèle',
  String texteBouton = 'Enregistrer',
  String suffixe = '',
  bool numerique = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _DialogueNom(
      key: cle,
      cleBouton: cleBouton,
      titre: titre,
      valeurInitiale: valeurInitiale,
      libelle: libelle,
      texteBouton: texteBouton,
      suffixe: suffixe,
      numerique: numerique,
    ),
  );
}

class _DialogueNom extends StatefulWidget {
  const _DialogueNom({
    super.key,
    this.cleBouton,
    required this.titre,
    required this.valeurInitiale,
    required this.libelle,
    required this.texteBouton,
    required this.suffixe,
    required this.numerique,
  });

  final Key? cleBouton;
  final String titre;
  final String valeurInitiale;
  final String libelle;
  final String texteBouton;
  final String suffixe;
  final bool numerique;

  @override
  State<_DialogueNom> createState() => _DialogueNomState();
}

class _DialogueNomState extends State<_DialogueNom> {
  late final TextEditingController _controleur =
      TextEditingController(text: widget.valeurInitiale);

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titre),
      content: TextField(
        controller: _controleur,
        autofocus: true,
        keyboardType: widget.numerique
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        decoration: InputDecoration(
          labelText: widget.libelle,
          suffixText: widget.suffixe.isEmpty ? null : widget.suffixe,
        ),
        onSubmitted: (v) => Navigator.pop(context, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          key: widget.cleBouton,
          onPressed: () => Navigator.pop(context, _controleur.text.trim()),
          child: Text(widget.texteBouton),
        ),
      ],
    );
  }
}
