# Politique de confidentialité — Azimiam

Dernière mise à jour : décembre 2025

Éditeur : WildZimut (projet Azimiam, dépôt public : https://github.com/CharlieG42/Azimiam)

## Principe général

Azimiam est conçu pour fonctionner **entièrement sur votre appareil**. L'éditeur ne collecte, ne reçoit et ne conserve **aucune** de vos données personnelles. Il n'y a ni compte utilisateur, ni publicité, ni outil d'analyse (analytics), ni revente de données.

## Données stockées localement sur votre appareil

Toutes les données suivantes restent sur votre téléphone, dans le stockage privé de l'application :

- votre **profil** (taille, âge, sexe, niveau d'activité, objectif de poids) et vos **objectifs** nutritionnels ;
- votre **journal alimentaire** (repas, aliments, quantités, valeurs nutritionnelles), vos **favoris**, vos **aliments personnalisés** ;
- vos **pesées** et votre historique de progression ;
- vos **séances sportives** déclarées ;
- la **photo du repas** que vous prenez pour l'analyse (archivée dans l'app et affichée dans le journal) ;
- votre **clé API** du service d'IA vision et le nom du modèle choisi.

Vous pouvez exporter à tout moment une partie de ces données en CSV (journal, pesées, activités) depuis l'application. La suppression des données se fait en effaçant les données de l'application dans les réglages Android, ou en la désinstallant.

## Photo du repas et appel à un service d'IA tiers

Lorsque vous utilisez l'analyse photo, la photo de votre repas est transmise, **chiffrée (HTTPS)**, à l'API du service d'IA vision que vous avez vous-même configuré (par défaut l'API Mistral, `api.mistral.ai`), accompagnée de votre clé API personnelle. Cette transmission n'a lieu que sur votre action explicite (bouton d'analyse) et sert uniquement à identifier les aliments présents sur la photo.

- L'éditeur d'Azimiam ne reçoit, ne voit et ne conserve **aucune photo**.
- Le traitement est effectué par le prestataire d'IA choisi, selon sa propre politique de confidentialité (Mistral AI : https://mistral.ai/legal/privacy-policy).
- Sans clé API configurée, l'application fonctionne entièrement en saisie manuelle et **aucune donnée ne quitte jamais votre appareil**.

## Données Health Connect (Android 14+)

Avec votre autorisation explicite (écran d'autorisation Android « Santé Connect »), Azimiam **lit uniquement** sur votre appareil : séances sportives, pas, étages, poids, distance, calories totales et actives, sommeil et fréquence cardiaque. Ces données servent à remplir automatiquement votre journal d'activités et votre suivi. Elles ne sont **jamais transmises** à l'éditeur ni à aucun tiers.

## Données de santé et Play Store

Azimiam déclare à Google Play la lecture de données de santé via Health Connect. Ces données sont traitées **localement uniquement** et ne sont ni partagées ni vendues.

## Vos droits (RGPD)

Conformément au RGPD, vous disposez de droits d'accès, de rectification, d'effacement, d'opposition et de portabilité sur les données stockées dans l'application. Comme tout est local, vous exercez ces droits directement dans l'application (modification/suppression des repas, pesées, activités, aliments) ou en effaçant les données de l'app. Pour toute question : ouvrir une issue sur https://github.com/CharlieG42/Azimiam.

## Modifications

Cette politique peut être mise à jour ; la version en vigueur est celle publiée avec l'application et sur le dépôt du projet.
