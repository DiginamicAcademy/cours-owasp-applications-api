<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/Logo-diginamic-color-blk.png">
    <img src="assets/Logo-diginamic-color.svg" alt="Diginamic Formation" width="358">
  </picture>
</p>

# OWASP pour les applications web et les API

Module de 2 jours du parcours API Python, pour le titre de Concepteur
développeur d'applications (CDA, RNCP37873).

## Objectifs

À l'issue de ce module, vous serez capable de :

- **lire** l'OWASP Top 10 et l'API Security Top 10 pour ce qu'ils sont, un panorama de risques et non une certification ;
- **nommer** le défaut derrière un symptôme, et distinguer une faille de contrôle d'accès d'une injection ou d'un défaut de configuration ;
- **reproduire** un défaut sur une API de test, dans un cadre borné, puis le corriger et prouver la correction ;
- **choisir** une parade proportionnée, avec sa bibliothèque, son coût et ce qu'elle ne couvre pas ;
- **écrire** un journal qui sert une enquête sans devenir lui-même une fuite de données personnelles.

## Sommaire

| # | Chapitre | # | Chapitre |
| --- | --- | --- | --- |
| 01 | [OWASP, ses référentiels et leur impact](01-owasp-et-impact.md) | 06 | [Authentification défaillante](06-authentification-defaillante.md) |
| 02 | [Lire l'OWASP Top 10 2025 et l'API Security Top 10 2023](02-lire-les-top-10.md) | 07 | [Configuration, supply chain et intégrité](07-configuration-supply-chain-integrite.md) |
| 03 | [Contrôle d'accès défaillant](03-controle-acces.md) | 08 | [Défaillances cryptographiques](08-cryptographie.md) |
| 04 | [Injections](04-injections.md) | 09 | [Consommation de ressources, SSRF, inventaire et API tierces](09-risques-api.md) |
| 05 | [Conception non sécurisée et flux métier sensibles](05-conception-et-flux-metier.md) | 10 | [Journalisation, alerting et conditions exceptionnelles](10-journalisation-exceptions.md) |
| | | A | [Glossaire et ressources](A-Glossaire-et-ressources.md) |

### Et après les chapitres

|  | Support |
| --- | --- |
| 🟢 | [TP-04, remettre en sécurité une API vulnérable](11-TP-04-api-vulnerable.md) |

## Organisation

- Durée : 2 jours.
- Modalité : mixte (présentiel ou distanciel).
- Encadrement : formateur.
- Auteur : Robin Hotton (robinhotton).

## Prérequis

Les modules Python pour les API et Tests logiciels avec Python, ou un niveau
équivalent, sont nécessaires : savoir écrire une API REST avec FastAPI, la
brancher sur une base SQLite avec SQLModel, et lire un contrat OpenAPI.

- **Python 3.12 ou plus récent.** Les exemples du cours sont écrits pour cette version.
- **Un terminal** et un éditeur de texte ; aucun environnement de développement imposé.
- **Les bibliothèques du socle** : `fastapi`, `sqlmodel`, `pytest`, `bcrypt`, `pyjwt`.
- **Docker**, facultatif.

## Un cadre, avant tout le reste

Les défauts étudiés le sont sur une application de test, en local, avec des
données inventées. Une application volontairement vulnérable ne se déploie
jamais et ne contient aucun compte réel : le TP-04 le répète dans son propre
sujet. Aucun chapitre ne fournit de charge utile directement réutilisable
contre un système qui ne serait pas le sien.

## Ce que le module ne couvre pas

Ni attaque réseau, ni exploitation d'une cible réelle, ni scanner automatique
présenté comme preuve suffisante, ni fournisseur d'identité réel, ni test de
charge. Les sujets correspondants sont nommés là où ils se situent, sans être
mis en oeuvre.
