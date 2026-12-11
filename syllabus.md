# Syllabus - OWASP pour les applications web et les API

## 1. Fiche signalétique

| Rubrique | Contenu |
| --- | --- |
| Intitulé | OWASP pour les applications web et les API |
| Titre visé | TP - Concepteur développeur d'applications (RNCP37873), niveau 6, certificateur Ministère du Travail et des Solidarités |
| Blocs | RNCP37873BC01 - Développer une application sécurisée ; RNCP37873BC02 - Concevoir et développer une application sécurisée organisée en couches ; RNCP37873BC03 - Préparer le déploiement d'une application sécurisée |
| Durée | 2 jours, soit 14 heures |
| Mode de déroulement | Mixte : la formation peut se dérouler en présentiel, en distanciel ou en mode mixte |
| Encadrement | Formateur ou formatrice |
| Évaluation | Formative : QCM de 19 questions et TP-04 avec rapport de preuves |

## 2. Public visé

Personnes qui préparent le titre professionnel TP - Concepteur développeur d'applications (RNCP37873), niveau 6. Le module contribue aux trois blocs obligatoires du titre. Aucun bloc optionnel n'est visé.

## 3. Prérequis

- Avoir suivi les modules Python pour les API et Tests logiciels avec Python, ou disposer d'un niveau équivalent.
- Savoir écrire une API REST avec FastAPI, la brancher sur une base SQLite avec SQLModel et lire un contrat OpenAPI.
- Pour le TP-04, disposer du socle applicatif API de réservation du parcours et du labo du TP-04, posé au tag indiqué dans son mode d'emploi.
- Utiliser Python 3.12 ou une version plus récente.
- Disposer d'un terminal et d'un éditeur de texte ; aucun environnement de développement n'est imposé.
- Connaître les bibliothèques du socle : fastapi, sqlmodel, pytest, bcrypt et pyjwt.
- Docker est facultatif.

## 4. Objectifs pédagogiques et contribution au bloc

### Objectifs pédagogiques

- O1. Lire l'OWASP Top 10 et l'API Security Top 10 pour ce qu'ils sont, un panorama de risques et non une certification.
- O2. Nommer le défaut derrière un symptôme, et distinguer une faille de contrôle d'accès d'une injection ou d'un défaut de configuration.
- O3. Reproduire un défaut sur une API de test, dans un cadre borné, puis le corriger et prouver la correction.
- O4. Choisir une parade proportionnée, avec sa bibliothèque, son coût et ce qu'elle ne couvre pas.
- O5. Écrire un journal qui sert une enquête sans devenir lui-même une fuite de données personnelles.

### Contribution aux blocs du titre

| Bloc | Intitulé | Compétences travaillées |
| --- | --- | --- |
| RNCP37873BC01 | Développer une application sécurisée | Développer des composants métier |
| RNCP37873BC02 | Concevoir et développer une application sécurisée organisée en couches | Définir l'architecture logicielle d'une application ; Développer des composants d'accès aux données SQL et NoSQL |
| RNCP37873BC03 | Préparer le déploiement d'une application sécurisée | Préparer et exécuter les plans de tests d'une application ; Préparer et documenter le déploiement d'une application ; Contribuer à la mise en production dans une démarche DevOps |

## 5. Programme

Le module se déroule sur 2 journées de 7 heures, de 9h00 à 12h30 et de 13h30 à 17h00, avec une pause déjeuner de 12h30 à 13h30. Les chapitres sont étudiés en lecture guidée et leurs exercices sont traités en séance. Le TP-04 est lancé en séance et peut être poursuivi hors séance ; son corrigé sert de référence pour la relecture. Le QCM formatif se réalise sur l'outil d'évaluation en ligne, sans limitation de temps.

### Journée 1

| Horaire | Phase | Contenu | Objectifs |
| --- | --- | --- | --- |
| 9h00 - 9h30 | Accueil et cadre | Objectifs, prérequis, cadre de sécurité du labo, dispositif d'évaluation | O1 à O5 |
| 9h30 - 10h45 | Chapitre 01 | OWASP, ses référentiels et leur impact ; exercices 1 et 2 | O1, O2 |
| 10h45 - 12h30 | Chapitre 02 | Lire l'OWASP Top 10 2025 et l'API Security Top 10 2023 ; exercices 3 et 4 | O1, O2 |
| 12h30 - 13h30 | Pause déjeuner | | |
| 13h30 - 15h15 | Chapitre 03 | Contrôle d'accès défaillant ; exercices 5 et 6 | O2, O3, O4 |
| 15h15 - 17h00 | Chapitre 04 | Injections ; exercices 7 et 8 | O2, O3, O4 |

### Journée 2

| Horaire | Phase | Contenu | Objectifs |
| --- | --- | --- | --- |
| 9h00 - 10h30 | Chapitres 05 et 06 | Conception non sécurisée et flux métier sensibles ; authentification défaillante ; exercices 9, 10 et 11 | O2, O3, O4 |
| 10h30 - 12h30 | Chapitres 07 et 08 | Configuration, supply chain et intégrité ; défaillances cryptographiques ; exercices 12 et 13 | O2, O3, O4 |
| 12h30 - 13h30 | Pause déjeuner | | |
| 13h30 - 15h00 | Chapitres 09 et 10 | Consommation de ressources, SSRF, inventaire et API tierces ; journalisation, alerting et conditions exceptionnelles ; exercices 14, 15 et 16 | O2, O3, O4, O5 |
| 15h00 - 16h45 | TP-04 | Remettre en sécurité une API vulnérable : six familles, tests de non-régression, rapport de preuves et carte des cinq repères | O2, O3, O4, O5 |
| 16h45 - 17h00 | Synthèse | Auto-évaluation du TP-04, présentation du corrigé et du QCM formatif | O1 à O5 |

## 6. Méthodes pédagogiques

- Lecture guidée des chapitres, apports structurés et exercices d'application.
- Travail sur une API de réservation locale, avec des données fictives. Aucun déploiement, aucune cible réelle et aucun compte réel.
- Démarche "reproduire, corriger, prouver" : chaque défaut est reproduit sur le labo, corrigé côté serveur, puis couvert par un test qui échoue avant le correctif et passe après.
- Exercices individuels et en petits groupes, suivis d'une correction collective.
- Le corrigé du TP-04 sert de référence pour la seconde passe : il donne, famille par famille, le code attendu, la preuve et la limite du correctif.
- Le formateur ou la formatrice anime les séances, guide les exercices et relit les preuves. En présentiel, il ou elle est sur place ; à distance, il ou elle intervient à distance.
- QCM formatif et auto-évaluation du TP-04 pour situer les acquis.

## 7. Moyens

- Le mode de déroulement est mixte : une salle en présentiel ou une connexion à distance selon le choix retenu.
- Un poste de travail par apprenant avec Python 3.12 ou plus récent, FastAPI, SQLModel, pytest, bcrypt et PyJWT ; Docker est facultatif.
- Le dépôt du cours, le socle applicatif API de réservation, le labo du TP-04 et son jeu de données fictif ; l'API se lie à 127.0.0.1.
- Les supports de cours : chapitres, glossaire, énoncé et corrigé du TP-04, mode d'emploi du labo.
- Un outil d'évaluation en ligne (LMS) pour le QCM.
- Un formateur ou une formatrice.

## 8. Modalités d'évaluation

L'évaluation du module est formative et ne donne pas lieu à une note certificative. Elle ne remplace pas les épreuves du titre, qui relèvent du certificateur.

- QCM formatif OWASP pour les applications web et les API : 19 questions, dont 17 à choix unique et 2 à réponses multiples, 1 point par question. Une seule tentative, temps non limité, correction commentée affichée, aucune note minimale et aucun report au bulletin. Le QCM se réalise sur l'outil d'évaluation en ligne (LMS).
- TP-04 formatif : six familles de défauts à corriger, six correctifs côté serveur, des tests de non-régression, un rapport de preuves par famille, la carte des cinq catégories laissées en repère et un README de rendu. Chaque ligne du rapport porte la reproduction, le correctif, une preuve avant, une preuve après et la limite du correctif. Le TP est relu en seconde passe et complété par une auto-évaluation.

## 9. Accessibilité

La formation peut se dérouler en présentiel, en distanciel ou en mode mixte, ce qui permet de choisir le format le plus adapté au lieu de suivi. Les supports sont fournis en texte structuré, avec des exemples de code copiables, et les séances à distance nécessitent une connexion internet et un navigateur. Les exercices se font sur un poste de travail local ; Docker reste facultatif.

## 10. Ressources

### Chapitre 01 - OWASP, ses référentiels et leur impact

Résumé : le chapitre présente OWASP comme une fondation qui publie des documents publics, distingue le Top 10, l'ASVS, les Cheat Sheets, le WSTG et Dependency-Check, et explique comment une catégorie entre au classement. Il analyse aussi quatre coûts d'un incident à partir de trois cas publics.

Portée : contribue à O1, en apprenant à lire chaque référentiel pour ce qu'il est, et à O2, en distinguant une cause d'un coût et une famille de défauts d'un symptôme.

### Chapitre 02 - Lire l'OWASP Top 10 2025 et l'API Security Top 10 2023

Résumé : le chapitre donne les dix catégories du Top 10 2025 et les dix de l'API Security Top 10 2023, leurs correspondances, leurs changements de millésime et la carte des six familles travaillées en atelier et des cinq catégories laissées en repère. Il montre comment traduire une catégorie en propriété vérifiable.

Portée : contribue à O1 et O2, et prépare O3 en situant les six familles que le labo met à l'épreuve.

### Chapitre 03 - Contrôle d'accès défaillant

Résumé : le chapitre sépare authentification et autorisation, puis traite les niveaux objet, fonction et propriété. Il montre où placer le contrôle côté serveur, comment choisir entre 403 et 404, comment définir un schéma de sortie et comment écrire le test qui échoue avant le correctif.

Portée : contribue à O2, O3 et O4, en nommant le défaut, en le reproduisant sur le labo et en choisissant une parade vérifiable.

### Chapitre 04 - Injections

Résumé : le chapitre explique le passage d'une donnée à une instruction, la concaténation, la requête paramétrée, l'injection de commande et de chemin, puis la validation et le test de non-régression.

Portée : contribue à O2, O3 et O4, en reliant le mécanisme de l'injection à la couche qui l'interprète et à la preuve qui la ferme.

### Chapitre 05 - Conception non sécurisée et flux métier sensibles

Résumé : le chapitre montre les défauts nés d'une exigence absente, construit un modèle de menace en trois questions, distingue un abus de volume d'un défaut d'implémentation et transforme un scénario d'abus en exigence vérifiable et en tests.

Portée : contribue à O2 et O4, en nommant une faille de conception et en choisissant une règle proportionnée, et à O3, en écrivant les tests qui la vérifient.

### Chapitre 06 - Authentification défaillante

Résumé : le chapitre distingue authentification, session et jeton, puis traite les réponses de connexion trop bavardes, le stockage des mots de passe avec bcrypt, la limitation des tentatives et la validation des jetons.

Portée : contribue à O2, O3 et O4, en nommant le défaut, en le reproduisant et en choisissant une bibliothèque éprouvée avec ses limites.

### Chapitre 07 - Configuration, supply chain et intégrité

Résumé : le chapitre traite la configuration exposée, les dépendances directes, transitives et figées, l'audit hors ligne, l'intégrité des artefacts et le contrôle de configuration dans le pipeline.

Portée : contribue à O2, O3 et O4, en reliant un défaut de configuration ou de chaîne d'approvisionnement à un contrôle exécutable.

### Chapitre 08 - Défaillances cryptographiques

Résumé : le chapitre classe les états de la donnée, distingue encoder, chiffrer, hacher et signer, précise ce que TLS protège, traite la clé hors du dépôt et les quatre mauvais usages cryptographiques les plus fréquents.

Portée : contribue à O2 et O4, en nommant la garantie attendue et en reconnaissant le moment où la décision revient à un spécialiste.

### Chapitre 09 - Consommation de ressources, SSRF, inventaire et API tierces

Résumé : le chapitre traite les ressources non bornées, la pagination et le débit, la SSRF et sa liste d'autorisation, l'inventaire des API exposées et la validation des réponses d'API tierces.

Portée : contribue à O2, O3 et O4, en distinguant une réponse non bornée d'un défaut d'implémentation et en écrivant les refus qui bornent l'usage.

### Chapitre 10 - Journalisation, alerting et conditions exceptionnelles

Résumé : le chapitre choisit les événements de sécurité qui méritent une ligne, définit les champs autorisés et les valeurs interdites, traite les conditions exceptionnelles mal gérées, sépare le message client de la trace serveur et vérifie qu'une alerte se déclenche.

Portée : contribue à O5, en écrivant un journal utile sans fuite, et à O2 et O3, en nommant et en prouvant le comportement en cas d'incident.

### TP-04 - Remettre en sécurité une API vulnérable

Résumé : le TP-04 remet une API de réservation dans l'état où six défauts sont ouverts, puis demande de les refermer un par un avec une preuve par famille, tout en situant cinq catégories laissées en repère. Le rendu comprend le code corrigé, les tests de non-régression, un rapport de preuves qui nomme la limite de chaque correctif et un README de rendu.

Portée : contribue à O2, O3, O4 et O5, et synthétise les chapitres 03, 04, 06 et 10.

### TP-04 - Corrigé

Résumé : le corrigé donne les six correctifs famille par famille, avec le code attendu, la ligne qui change, la requête et la réponse avant et après, puis la limite de chaque correctif. Il situe aussi ce que le TP suivant reprend de l'état corrigé et ce qui reste ouvert.

Portée : contribue à O3 et O4, en fournissant la référence de relecture qui distingue une correction prouvée d'un simple test passé au vert, et à O5, en montrant ce qu'une ligne de journal doit taire.

### Labo du TP-04

Résumé : le labo contient six patches qui ouvrent les six fautes, six tests attendus et un script de vérification ; il se pose sur le socle applicatif API de réservation du parcours et se lance uniquement en local, sur 127.0.0.1, avec un jeu de données fictif. Il ne contient aucun compte réel.

Portée : contribue à O3 et O4, en fournissant le support reproductible des six familles et le verdict qui accompagne chaque correctif.

### Annexe A - Glossaire et ressources

Résumé : l'annexe définit les termes du module dans le sens qu'il leur donne et réunit les références officielles.

Portée : soutient O1 et O2, en fixant le vocabulaire commun, et accompagne O3 à O5 pendant les exercices.

### Références externes

- OWASP Top 10 2025 : https://owasp.org/Top10/2025/
- OWASP API Security Top 10 2023 : https://owasp.org/API-Security/editions/2023/en/0x11-t10/
- France Compétences, fiche RNCP37873 : https://www.francecompetences.fr/recherche/rncp/37873/

## 11. Mise à jour

- Date de dernière mise à jour du syllabus : 11 décembre 2026.
- Version du cours : v0.0.5.
- Référentiel RNCP37873 consulté le 11 décembre 2026 : https://www.francecompetences.fr/recherche/rncp/37873/
