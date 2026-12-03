# Fiche Play Store — Azimiam (v0.8.4)

Éléments prêts à copier-coller dans la [Play Console](https://play.google.com/console). Package : `wildzimut.azimiam`.

## Fichiers fournis dans `play_store/`

| Fichier | Usage Play Console |
| --- | --- |
| `logo_512.png` | Icône de l'application (512×512, PNG, sans transparence) |
| `feature_graphic_1024x500.png` | Image de présentation (1024×500) |
| `privacy_policy.md` / `privacy_policy_en.md` | Politique de confidentialité à héberger (voir § URL ci-dessous) |

Captures d'écran téléphone à téléverser depuis `assets/` (1080×2340) :
`Screenshot_20261121_110736.jpg`, `Screenshot_20261121_110755.jpg`, `Screenshot_20261121_110822.jpg`.
Vidéos de démo disponibles : `assets/Screen_Recording_*.mp4` (onglet « Vidéo »).

## URL de la politique de confidentialité (obligatoire)

Play exige une URL **hébergée**. Le plus simple : activer GitHub Pages sur ce dépôt (Settings → Pages → branche `main`, dossier `/` ou `/play_store`), l'URL sera alors :
`https://charlieg42.github.io/Azimiam/play_store/privacy_policy.html` (ou `.md` selon la config Pages).

## Informations de l'application

- **Titre** : `Azimiam`
- **Description courte** (≤ 80 caractères) :
  > Compteur de calories par photo de repas. L'IA identifie, vous corrigez.
- **Description longue** (≤ 4000 caractères) :
  > Azimiam compte vos calories et nutriments à partir d'une simple photo de votre assiette.
  >
  > **Comment ça marche** : photographiez votre repas, une IA de vision identifie les aliments et estime les quantités, vous corrigez en quelques secondes, et les valeurs nutritionnelles sont calculées localement à partir d'une base d'aliments embarquée. L'IA identifie, elle ne calcule jamais.
  >
  > **Fonctionnalités**
  > - Photo du repas (caméra ou galerie) → analyse par IA vision, correction rapide des quantités
  > - Journal quotidien : calories, protéines, glucides, lipides vs vos objectifs
  > - Base de ~136 aliments avec recherche multi-mots, aliments personnalisés
  > - Profil & IMC : objectifs caloriques calculés automatiquement (Mifflin-St Jeor)
  > - Suivi de progression : courbe de poids, moyennes 7/30 jours, graphiques
  > - Activités sportives avec calcul des calories (MET), import automatique des séances, pas, étages, sommeil et fréquence cardiaque depuis Health Connect (montre Garmin)
  > - Suivi de l'hydratation
  > - Favoris et repas fréquents, export CSV du journal
  >
  > **Confidentialité** : toutes vos données restent sur votre téléphone (SQLite local). Seule la photo du repas est envoyée — chiffrée, et uniquement sur votre action — à l'API d'IA que vous avez vous-même configurée. Sans clé API, l'app fonctionne entièrement hors ligne en saisie manuelle. Aucune publicité, aucun traqueur.
  >
  > Azimiam est un outil d'information, pas un dispositif médical.
- **Catégorie** : Santé et remise en forme
- **Âge cible** : tout public (PEGI 3 / tout public)

## Déclaration « Data safety » (à cocher dans Play Console)

| Type de donnée | Collectée ? | Partagée ? | Traitement |
| --- | --- | --- | --- |
| Données de santé et de forme physique (Health Connect : séances, pas, étages, poids, sommeil, FC, calories) | Oui | **Non** | Traitée uniquement sur l'appareil |
| Photos et vidéos (photo du repas) | Oui | **Oui, avec un tiers** | Envoyée chiffrée à l'API d'IA choisie par l'utilisateur (Mistral par défaut), uniquement sur son action, jamais conservée par l'éditeur |
| Informations personnelles (profil : âge, sexe, taille) | Oui | **Non** | Stockée localement uniquement |
| Identifiants (clé API de l'utilisateur) | Oui | **Non** | Stockée localement uniquement |

Préciser dans le questionnaire : données de santé **non** utilisées pour la publicité, **non** revendues, **non** transférées ; photo transmise à un prestataire de traitement (Mistral AI) à la demande de l'utilisateur, supprimable via les réglages de l'app.

## App Access / autorisations sensibles

- **Health Connect** : l'app déclare les permissions `health.READ_*` (séances, pas, étages, poids, distance, calories, sommeil, FC). Justification : import automatique des données de la montre Garmin via le partage Health Connect de Garmin Connect. À démontrer dans la vidéo de démo Play si demandé.
- **Appareil photo / galerie** (`image_picker`) : pour photographier le repas. À déclarer si une vidéo de démonstration est fournie.

## Publication de l'AAB

1. Le workflow `.github/workflows/build-aab.yml` produit `azimiam-v<version>-<build>.aab` **signé avec la clé release** (secrets `ANDROID_KEYSTORE_*`) à chaque push sur `main`, téléchargeable via l'artefact `azimiam-release-aab` ou la Release GitHub.
2. Build manuel local équivalent :
   ```bash
   find android -name '*.b64' | while read f; do base64 -d "$f" > "${f%.b64}"; rm "$f"; done
   flutter pub get
   flutter build appbundle --release   # signé release si android/key.properties présent
   # résultat : build/app/outputs/bundle/release/app-release.aab
   ```
3. Dans Play Console : **Production → Créer une version**, téléverser l `.aab`, renseigner les notes de version, compléter la fiche ci-dessus, puis soumettre à la révision.

**Important** : le `versionCode` doit être strictement croissant à chaque upload (la CI utilise le numéro de run GitHub ; en build manuel, incrémenter le `+N` dans `pubspec.yaml`).
