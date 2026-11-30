import 'package:flutter/material.dart';

import '../models/valeurs.dart';

/// Résultat de la création d'un aliment ([DialogNouvelAliment] renvoie
/// une instance au pop en cas de succès).
class AlimentCree {
  final String nom;
  final List<String> alias;
  final ValeursNutritionnelles valeurs;


  const AlimentCree({
    required this.nom,
    required this.alias,
    required this.valeurs,
  });
}

/// Boîte de dialogue de création/modification d'un aliment (catalogue ou
/// ligne hors base) : nom (pré-remplissable via [nomInitial]), alias
/// optionnels, valeurs pour 100 g (pré-remplissables via [valeursInitiales]
/// en mode modification).
///
/// [onValide] enregistre l'aliment et renvoie un message d'erreur
/// lisible, ou null si tout s'est bien passé : le dialogue se ferme
/// alors en renvoyant la fiche créée (pop), et reste ouvert sinon.
///
/// v0.8.4 : [titre] adapte l'en-tête (« Modifier l'aliment »),
/// [aliasInitial] et [valeursInitiales] pré-remplissent la fiche, et
/// [onDemandeIa] (fourni par l'appelant) affiche le bouton « Suggérer
/// les valeurs (IA) » qui remplit les champs avec les valeurs /100 g
/// proposées par le modèle. L'IA n'écrase jamais sans prévenir : les
/// valeurs arrivent dans les champs, l'utilisateur vérifie et enregistre.
class DialogNouvelAliment extends StatefulWidget {
  final String? nomInitial;
  final String titre;
  final String? aliasInitial;
  final ValeursNutritionnelles? valeursInitiales;
  final Future<String?> Function(
    String nom,
    List<String> alias,
    ValeursNutritionnelles valeurs,
  ) onValide;

  /// Aide IA : renvoie les valeurs /100 g suggérées pour le nom saisi,
  /// ou null si la suggestion a échoué (l'appelant affiche l'erreur).
  final Future<ValeursNutritionnelles?> Function(String nom)? onDemandeIa;

  const DialogNouvelAliment({
    super.key,
    this.nomInitial,
    this.titre = 'Ajouter un aliment au catalogue',
    this.aliasInitial,
    this.valeursInitiales,
    required this.onValide,
    this.onDemandeIa,
  });

  @override
  State<DialogNouvelAliment> createState() => _DialogNouvelAlimentState();
}

class _DialogNouvelAlimentState extends State<DialogNouvelAliment> {
  late final TextEditingController _nomCtl;
  final _aliasCtl = TextEditingController();
  final _kcalCtl = TextEditingController();
  final _protCtl = TextEditingController();
  final _glucCtl = TextEditingController();
  final _lipCtl = TextEditingController();
  bool _enregistre = false;
  bool _enIa = false;

  @override
  void initState() {
    super.initState();
    _nomCtl = TextEditingController(text: widget.nomInitial ?? '');
    if (widget.aliasInitial != null) {
      _aliasCtl.text = widget.aliasInitial!;
    }
    final initiales = widget.valeursInitiales;
    if (initiales != null) {
      _kcalCtl.text = _format(initiales.kcal);
      _protCtl.text = _format(initiales.proteines);
      _glucCtl.text = _format(initiales.glucides);
      _lipCtl.text = _format(initiales.lipides);
    }
  }

  static String _format(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v
        .toStringAsFixed(1)
        .replaceFirst(RegExp(r'\.0$'), '');
  }

  @override
  void dispose() {
    _nomCtl.dispose();
    _aliasCtl.dispose();
    _kcalCtl.dispose();
    _protCtl.dispose();
    _glucCtl.dispose();
    _lipCtl.dispose();
    super.dispose();
  }

  double? _lire(TextEditingController ctl) =>
      double.tryParse(ctl.text.replaceAll(',', '.'));

  Future<void> _valider() async {
    final nom = _nomCtl.text.trim();
    final kcal = _lire(_kcalCtl);
    if (nom.isEmpty || kcal == null || kcal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nom et calories / 100 g sont requis.')),
      );
      return;
    }
    setState(() => _enregistre = true);
    final alias = _aliasCtl.text
        .split(',')
        .map((a) => a.trim())
        .where((a) => a.isNotEmpty)
        .toList();
    final valeurs = ValeursNutritionnelles(
      kcal: kcal,
      proteines: _lire(_protCtl) ?? 0,
      glucides: _lire(_glucCtl) ?? 0,
      lipides: _lire(_lipCtl) ?? 0,
    );
    final erreur = await widget.onValide(nom, alias, valeurs);
    if (!mounted) return;
    setState(() => _enregistre = false);
    if (erreur != null) {
      // Le dialogue reste ouvert : l'utilisateur corrige.
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erreur)));
      return;
    }
    Navigator.pop(
        context, AlimentCree(nom: nom, alias: alias, valeurs: valeurs));
  }

  /// Demande les valeurs /100 g à l'IA pour le nom saisi et remplit
  /// les champs. L'appelant ([onDemandeIa]) gère l'erreur et affiche le
  /// message : ici on ne fait que remplir en cas de succès.
  Future<void> _suggererIa() async {
    final nom = _nomCtl.text.trim();
    if (nom.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Saisissez d\'abord un nom, l\'IA suggère les valeurs.')),
      );
      return;
    }
    setState(() => _enIa = true);
    final valeurs = await widget.onDemandeIa!(nom);
    if (!mounted) return;
    setState(() => _enIa = false);
    if (valeurs == null) return; // l'appelant a affiché l'erreur
    _kcalCtl.text = _format(valeurs.kcal);
    _protCtl.text = _format(valeurs.proteines);
    _glucCtl.text = _format(valeurs.glucides);
    _lipCtl.text = _format(valeurs.lipides);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text(
              'Valeurs suggérées par l\'IA : vérifiez-les avant d\'enregistrer.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('dialogNouvelAliment'),
      title: Text(widget.titre),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('champNomAliment'),
              controller: _nomCtl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration:
                  const InputDecoration(labelText: 'Nom de l\'aliment *'),
            ),
            if (widget.onDemandeIa != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('boutonSuggererIa'),
                icon: _enIa
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_outlined),
                label: const Text('Suggérer les valeurs (IA)'),
                onPressed: _enIa ? null : _suggererIa,
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _aliasCtl,
              decoration: const InputDecoration(
                labelText: 'Alias de recherche (optionnel)',
                hintText:
                    'Séparés par des virgules (ex. : patate, pomme de terre)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _kcalCtl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Calories / 100 g *', suffixText: 'kcal'),
            ),
            TextField(
              controller: _protCtl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Protéines / 100 g', suffixText: 'g'),
            ),
            TextField(
              controller: _glucCtl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Glucides / 100 g', suffixText: 'g'),
            ),
            TextField(
              controller: _lipCtl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Lipides / 100 g', suffixText: 'g'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          key: const Key('boutonEnregistrerAliment'),
          onPressed: _enregistre ? null : _valider,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
