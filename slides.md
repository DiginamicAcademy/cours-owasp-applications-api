---
marp: true
theme: default
style: |
  section {
    background: #121114;
    color: #ccc;
    font-size: 20px;
    padding: 60px;
    font-family: "Segoe UI", "Noto Sans", sans-serif;
  }
  h1, h2, h3 { color: #8393f0; }
  h1 { font-size: 50px; }
  h2 { font-size: 34px; }
  h3 { font-size: 26px; }
  strong { color: inherit; font-weight: 700; }
  table { font-size: 0.85em; }
  section img { max-height: 360px; }
  section pre { font-size: 0.9em; }
  section .glossaire { position: absolute; left: 150px; right: 90px; bottom: 31px; font-size: 0.6em; line-height: 1.2; color: #c8c4d0; text-align: center; }
  section tr, section td { background-color: transparent !important; }
  section th { background-color: #272133 !important; font-weight: bolder; }
  th { color: #8393f0; }
  pre { background: #17151a; color: #ccc; }
  pre code, pre code.hljs, .hljs { color: inherit !important; }
  blockquote { border-left: 4px solid #67b26f; padding-left: 16px; color: inherit; opacity: 0.9; font-style: normal; }
  header { color: inherit; opacity: 0.7; font-size: 0.6em; }
  section.lead { justify-content: center; text-align: center; }
  section.lead h1 { font-size: 60px; }
  section.lead h2 { font-size: 26px; color: inherit; opacity: 0.72; font-weight: normal; }
  section.statement { justify-content: center; }
  section.statement h1 { font-size: 44px; }
  section.intercalaire { justify-content: center; text-align: center; }
  section.intercalaire h1 { font-size: 42px; }
  section.intercalaire h2 { font-size: 24px; color: inherit; opacity: 0.72; font-weight: normal; }
  section.intercalaire ul { font-size: 0.8em; text-align: left; display: inline-block; margin: 1.2em auto 0; }
  section.exercise { border-top: 10px solid #4a90d9; }
  section.correction { border-top: 10px solid #67b26f; }
  .hljs-keyword, .hljs-built_in { color: #8261f1; }
  .hljs-string { color: #298b52; }
  .hljs-number { color: #d24e45; }
  .hljs-comment { color: #717c88; }
  .hljs-title, .hljs-function { color: #9d6d0e; }
  .hljs-type, .hljs-params { color: #118797; }
paginate: true
header: "OWASP pour les applications web et les API"
footer: "![height:20px](assets/Logo-diginamic-color-blk.png)"
---

<!-- _class: lead -->
<!-- _header: "" -->
<!-- _paginate: false -->

# OWASP pour les applications web et les API

## Diagnostiquer puis corriger une application vulnérable

---

<!-- _class: statement -->
<!-- _header: "" -->

# Une liste de risques ne corrige rien.

Un Top 10 nomme des familles. Il ne dit pas laquelle des six routes du socle est ouverte, ni par quel appel on le prouve. Ce qui corrige, c'est un test qui échoue avant le correctif et passe après.

---

## Ce que couvre ce module

- Situer OWASP : ce qu'il publie, sous quelle licence, et ce qu'il ne délivre jamais.
- Lire les deux Top 10, puis traduire une catégorie en propriété qu'un test peut contredire.
- Ouvrir six familles sur le socle, les refermer côté serveur, et produire la preuve à chaque fois.
- Situer les cinq repères : conception, cryptographie, flux métier, inventaire, API tierces.

Vingt catégories lues, six familles travaillées en atelier, cinq repères situés : le reste du référentiel n'est pas couvert ici.

---

## Le programme du module

| # | Chapitre | Ce qu'il traite |
| --- | --- | --- |
| 01 | OWASP, ses référentiels et leur impact | une fondation, pas un label |
| 02 | Lire les deux Top 10 | vingt intitulés, et leurs correspondances |
| 03 | Contrôle d'accès défaillant | l'objet, la propriété, la fonction |
| 04 | Injections | la valeur qui devient syntaxe |
| 05 | Conception non sécurisée et flux métier | la faille née d'une exigence absente |
| 06 | Authentification défaillante | connexion, session, jeton |
| 07 | Configuration, supply chain et intégrité | le projet autour du code |
| 08 | Défaillances cryptographiques | quatre verbes, quatre garanties |
| 09 | Ressources, SSRF, inventaire, API tierces | ce que le client choisit |
| 10 | Journalisation et conditions exceptionnelles | ce qu'on retrouvera après |

- TP-04 : remettre en sécurité une API vulnérable
- Glossaire et ressources du module

---

<!-- _class: intercalaire -->
<!-- header: "01 - OWASP, ses référentiels et leur impact" -->
<!-- _header: "" -->

# 01 - OWASP, ses référentiels et leur impact




---

## I. Une communauté ouverte, sans affiliation commerciale

- Une fondation à but non lucratif, presque toutes les personnes bénévoles.
- Des outils, des standards, de la recherche, des livres, des fiches, des conférences.
- Aucune affiliation à une entreprise de technologie : c'est la condition du non-biais.

---

## II. La licence, c'est celle du document cité

- Le Top 10 2025 : Creative Commons Attribution, partage à l'identique, 4.0.
- Reprendre un extrait : dire d'où il vient, garder la même licence.
- Citer, c'est nommer le document, son millésime et son adresse.
- Un document sans mention de licence **n'est pas libre**.

---

## III. Ni audit, ni certificat : ce n'est pas sa nature

![OWASP publie les exigences et les méthodes, un tiers vérifie l'application contre un niveau, un rapport se lit, OWASP n'atteste rien](assets/deck/m6c01-qui-verifie.svg)

- OWASP publie des exigences et des méthodes, elle ne juge aucun système.
- L'ASVS 5.0.0 écrit qu'aucune certification se réclamant d'elle n'est approuvée.
- Un prestataire qui annonce une certification OWASP se trompe, ou vous trompe.
<div class="glossaire"><strong>OWASP</strong> : Open Worldwide Application Security Project, l'organisation qui publie le classement des risques applicatifs.</div>

---

## IV. Le mot référentiel recouvre quatre objets

| Objet | Ce qu'il autorise à dire |
| --- | --- |
| une liste de sensibilisation | ce sujet est connu, il a un nom |
| un standard d'exigences | ces exigences sont tenues, contre tel niveau |
| une méthode de test | voici comment on éprouve l'application |
| un outil | voici l'état constaté, à une date |

Seul le second se prête à une conformité, et il faut dire contre quel niveau, et vérifié par qui.

---

## V. Deux listes, deux millésimes, deux publics

| Liste | Objet couvert | Édition | Public |
| --- | --- | --- | --- |
| OWASP Top 10 | applications web | 2025 | interfaces et services |
| API Security Top 10 | API | 2023 | contrats d'échange |

Citer l'une pour parler de l'autre est **l'erreur de lecture la plus coûteuse**.
<div class="glossaire"><strong>API</strong> : Application Programming Interface, l'interface de programmation qu'un programme expose à un autre sous contrat.</div>

---

## VI. Ce qu'on en fait, ce qu'on n'en fait pas

| On en fait | On n'en fait pas |
| --- | --- |
| ouvrir une revue | une liste de courses à cocher |
| cadrer une discussion avec une direction | un plan de test |
| choisir les sujets d'une sensibilisation | une preuve de conformité |

Les deux listes sensibilisent : elles nomment des familles, elles ne prescrivent rien.

---

## VII. Un référentiel par question

| Document | Question à laquelle il répond | Forme |
| --- | --- | --- |
| ASVS | quelles exigences satisfaire, et comment les vérifier | exigences numérotées, 5.0.0 |
| Cheat Sheet Series | comment faire, concrètement, sur un sujet | fiches courtes, sans version unique |
| WSTG | comment tester, et dans quel ordre | guide de test, 4.2 |
| Dependency-Check | quelles dépendances portent une vulnérabilité connue | outil d'analyse de composition |

---

## VIII. L'ordre d'usage ne s'inverse pas

![Les exigences de l'ASVS, la recette des fiches, le test du WSTG, puis l'inventaire des dépendances](assets/deck/m6c01-chaine-de-usage.svg)

- L'ASVS écrit les exigences, la Cheat Sheet Series dit comment les tenir.
- Le WSTG dit comment éprouver, Dependency-Check couvre les dépendances.
- Partir de l'outil produit des rapports que personne ne sait lire.

---

## IX. Comment naît une catégorie

![Des résultats de test versés par des organisations, une enquête, une agrégation par l'équipe du projet, dix familles classées](assets/deck/m6c01-cycle-categorie.svg)

- Huitième édition : des résultats versés, une enquête, une agrégation.
- Une famille regroupe des faiblesses désignées par leur identifiant CWE.
- 3,73 % des applications testées portaient une faiblesse de A01.

---

## X. Une catégorie est un contenant de taille variable

| Catégorie | Faiblesses CWE regroupées | Catégorie | Faiblesses CWE regroupées |
| --- | --- | --- | --- |
| A01 | 40 | A04 | 32 |
| A02 | 16 | A05 | 38 |
| A03 | 5 |  |  |

Comparer deux catégories compare deux contenants. Ce qui n'est pas testé ne remonte pas : A09 manque aux données, faute d'outil.

---

## XI. Le rang n'est pas la gravité

![Un rang agrège la fréquence observée, l'exploitabilité et l'impact attendus, et le vote de la communauté](assets/deck/m6c01-rang-compose.svg)

- A03 a le moins d'occurrences de l'échantillon et arrive troisième.
- Un rang mêle fréquence, exploitabilité attendue et vote de la communauté.
- Votre application n'est pas dans l'échantillon : le rang ouvre une discussion.

---

## XII. Un code change de sens d'une édition à l'autre

- A03:2021 désignait Injection ; A03:2025 désigne Software Supply Chain Failures.
- Injection est descendue du troisième au cinquième rang, et porte A05.
- Un code cité sans son année **ne veut rien dire**.

---

## XIII. Une injection n'est pas un coût, c'est une cause

![Une faille d'un côté, quatre coûts de l'autre : données, service, confiance, obligations](assets/deck/m6c01-causes-et-couts.svg)

- Le coût, c'est la donnée exposée, le service arrêté, le client parti, l'amende.
- Le coût de données est le seul qui ne se répare pas.
- Corriger la faille solde le risque, **pas la facture**.
<div class="glossaire"><strong>injection</strong> : défaut où une valeur fournie par l'appelant devient du code exécuté.</div>

---

## XIV. Quatre coûts, quatre réparations

| Coût | Ce qui est perdu | Réparation |
| --- | --- | --- |
| données | des informations qui ne redeviennent jamais privées | jamais ; au mieux, des mesures pour les personnes touchées |
| service | la disponibilité pendant la remise en état | par la restauration, et le temps passé hors ligne |
| confiance | la réputation, une part de la clientèle | lentement, par la preuve et la durée |
| obligations | de l'argent, parfois une responsabilité personnelle | par le paiement, la notification, la mise en conformité |

---

## XV. Trois incidents, quatre colonnes

| Cas | Année | Le défaut retenu | Ce qui a été payé |
| --- | --- | --- | --- |
| Equifax | 2017 | un réseau non tenu à jour, sans mesures raisonnables | 147 millions de personnes ; au moins 575 millions de dollars |
| MOVEit Transfer | 2023 | une injection SQL, CVE-2023-34362, exploitée dès le 27 mai | les données des clients, le produit étant installé chez eux |
| Uber | 2016 | une clé d'accès publiée sur un site de partage de code | plus de 25 millions de noms et de courriels ; le silence a alourdi le règlement |

Le coût de service **n'apparaît dans aucun des trois** : il se paie à la correction.

---

## XVI. Ce qu'un Top 10 ne remplace pas

- Un audit : une liste énumère des familles, un audit **constate** des défauts.
- Une couverture : logique métier, règles internes, chaîne humaine, état réel.
- Un point de départ : votre application a son inventaire, ses données, ses tests.

---

## XVII. Ce qu'une liste fait bien

> Elle donne un nom à ce qu'on ne savait pas nommer, elle rend une conversation possible, elle évite de réinventer une taxonomie. Aucun de ces trois apports **n'est une preuve de sécurité**.

---

<!-- _class: exercise -->

## XVIII. Exercices du chapitre 01

Énoncés et corrigés : [exercices 1 et 2](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/01-owasp-et-impact.md#01-exercices).

- 1\. Relier un incident à deux catégories et à une mesure de prévention vérifiable.
- 2\. Choisir le référentiel : des demandes réelles, le document qui y répond, et ce qui ne relève d'aucun.

---

<!-- _class: intercalaire -->
<!-- header: "02 - Lire l'OWASP Top 10 2025 et l'API Security Top 10 2023" -->
<!-- _header: "" -->

# 02 - Lire l'OWASP Top 10 2025 et l'API Security Top 10 2023




---

## I. Vingt intitulés, deux questions différentes

- Deux listes de dix, publiées par le même projet, **aucune ne remplace l'autre**.
- La web classe des familles de faiblesses, l'API des niveaux d'autorisation.
- Six chapitres portent un atelier, cinq catégories restent des repères.

---

## II. Les dix catégories web de 2025

| Code | Intitulé publié | Code | Intitulé publié |
| --- | --- | --- | --- |
| A01 | Broken Access Control | A06 | Insecure Design |
| A02 | Security Misconfiguration | A07 | Authentication Failures |
| A03 | Software Supply Chain Failures | A08 | Software or Data Integrity Failures |
| A04 | Cryptographic Failures | A09 | Security Logging and Alerting Failures |
| A05 | Injection | A10 | Mishandling of Exceptional Conditions |

Huitième édition. L'intitulé anglais **fait foi** : un rapport d'outil cite celui-là.

---

## III. Le mécanisme et la contre-mesure, A01 à A05

| Code | Le mécanisme | La contre-mesure |
| --- | --- | --- |
| A01 | un objet ou une fonction atteint sans contrôle | condition dans la requête, refus par défaut, 403 ou 404 |
| A02 | un réglage par défaut resté ouvert | adresses fermées hors démonstration, test d'absence |
| A03 | une dépendance directe, transitive ou non figée | fichier de verrouillage, empreintes, inventaire rejoué |
| A04 | une donnée sensible en clair, ou mal protégée | TLS, hachage lent et salé, mode authentifié, clé hors du dépôt |
| A05 | une valeur de l'appelant devenue de la syntaxe | requête paramétrée, liste fermée, chemin résolu |
<div class="glossaire"><strong>hachage</strong> : transformation à sens unique, utilisée pour stocker un secret sans le garder.</div>

---

## IV. Le mécanisme et la contre-mesure, A06 à A10

| Code | Le mécanisme | La contre-mesure |
| --- | --- | --- |
| A06 | une règle métier qui n'a jamais été écrite | modèle de menace, scénario d'abus, seuil assumé |
| A07 | une réponse qui distingue les cas, aucune limite | 401 unique, hachage lent, compteur par compte |
| A08 | un artefact reçu, tenu pour valide sans vérification | empreinte, signature, schéma d'entrée borné |
| A09 | l'incident ne laisse pas de ligne, ou rien ne se déclenche | quatre événements, seuil avec fenêtre, destinataire nommé |
| A10 | une capture trop large, ou une trace rendue au client | enveloppe stable, X-Request-ID, cause gardée côté serveur |

---

## V. Un rang n'est pas une gravité

- L'indice mêle prévalence observée, exploitabilité, impact des CVE et enquête.
- A04 apparaît dans 3,80 % des applications testées et n'arrive que quatrième.
- A03 a le moins d'occurrences des données et prend la troisième place.
- Un rang **ouvre une discussion**, il ne la clôt pas.

---

## VI. Ce que les données ne mesurent pas

- La prévalence, **pas la fréquence** : quatre occurrences ou quatre mille comptent pareil.
- 589 faiblesses élémentaires, plafonnées à quarante par catégorie.
- A09 est absente des données de test, faute d'outil qui la mesure.

---

## VII. Deux listes, aucun remplacement

- L'API Security Top 10 est un projet distinct, deuxième édition après 2019.
- Qui sert une application par une API lit les deux listes.
- L'ordre publié **n'est pas une priorité de traitement**.

---

## VIII. Trois niveaux que la page tenait ensemble

![Sur une page, l'écran décide des trois à la fois ; sur une API, l'objet, la propriété et la fonction deviennent trois contrôles distincts](assets/deck/m6c02-trois-niveaux.svg)

- Sur une page, l'écran choisit l'objet, les champs et l'opération à la fois.
- Rien n'empêche d'appeler une route qu'aucun écran n'expose : **les trois se séparent**.

---

## IX. Les dix catégories API de 2023

| Code | Intitulé publié | Code | Intitulé publié |
| --- | --- | --- | --- |
| API1 | Broken Object Level Authorization | API6 | Unrestricted Access to Sensitive Business Flows |
| API2 | Broken Authentication | API7 | Server Side Request Forgery |
| API3 | Broken Object Property Level Authorization | API8 | Security Misconfiguration |
| API4 | Unrestricted Resource Consumption | API9 | Improper Inventory Management |
| API5 | Broken Function Level Authorization | API10 | Unsafe Consumption of APIs |

---

## X. Le mécanisme et la contre-mesure, API1 à API5

| Code | Le mécanisme | La contre-mesure |
| --- | --- | --- |
| API1 | la route vérifie l'existence, pas le propriétaire | condition demandeur == appelant, puis 404 |
| API2 | un mécanisme d'authentification contournable | hachage lent, 401 unique, compteur, jeton vérifié |
| API3 | un champ de trop sort, ou un champ réservé entre | `response_model` nommé, schéma d'entrée, `extra="forbid"` |
| API4 | taille, temps, nombre ou coût externe non bornés | `le=LIMITE_MAX`, curseur, 429 avec `Retry-After` |
| API5 | une fonction d'administration atteinte par un compte ordinaire | `exige_role`, refus par défaut, inventaire des routes d'écriture |

---

## XI. Le mécanisme et la contre-mesure, API6 à API10

| Code | Le mécanisme | La contre-mesure |
| --- | --- | --- |
| API6 | un flux légitime à l'unité, nuisible en volume | plafond, délai, preuve de présence, traçabilité alertée |
| API7 | l'API récupère une URL fournie par le client, de l'intérieur | schéma, hôte, port, redirection et résolution refusés |
| API8 | même famille que A02, côté API | les mêmes réglages, et le même test |
| API9 | une version ou un environnement exposé hors inventaire | inventaire daté : hôtes, versions, routes retirées |
| API10 | la réponse d'un tiers crue comme une entrée sûre | validation de la réponse, délais bornés, dégradation honnête |
<div class="glossaire"><strong>URL</strong> : Uniform Resource Locator, adresse d'une ressource : schéma, hôte, chemin, paramètres.</div>

---

## XII. Un code change de sens d'une édition à l'autre

| Code | Sens en 2019 | Sens en 2023 |
| --- | --- | --- |
| API7 | Security Misconfiguration | Server Side Request Forgery |
| API8 | Injection | Security Misconfiguration |

- API3 fusionne la divulgation excessive et l'assignation de masse de 2019.
- API10 abandonne la journalisation, qui reste couverte côté web par A09.

---

## XIII. Où les listes se recouvrent

![Deux colonnes de dix cases, six traits entre les familles qui se recouvrent, et les quatre cases API isolées en bas de la colonne de droite h:280](assets/owasp-deux-referentiels.svg)

- A01 couvre ce que la liste API sépare : l'objet, la propriété, la fonction.
- A02 et API8, A07 et API2 : même famille des deux côtés de la frontière.

---

## XIV. Quatre catégories hors du champ web

| Code | Ce qu'une page web ne montre pas |
| --- | --- |
| API4 | une taille de page que le client choisit, sans borne au nombre de pages |
| API6 | un client automatisé devant un formulaire pensé pour un humain |
| API9 | plusieurs versions en parallèle, des environnements oubliés |
| API10 | la réponse d'un tiers, crue comme une entrée sûre |

---

## XV. A05 n'a plus de répondant API

- La liste API de 2019 avait un code pour l'injection : API8, retiré en 2023.
- Une injection reste possible sur une API ; elle n'est plus nommée dans la liste.
- SSRF, autonome en 2021, rejoint A01 en 2025 : API7 répond donc à A01.
<div class="glossaire"><strong>SSRF</strong> : Server-Side Request Forgery, requête forgée qui fait appeler par le serveur une adresse interne.</div>

---

## XVI. Ce que chaque code désignait en 2021

| Code | Sens en 2021 | Sens en 2025 |
| --- | --- | --- |
| A02 | Cryptographic Failures | Security Misconfiguration |
| A03 | Injection | Software Supply Chain Failures |
| A04 | Insecure Design | Cryptographic Failures |
| A05 | Security Misconfiguration | Injection |
| A06 | Vulnerable and Outdated Components | Insecure Design |
| A10 | Server Side Request Forgery | Mishandling of Exceptional Conditions |

---

## XVII. Un code ne se cite jamais sans son édition

- A01 est le seul code qui garde son sujet d'une édition à l'autre.
- A07, A08 et A09 changent d'intitulé sans changer de fond.
- A08 passe de and à or, A09 de monitoring à alerting.
- Un commentaire qui cite A02 pour parler de chiffrement date de 2021.

---

## XVIII. Un intitulé ne se teste pas

- Une catégorie nomme une famille : **aucune requête ne peut la contredire**.
- Ce qui se teste est une phrase sur une route, un état de l'entrée, une sortie.

> Une propriété qu'aucune requête ne peut contredire n'est pas une propriété, c'est un commentaire.

---

## XIX. Trois choses à nommer

![De la route à l'état de l'entrée puis à la sortie observée, et la question qui décide si l'énoncé est une propriété ou un commentaire](assets/deck/m6c02-propriete.svg)

- GET /reservations/{id} rend 404 à qui n'est pas le demandeur de la ligne.
- Une seule requête doit suffire à contredire l'énoncé, **sinon il ne dit rien**.

---

## XX. Le cas passant, le cas refusé

| Cas | Appelant | Attendu |
| --- | --- | --- |
| passant | le demandeur de la réservation | 200 et ses propres champs |
| refusé | un second compte | 404 |

- Sans deux comptes et un modèle de droits, le 404 ne prouve rien.

---

## XXI. Le contrat d'erreur, un point d'observation commode

- Une seule enveloppe {code, message} répond à tous les refus.
- Affirmer le code rendu, pas le statut seul : il survit à la reformulation des messages.
- Trois codes métier : salle_indisponible, capacite_depassee, annulation_tardive.

---

## XXII. Ce qu'un scan trouve seul

- Un en-tête absent, ou une politique d'origine trop large.
- Une dépendance connue comme vulnérable.
- Une documentation interactive restée ouverte.
- Une requête assemblée par interpolation.

---

## XXIII. Ce qu'un scan ne voit pas

- L'absence d'un contrôle sur un objet : distinguer 404 et 200 fautive.
- Un champ de trop dans un corps par ailleurs correct.
- Une règle métier absente.
- Un refus sans trace dans le journal.

---

## XXIV. Une répartition du travail, pas un classement d'outils

- Ce qu'un outil trouve se corrige une fois et se surveille en pipeline.
- Ce qu'il ne trouve pas se prouve par un test écrit à la main, sur deux comptes.
- Ce test devient la preuve que le correctif tient.

---

## XXV. La carte des vingt catégories

- Quinze en atelier, cinq en repère : personne ne corrige les vingt.
- La carte se remplit sur votre code, pas sur la population du monde.
- Deux colonnes s'y ajoutent : la route concernée, la propriété visée.

---

## XXVI. Les six familles travaillées

| Catégories | Chapitre | Catégories | Chapitre |
| --- | --- | --- | --- |
| A01, API1, API3, API5 | 03 Contrôle d'accès | A02, API8, A03, A08 | 07 Configuration, chaîne et intégrité |
| A05 | 04 Injections | API4, API7 | 09 Ressources, SSRF, inventaire |
| A07, API2 | 06 Authentification défaillante | A09, A10 | 10 Journalisation et conditions exceptionnelles |

- En atelier, le défaut est reproduit, corrigé, puis **prouvé par un test qui échouait avant**.

---

## XXVII. Les cinq repères et leur renvoi

| Catégories | Où elles se lisent | Pourquoi aucun correctif local |
| --- | --- | --- |
| A06, API6 | 05 conception et flux métier | une exigence absente demande une règle et un seuil |
| A04 | 08 cryptographie | le choix d'un algorithme se décide avec un spécialiste |
| API9, API10 | 09 inventaire et API tierces | un état des versions, une validation de ce qui vient d'ailleurs |

- La moitié des vingt catégories **ne porte pas sur une route**.

---

<!-- _class: exercise -->

## XXVIII. Exercices du chapitre 02

Énoncés et corrigés : [exercices 3 et 4](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/02-lire-les-top-10.md#02-exercices).

- 3\. Remplir la carte : la route du labo concernée et la propriété visée.
- 4\. Croiser quatre catégories sur un cas : ce que chaque lecture ajoute au même défaut.

---

<!-- _class: intercalaire -->
<!-- header: "03 - Contrôle d'accès défaillant" -->
<!-- _header: "" -->

# 03 - Contrôle d'accès défaillant




---

## I. Deux questions, et l'ordre compte

| Question | Ce qui y répond | Refus attendu |
| --- | --- | --- |
| Qui parle ? | authentification | 401 |
| Cet appelant peut-il exécuter cette fonction ? | autorisation fonctionnelle | 403 |
| Cet appelant peut-il toucher cet objet précis ? | autorisation objet | 403 ou 404 |

Un jeton valide répond à la première, et à elle seule.

---

## II. Ce que le jeton porte, et rien de plus

```python
# app/securite.py
from fastapi import Depends
from pydantic import BaseModel


class Appelant(BaseModel):
    """Identité portée par le jeton, et rien de plus."""

    identifiant: str  # "anna", "bilal", "chen"
    role: str  # "apprenant" ou "gestionnaire"


def utilisateur_courant(jeton: str = Depends(lire_jeton)) -> Appelant:
    """Établit qui appelle, ou refuse en 401 quand le jeton ne vaut rien."""
    return decoder(jeton)
```

- La dépendance lit le jeton, rend une identité, et s'arrête là.
- Elle **ne dit rien du droit** : la route doit poser les deux questions suivantes.

<!--
Montrer la dépendance comme une fonction courte, pas comme un cadre d'autorisation.
Faire nommer par le groupe ce que `utilisateur_courant` sait et ce qu'elle ignore : la réponse tient en un mot, le droit.
Demander où le rôle déclaré dans `Appelant` sera confronté, et laisser le silence s'installer avant d'annoncer que ce sera la diapositive suivante.
Piège : croire qu'un jeton décodé sans erreur vaut preuve d'identité, alors qu'il ne prouve que la signature.
-->

---

## III. Une route qui authentifie et n'autorise pas

```python
# app/routes/reservations.py
@router.get("/reservations/{reservation_id}", response_model=ReservationLue)
def lire_reservation(
    reservation_id: int,
    session: Session = Depends(get_session),
    appelant: Appelant = Depends(utilisateur_courant),
) -> Reservation:
    reservation = session.get(Reservation, reservation_id)
    if reservation is None:
        raise refus(404, "introuvable", "Réservation inconnue.")
    return reservation
```

- Sans jeton, la route rend 401 : l'authentification fonctionne.
- `appelant` est déclaré, injecté, et jamais lu ; Ruff le signale comme argument inutilisé.
<div class="glossaire"><strong>Ruff</strong> : linter et formateur Python, qui remplace Flake8 et Black réunis.</div>

<!--
Faire lire la signature à voix haute et pointer `appelant`, déclaré, injecté, jamais relu.
Demander ce que Ruff va dire, puis ce que la route rend à un appelant qui demande l'objet d'un autre.
Le groupe propose souvent d'ajouter un test sur `appelant.role` ; répondre que le rôle ne dit rien de la propriété.
Piège : croire qu'une route qui rend 401 sans jeton est protégée, alors qu'elle a seulement vérifié qu'un jeton existe.
-->

---

## IV. Quatre portes sur la même requête

![Quatre contrôles successifs, le refus que chacun oppose, et ce que son absence laisse passer](assets/deck/m6c03-quatre-portes.svg)

- Un jeton valide ouvre la première porte, et rien de plus.
- Chaque contrôle a son refus : 401, 403, 404, puis les champs du schéma.

---

## V. Le contrôle déplacé dans l'interface

| Où le contrôle est placé | Ce qu'il garantit |
| --- | --- |
| Un bouton ou un menu masqué | rien : l'adresse reste appelable |
| Le filtre de la liste, côté client | rien sur la route de détail, qui prend un identifiant |
| Une route absente de la documentation | rien : elle répond quand même |
| Une dépendance de la route, côté serveur | le seul endroit qui vaut pour tous |

Un contrôle que le serveur n'exécute pas au moment de l'appel **n'existe pas**.

---

## VI. L'objet d'un autre, en une requête

```http
GET /reservations/4
Authorization: Bearer <jeton d'anna>

200 OK
{
  "id": 4,
  "salle_id": 2,
  "debut": "2027-01-20T14:00:00",
  "fin": "2027-01-20T16:00:00",
  "demandeur": "bilal",
  "effectif": 8
}
```

- Le jeu du labo : trois comptes, six réservations, deux par compte.
- Jeton valide, jeton vérifié, et l'objet d'un autre rendu en 200.
- Rien dans cet échange ne dépend de l'identité de l'appelant.

<!--
Jouer l'échange devant le groupe : c'est le cas qui rend le défaut visible sans lire une ligne de code.
Faire chercher ce qui manque dans la réponse, et faire dire que rien n'y trahit l'appelant.
Demander ce qu'un correctif écrirait en premier, la condition ou le refus, et laisser proposer.
Piège : conclure que le jeton est en cause, alors qu'il est valide ; c'est le contrôle qui manque, pas l'authentification.
-->

---

## VII. Deux référentiels pour ce défaut

| Référentiel | Ce qu'il nomme | Sa portée |
| --- | --- | --- |
| A01:2025 - Broken Access Control | le contrôle d'accès cassé | la famille entière |
| API5:2023 - Broken Function Level Authorization | la seule fonction appelée | le Top 10 de la sécurité des API |

C'est la famille la plus fréquente, et la plus discrète : elle ne casse rien, **elle laisse passer**.

---

## VIII. Un rôle déclaré n'est pas un droit

```http
POST /salles
Authorization: Bearer <jeton d'anna>
Content-Type: application/json

{"nom": "Atelier bois", "capacite": 12}

201 Created
```

- Le jeton d'anna porte `"role": "apprenant"`, et aucune route ne lit ce champ.
- La création aboutit, et la salle existe pour tout le monde.
- Un rôle se confronte à une règle serveur, à chaque appel.

<!--
Rejouer la création de salle avec le jeton d'anna et faire constater le 201.
Demander qui, dans le code, lit le champ `role` : laisser chercher avant de constater que personne.
Faire dire à quoi sert un rôle écrit dans un jeton s'il n'est confronté à aucune règle.
Piège : un jeton qui déclare un rôle donne l'illusion d'une politique d'autorisation déjà en place.
-->

---

## IX. La dépendance qui confronte le rôle

```python
# app/securite.py
def exige_role(*roles: str):
    """Rend une dépendance qui refuse tout appelant hors des rôles nommés."""

    def controle(appelant: Appelant = Depends(utilisateur_courant)) -> Appelant:
        if appelant.role not in roles:
            raise refus(403, "acces_refuse", "Rôle insuffisant.")
        return appelant

    return controle
```

- La dépendance se construit une fois, et sert toutes les routes qui l'emploient.
- Elle refuse avant que le corps de la fonction ne soit atteint.

<!--
Faire lire la fonction imbriquée dans l'ordre inverse de l'écriture : ce que rend `exige_role`, puis ce que fait `controle`.
Demander pourquoi une fabrique plutôt qu'une dépendance figée, et faire nommer ce qu'elle reçoit au moment de la déclaration de la route.
Insister sur le 403 : l'identité est établie, c'est le droit qui manque, et le confondre avec 401 brouille le diagnostic.
Piège : une dépendance construite mais jamais posée sur une route ne protège rien, et rien ne le signale.
-->

---

## X. Poser la dépendance sur la route

```python
@router.post(
    "/salles",
    status_code=201,
    response_model=SalleLue,
    dependencies=[Depends(exige_role("gestionnaire"))],
)
def creer_salle(corps: SalleCreation, session: Session = Depends(get_session)) -> Salle:
    ...
```

- `dependencies=[...]` s'applique à la route, **sans paramètre dans la fonction**.
- Une route déclarée avec cette dépendance est fermée, même sans y penser.

<!--
Montrer que la dépendance s'accroche au décorateur et non à la signature, ce qui la rend invisible à la lecture du corps.
Demander ce qu'il advient d'une route copiée depuis celle-ci sans le bloc `dependencies`.
Faire constater que la fonction ne reçoit pas l'appelant, donc qu'aucune ligne du corps ne peut la contourner.
Piège : l'appel de la fabrique se fait à la déclaration du module ; une parenthèse déplacée change la route en silence.
-->

---

## XI. Le refus d'autorisation a son propre code

```python
def refus(statut: int, code: str, message: str) -> HTTPException:
    """Refus au format de l'enveloppe unique du socle, {code, message}."""
    return HTTPException(status_code=statut, detail={"code": code, "message": message})
```

- Les trois codes métier du socle décrivent des règles de gestion, pas une autorisation.
- Le refus d'autorisation porte donc `acces_refuse`, et l'enveloppe garde sa forme.

---

## XII. Refuser par défaut

![Une route d'écriture ajoutée, ce que le routeur lui transmet, et le test qui refuse un ajout non déclaré](assets/deck/m6c03-refus-par-defaut.svg)

- Une liste d'interdictions **laisse passer tout ce qu'elle n'a pas prévu**.
- Une route est fermée tant que personne n'a écrit qu'elle est ouverte.
- Deux dispositifs : l'exigence portée par le routeur, et un test qui refuse l'ajout silencieux.

---

## XIII. Le test qui rend la règle exécutable

```python
# tests/test_acces.py
ECRITURES_DECLAREES = {
    ("POST", "/salles"),
    ("POST", "/reservations"),
    ("DELETE", "/reservations/{reservation_id}"),
}


def test_toute_route_decriture_est_declaree():
    """Une route d'écriture ajoutée sans relecture fait échouer ce test."""
    constatees = {
        (methode, route.path)
        for route in app.routes
        for methode in getattr(route, "methods", set()) or set()
        if methode in {"POST", "PUT", "PATCH", "DELETE"}
    }
    assert constatees == ECRITURES_DECLAREES
```

- Le test ne prouve pas qu'une route est protégée.
- Il prouve qu'aucune n'a été ajoutée en silence, ce que l'oeil humain rate.

<!--
Faire lire le test comme une liste de courses : ce qui est ouvert est écrit, le reste est refusé.
Demander ce qui se passe le jour où un collègue ajoute une route d'écriture sans prévenir, et faire décrire l'échec.
Faire remarquer la faiblesse assumée : le test compare des routes, il ne dit rien du contenu de leur contrôle.
Piège : prendre un test vert pour une preuve d'autorisation, alors qu'il ne prouve que l'inventaire.
-->

---

## XIV. L'existence vérifiée, le droit oublié

```python
# app/securite.py : l'existence est vérifiée, le droit ne l'est pas
def charger_reservation(
    session: Session, reservation_id: int, appelant: Appelant
) -> Reservation | None:
    """Rend la réservation, ou None si l'identifiant est inconnu."""
    return session.get(Reservation, reservation_id)
```

- L'identifiant change dans le chemin, et la ressource suit.
- Vérifier que l'objet existe **ne dit pas** que l'appelant y a droit.

<!--
Poser la fonction comme un piège de lecture : elle porte `appelant` sans jamais s'en servir.
Demander ce que rend `charger_reservation` quand l'identifiant existe et appartient à un autre, et faire constater que la réponse est un objet.
Faire nommer la différence entre une existence vérifiée et un droit vérifié.
Piège : un paramètre présent dans la signature ancre la fausse idée que le contrôle est fait.
-->

---

## XV. La condition, et où elle s'écrit

```python
# app/securite.py
def charger_reservation(
    session: Session, reservation_id: int, appelant: Appelant
) -> Reservation | None:
    """Rend la réservation si l'appelant peut la voir, sinon None."""
    requete = select(Reservation).where(Reservation.id == reservation_id)
    if appelant.role != "gestionnaire":
        requete = requete.where(Reservation.demandeur == appelant.identifiant)
    return session.exec(requete).first()
```

- Écrite dans la requête, la condition **ne peut plus être oubliée** entre chargement et usage.
- L'objet d'autrui et l'objet inexistant rendent le même résultat vide.
- L'agenda d'une salle n'a pas de propriétaire à vérifier : l'occupation y est publique.

<!--
Comparer cette version à la précédente, ligne par ligne, et faire dire ce qui a changé de place.
Demander pourquoi le refus se traduit par un résultat vide plutôt que par une exception.
Faire remarquer la dernière puce : toutes les ressources n'ont pas de propriétaire, et la règle suit la nature de l'objet.
Piège : ajouter la condition après le chargement, en croyant couvrir les deux cas, alors que le premier usage oublié rouvre la faille.
-->

---

## XVI. Un identifiant opaque ne corrige rien

| Ce qu'on croit | Ce qui se passe |
| --- | --- |
| un identifiant long rend l'objet introuvable | il circule : journaux, liens partagés, réponses |
| vérifier l'existence contrôle l'accès | tout identifiant valide répond 200 |
| un contrôle côté client tient la route | le client est remplaçable |

- API1:2023 - Broken Object Level Authorization nomme ce défaut.
- Le défaut est l'**absence de condition**, pas la forme de l'identifiant.

---

## XVII. Trois codes, trois situations

| Code | Signification | Quand il s'emploie |
| --- | --- | --- |
| 401 | aucune identité valable n'a été présentée | jeton absent, expiré ou invalide |
| 403 | l'identité est connue, le droit manque | fonction réservée à un rôle |
| 404 | la ressource n'existe pas pour cet appelant | objet d'autrui, ou identifiant inconnu |

La convention du labo est la plus stricte : 403 pour une fonction, 404 pour un objet d'autrui.

---

## XVIII. Ce que le code de refus révèle

![Deux variantes du même refus : l'une ne dit rien, l'autre reconstitue les identifiants existants](assets/deck/m6c03-fuite-par-le-code.svg)

- Une fonction interdite est publique dans la documentation : la masquer n'apprend rien.
- Un 403 sur un objet confirmerait que l'identifiant essayé existe.
- La décision se prend une fois, s'écrit dans la documentation, et les tests la fixent.

---

## XIX. Nommer les champs, c'est le contrôle

```python
# app/schemas.py
class PlageOccupee(BaseModel):
    """Ce qu'un compte quelconque peut savoir d'une réservation."""

    model_config = ConfigDict(from_attributes=True)

    debut: datetime
    fin: datetime
    effectif: int


class ReservationLue(PlageOccupee):
    """Ce que le demandeur et le gestionnaire voient en plus."""

    id: int
    salle_id: int
    demandeur: str
```

- La route d'agenda déclare `list[PlageOccupee]`, celle du détail `ReservationLue`.
- Un appelant sans droit sur la ligne n'obtient jamais `demandeur`.

<!--
Faire comparer les deux classes : l'une est une base, l'autre l'hérite et ajoute.
Demander ce que la route d'agenda gagne à déclarer la base plutôt que la fille, et faire nommer le champ qui disparaît de la réponse.
Faire remarquer que le contrôle s'écrit dans le schéma, donc avant toute route.
Piège : croire qu'un champ absent de l'écran est absent de la réponse ; ici c'est le schéma déclaré qui le retire, pas la page.
-->

---

## XX. Sans response_model

- Sans `response_model`, FastAPI sérialise l'objet tel qu'il est : toutes ses colonnes.
- Un dictionnaire construit à la main fige une liste de champs au jour où il est écrit.
- Un `model_dump()` du modèle de table revient à ne rien déclarer.
<div class="glossaire"><strong>FastAPI</strong> : cadre d'API web pour Python, bâti sur Starlette et Pydantic.</div>

---

## XXI. Une table, trois schémas, trois contrats

![La table Reservation et les trois schémas qui la lisent : ce qui entre, l'agenda, le détail](assets/deck/m6c03-une-table-deux-contrats.svg)

- Deux schémas pour une table ne sont pas une duplication : ce sont deux contrats.
- Ce qui entre ne reprend jamais le modèle de table.

---

## XXII. L'écriture de masse

```python
# app/schemas.py
class ReservationCreation(BaseModel):
    """Ce que le client a le droit de fournir, et rien d'autre."""

    model_config = ConfigDict(extra="forbid")

    salle_id: int
    debut: datetime
    fin: datetime
    effectif: int
```

- `demandeur` n'est pas dans le schéma, la route l'écrit : `demandeur=appelant.identifiant`.
- `extra="forbid"` refuse un champ inconnu ; **il ne le retire pas du contrat**.

<!--
Montrer un schéma d'entrée qui ne contient que ce que le client a le droit d'envoyer.
Demander ce qui arrive si un client ajoute `id` ou `demandeur` au corps, et faire lire la ligne du `extra`.
Faire nommer la raison pour laquelle ce champ n'est pas dans le schéma du tout : la route l'écrit depuis le jeton.
Piège : `extra="forbid"` refuse l'inconnu, il ne corrige pas un champ connu qui n'aurait pas dû figurer au contrat.
-->

---

## XXIII. Une dépendance, deux contrôles

```python
# app/securite.py
def reservation_de_l_appelant(
    reservation_id: int,
    session: Session = Depends(get_session),
    appelant: Appelant = Depends(utilisateur_courant),
) -> Reservation:
    """Rend la réservation, ou refuse selon la convention du projet."""
    reservation = charger_reservation(session, reservation_id, appelant)
    if reservation is None:
        raise refus(404, "introuvable", "Réservation inconnue.")
    return reservation
```

- La dépendance porte le rôle, puis la propriété de la ligne.
- Les routes qui touchent une réservation la déclarent et n'y pensent plus.

<!--
Faire lire la dépendance comme une seule porte pour deux contrôles : le rôle, puis la ligne.
Demander ce que les routes gagnent, et faire constater qu'aucune ne peut oublier la condition puisqu'elle ne la voit plus.
Faire poser la question du refus : la fonction rend 404 quelle que soit la cause, ce qui est un choix de projet.
Piège : ce n'est pas la dépendance qui protège, c'est la version corrigée de `charger_reservation` ; avec la précédente, elle rend l'objet d'autrui.
-->

---

## XXIV. Les routes deviennent courtes

```python
@router.get("/reservations/{reservation_id}", response_model=ReservationLue)
def lire_reservation(
    reservation: Reservation = Depends(reservation_de_l_appelant),
) -> Reservation:
    return reservation


@router.delete("/reservations/{reservation_id}", status_code=204)
def annuler_reservation(
    reservation: Reservation = Depends(reservation_de_l_appelant),
    session: Session = Depends(get_session),
) -> None:
    if reservation.debut - datetime.now() < DELAI_ANNULE:
        raise refus(409, "annulation_tardive", "Trop tard pour annuler.")
    session.delete(reservation)
    session.commit()
```

- Le délai d'annulation reste sur la route : c'est une règle de gestion, propre à elle.
- Un contrôle descendu dans le service serait oublié par la route suivante.

<!--
Faire mesurer la différence de longueur avec la route du début du chapitre, et demander ce qui a disparu.
Faire chercher la règle qui reste sur la route, et pourquoi elle y reste : elle n'appartient qu'à l'annulation.
Demander ce qui se passerait si un nouveau collègue écrivait une troisième route sans la dépendance.
Piège : la brièveté ne prouve rien par elle-même, c'est la dépendance déclarée qui décide.
-->

---

## XXV. La preuve se voit rouge avant d'être verte

![Le test écrit avant le correctif, la campagne rouge, la campagne verte, et la preuve qui se rejoue](assets/deck/m6c03-preuve-rouge-verte.svg)

- Sur l'application non corrigée, deux tests échouent et un passe déjà : le 401.
- Les deux autres affichent `assert 200 == 404` puis `assert 201 == 403`.
- Après le correctif, la campagne rend `3 passed`.

---

## XXVI. Trois attentes, écrites avant le correctif

```python
# tests/test_acces.py
def test_sans_jeton_la_lecture_rend_401(client, reservation_de_bilal):
    assert client.get(f"/reservations/{reservation_de_bilal.id}").status_code == 401


def test_la_reservation_d_un_autre_rend_404(client, jeton_anna, reservation_de_bilal):
    reponse = client.get(
        f"/reservations/{reservation_de_bilal.id}", headers=jeton_anna
    )
    assert reponse.status_code == 404


def test_creer_une_salle_rend_403_pour_un_apprenant(client, jeton_anna):
    reponse = client.post(
        "/salles", json={"nom": "Atelier bois", "capacite": 12}, headers=jeton_anna
    )
    assert reponse.status_code == 403
```

- Trois attentes suffisent : sans jeton, sur l'objet d'un autre, sur une fonction interdite.

<!--
Faire nommer chaque test par le numéro attendu, et demander ce que chaque code prouve.
Insister sur le 404 du deuxième : l'objet existe, c'est le droit qui manque, et la convention du projet impose de ne pas le dire.
Faire remarquer les fixtures dans les signatures : elles nomment qui tient le jeton.
Piège : écrire le test après le correctif le rend incapable de prouver qu'il échouait avant, et un code attendu erroné fige la mauvaise convention.
-->

---

## XXVII. Un test vert avant le correctif n'est pas la preuve

- Il documente un comportement déjà correct, et ne prouve rien du défaut.
- Un test d'autorisation nomme le refus, pas la règle interne.
- Un intitulé qui nomme la règle interne périme au premier remaniement.

---

<!-- _class: exercise -->

## XXVIII. Exercices du chapitre 03

Énoncés et corrigés : [exercices 5 et 6](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/03-controle-acces.md#03-exercices).

- 5\. Placer le contrôle au bon endroit : trois routes et le contrôle qu'elles appliquent aujourd'hui ; dire où il doit se trouver.
- 6\. Écrire la dépendance de propriété dans sa variante qui rend 403, et la comparer au 404 de la section V.

---

<!-- _class: intercalaire -->
<!-- header: "04 - Injections" -->
<!-- _header: "" -->

# 04 - Injections




---

## I. La frontière est celle de l'interpréteur

![Une valeur reçue atteint quatre interpréteurs possibles, avec ce qu'elle y ajoute quand elle est collée dans le texte](assets/deck/m6c04-frontiere.svg)

- Le formulaire, le contrat, l'en-tête ne sont pas la frontière.
- Une valeur reste une donnée tant qu'elle voyage à côté du texte interprété.
- Collée dedans, elle arrive après la décision de syntaxe : elle en devient une.

---

## II. Quatre familles, un principe

| Famille | Ce qui la ferme |
| --- | --- |
| SQL | un marqueur, les valeurs fournies à part |
| Commande système | une liste d'arguments, sans shell |
| Chemin de fichier | résolution, puis comparaison à la racine |
| Gabarit | l'échappement automatique laissé actif |

Le mécanisme change avec la couche, **le principe non** : on sort la valeur du texte.

---

## III. Ce qui compte comme une entrée

- Un paramètre, un segment de chemin, un en-tête, un champ du corps.
- Un formulaire est la source la plus visible, donc la mieux gardée.
- Un segment déclaré `int` est refusé avant d'entrer : le contrat suffit.
- La réponse d'un tiers compte dès qu'elle nourrit une requête.

---

## IV. A05 en 2025, A03 dans les notes de 2021

- L'OWASP Top 10 2025 range ces familles en A05, Injection.
- L'édition 2021 portait le même intitulé en A03, les notes le répètent.
- En 2025, A03 désigne les défaillances de la chaîne d'approvisionnement.
- L'API Security Top 10 **n'a plus de catégorie injection** depuis 2023.

---

## V. Le filtre qui assemble sa condition

```python
# app/routes/salles.py
from fastapi import APIRouter, Depends
from sqlmodel import Session, text

from app.db import get_session

router = APIRouter()


@router.get("/salles")
def lister_salles(q: str = "", session: Session = Depends(get_session)):
    """Liste les salles dont le nom contient q."""
    requete = f"SELECT id, nom, capacite FROM salle WHERE nom LIKE '%{q}%'"
    lignes = session.execute(text(requete)).mappings().all()
    return list(lignes)
```

- La route rend les salles attendues tant que le filtre reste un nom.
- Une ligne courte, qui ressemble au gabarit de message écrit partout ailleurs.
- Le moteur reçoit une chaîne, sans savoir quelle partie venait d'un appelant.

> Qu'est-ce qui, dans cette chaîne, vient de l'appelant ?

<!--
Ne pas montrer l'injection tout de suite : laisser la route tourner pour un nom ordinaire, puis demander ce qui, dans la chaîne, vient de l'appelant.
Faire lire à voix haute la ligne qui construit la requête et désigner la valeur insérée.
Reprendre la question posée en bas de diapositive et faire répondre le groupe avant de passer à la suivante.
Piège : le code est court et lisible, ce qui invite à le trouver propre ; le défaut ne se voit pas à la longueur.
-->

---

## VI. Ce que le moteur reçoit

```sql
SELECT id, nom, capacite FROM salle WHERE nom LIKE '%x%' OR '1'='1' -- %'
```

- La valeur a refermé la chaîne : ce qui suit est devenu syntaxe.
- La trace qui prouve le défaut est la requête reçue par le pilote, pas l'écran.
- Les deux versions rendent la même forme de réponse, champ pour champ.
- C'est ce qui rend le défaut invisible et le correctif possible sans toucher au contrat.

---

## VII. Échapper traite un cas sur cinq

- Un nombre collé sans guillemets n'a aucun guillemet à doubler.
- Un nom de colonne n'accepte pas de paramètre lié : c'est de la syntaxe.
- Le jeu de caractères et le mode d'échappement changent le résultat.
- Le commentaire SQL neutralise la fin de la requête.

---

## VIII. Une expression régulière n'est pas un échappement

- Un motif qui n'accepte que des lettres refuse `Salle de l'atelier`.
- On l'élargit, et le guillemet revient par l'élargissement.
- Une validation qui rejette des données valides se fait désactiver.
- Un cadre valide la forme, il n'échappe rien avant l'assemblage.

---

## IX. Le texte d'un côté, les valeurs de l'autre

```python
@router.get("/salles")
def lister_salles(q: str = "", session: Session = Depends(get_session)):
    """Liste les salles dont le nom contient q."""
    requete = text("SELECT id, nom, capacite FROM salle WHERE nom LIKE :motif")
    lignes = session.execute(requete, {"motif": f"%{q}%"}).mappings().all()
    return list(lignes)
```

- Le moteur fixe son plan avant d'avoir lu la valeur : elle ne peut pas en être.
- `:motif` est un marqueur ; le pour cent appartient à la valeur liée.
- Un marqueur règle la syntaxe, **pas le sens** : un pour cent élargit la recherche.
- Le pilote transmet, il ne juge pas : une valeur absurde liée proprement reste absurde.

<!--
Poser les deux lignes côte à côte avec la version fautive : même intention, deux requêtes.
Faire entourer le seul endroit qui change, le marqueur, et faire dire pourquoi le pour cent est passé du côté des valeurs.
Demander ce qu'un marqueur ne règle pas, et laisser le groupe trouver un exemple de valeur absurde liée proprement.
Piège : croire qu'un marqueur assainit la valeur, alors qu'il ne sépare que la syntaxe du sens.
-->

---

## X. Deux canaux, un seul sépare

![La chaîne assemblée fait analyser à la fois le texte et la valeur ; le marqueur fait fixer le plan avant que les valeurs n'arrivent](assets/deck/m6c04-liaison.svg)

- Assemblée, la valeur est déjà de la syntaxe quand l'analyse commence.
- Liée, la syntaxe est fixée avant que la valeur n'atteigne le moteur.
- Le nom du marqueur dépend du pilote, le principe non : une valeur, un marqueur.

---

## XI. Trois façons d'envoyer une requête

| Forme | Ce qui est envoyé à la base | Ce qu'une valeur peut y devenir |
| --- | --- | --- |
| Chaîne assemblée | un seul texte, valeurs comprises | de la syntaxe |
| Marqueur lié | le texte, puis les valeurs, séparément | une valeur comparée |
| Modèle et `select` | une requête construite par la couche objet | une valeur comparée |

Un modèle **ne protège que la requête** qu'il produit, rien de ce qui est écrit à la main à côté.

---

## XII. La protection tient à la construction

```python
from sqlmodel import select


def lister_salles(q: str = "", session: Session = Depends(get_session)):
    statement = select(Salle)
    if q:
        statement = statement.where(Salle.nom.contains(q))
    return session.exec(statement).all()
```

- `contains` produit un `LIKE` avec un paramètre lié, pas une chaîne assemblée.
- `text()` est aussi du SQLModel : **une f-string dedans ramène le défaut**.
- Deux gestes encore : un `ORDER BY` venu de l'appelant, un `in_()` mis en texte.
- Un nom de colonne n'a pas de marqueur possible : il se choisit dans une liste fermée.
<div class="glossaire"><strong>SQLModel</strong> : bibliothèque qui réunit modèle Pydantic et table SQLAlchemy.</div>

<!--
Montrer que la requête se construit sans jamais contenir de valeur écrite.
Demander où se trouve la valeur de `q` sur cette diapositive, et faire constater qu'elle n'y est pas.
Faire nommer le geste interdit : une f-string passée à `text()`, qui ramène le défaut par la porte de derrière.
Piège : `contains` protège la valeur comparée, pas un nom de colonne reçu de l'appelant, qui doit se choisir dans une liste fermée.
-->

---

## XIII. La commande qui reçoit du texte

```python
import subprocess


def compter_lignes(nom_fichier: str) -> str:
    """Compte les lignes d'un fichier de notes du labo."""
    resultat = subprocess.run(
        f"wc -l notes/{nom_fichier}",
        shell=True,
        capture_output=True,
        text=True,
    )
    return resultat.stdout
```

- Avec `shell=True`, la chaîne est confiée à un shell, qui applique sa grammaire.
- Un point-virgule dans la valeur fait exécuter une seconde commande.
- Le programme appelé n'a jamais vu la chaîne d'origine : il n'y est pour rien.
- Trois portes d'entrée : `os.system`, `os.popen`, `subprocess` avec `shell=True`.

<!--
Faire lire l'appel et demander qui interprète la chaîne : le programme appelé ou le shell.
Montrer qu'un point-virgule suffit à faire exécuter une seconde commande, sans que `wc` y soit pour rien.
Demander ce qu'un filtre sur le point-virgule laisserait passer, et laisser la question ouverte avant la diapositive suivante.
Piège : chercher le défaut dans le programme appelé, alors qu'il est dans l'intermédiaire qui découpe la chaîne.
-->

---

## XIV. Séparer le programme de ses arguments

```python
def compter_lignes(nom_fichier: str) -> str:
    """Compte les lignes d'un fichier de notes du labo."""
    resultat = subprocess.run(
        ["wc", "-l", f"notes/{nom_fichier}"],
        shell=False,  # valeur par défaut, écrite pour qu'une relecture la voie
        capture_output=True,
        text=True,
    )
    return resultat.stdout
```

- Chaque élément reste un argument : un point-virgule devient un nom invalide.
- Filtrer le point-virgule **ne corrige rien** : c'est le shell qu'on retire.
- Un argument qui commence par un tiret est lu comme une option, sauf après `--`.
- La liste ne dit rien de ce que l'argument désigne : c'est l'affaire du chemin.

<!--
Poser les deux versions côte à côte et faire entourer la seule différence qui compte : la liste et le shell désactivé.
Demander pourquoi le commentaire est écrit alors qu'il répète la valeur par défaut.
Faire trouver l'argument qui commence par un tiret, et ce que le double tiret change.
Piège : filtrer les caractères dangereux au lieu de retirer le shell déplace le problème sans le fermer.
-->

---

## XV. Un chemin, pas un nom

```python
from pathlib import Path

BASE = Path("notes")


def lire_note(nom: str) -> str:
    """Rend le contenu d'une note du labo, par son nom."""
    return (BASE / nom).read_text(encoding="utf-8")
```

- L'opérateur de jointure ne vérifie pas que le résultat reste sous `BASE`.
- Un nom qui remonte l'arborescence sort du dossier prévu.
- Un nom absolu remplace la base au lieu de s'y ajouter.
- Le système de fichiers obéit : il ne connaît pas la notion de dossier prévu.

<!--
Faire construire trois noms dans le terminal, dont un qui remonte et un absolu, et faire lire le chemin obtenu.
Demander ce que l'opérateur de jointure vérifie, et faire constater qu'il ne vérifie rien.
Montrer que le système de fichiers obéit au chemin calculé, sans aucune notion de dossier prévu.
Piège : comparer les chaînes avant résolution, alors qu'un préfixe textuel se contourne et qu'un lien symbolique ne se voit pas.
-->

---

## XVI. Résoudre, puis comparer

![Trois noms possibles, une seule résolution, et une décision prise sur le chemin réel plutôt que sur le texte reçu](assets/deck/m6c04-chemin.svg)

- `resolve()` supprime les remontées et rend le chemin réel.
- `is_relative_to` compare alors deux chemins absolus, pas deux chaînes.
- Comparer avant résolution ne vaut rien : un préfixe textuel se contourne.

---

## XVII. On contrôle ce que le système ouvrira

```python
from fastapi import HTTPException


def lire_note(nom: str) -> str:
    """Rend le contenu d'une note du labo, par son nom."""
    racine = BASE.resolve()
    chemin = (racine / nom).resolve()
    if not chemin.is_relative_to(racine):
        raise HTTPException(status_code=404, detail="note inconnue")
    return chemin.read_text(encoding="utf-8")
```

- `resolve()` suit aussi le lien symbolique, **qu'une comparaison de chaînes ne voit pas**.
- Un segment de chemin arrive déjà décodé : on ne compare pas ce que l'appelant a écrit.

<!--
Faire lire les deux résolutions et demander pourquoi la racine est résolue elle aussi.
Faire constater que la comparaison porte sur des chemins absolus, donc sur ce que le système ouvrira réellement.
Demander pourquoi le refus est un 404 : répondre qu'un 403 confirmerait l'existence du fichier.
Piège : résoudre le chemin de l'appelant sans résoudre la racine, ce qui laisse un lien symbolique sortir du dossier.
-->

---

## XVIII. Le contrat borne, la requête sépare

```python
from typing import Literal

from pydantic import BaseModel, Field


class FiltreSalle(BaseModel):
    q: str = Field(default="", max_length=80)
    tri: Literal["nom", "capacite"] = "nom"
```

- Le contrat décide de ce qui est accepté : type, bornes, liste fermée.
- Il ferme deux portes : une longueur démesurée, une colonne de tri inventée.
- Une valeur de quatre-vingts caractères est dans les bornes et referme une chaîne.
- Le contrat a borné, il n'a pas séparé : c'est le rôle de la requête.

<!--
Faire nommer les deux portes que le contrat ferme avant même d'atteindre la requête.
Demander ce que ce contrat ne protège pas, et laisser le groupe chercher une valeur de quatre-vingts caractères qui referme une chaîne.
Faire dire à quelle couche appartient la séparation, puisque ici elle n'est pas faite.
Piège : prendre une validation de forme pour un échappement, alors que le contrat borne et n'assemble rien.
-->

---

## XIX. Trois contrôles, un ordre stable

![Le contrat refuse la forme, la couche métier refuse le sens, la requête lie ce qui reste](assets/deck/m6c04-trois-controles.svg)

- **Seule la troisième** sépare la donnée de la syntaxe, donc seule elle protège.
- Inverser les deux premiers fait parler de types là où il faut parler de réservation.
- Posé sur le corps, la chaîne et le chemin, le contrat apparaît dans la documentation.

---

## XX. Le test qui échoue avant

```python
# tests/test_recherche_salles.py
FILTRE_PIEGE = "x%' OR '1'='1' -- "


def test_filtre_piege_ne_rend_aucune_salle(client, trois_salles):
    reponse = client.get("/salles", params={"q": FILTRE_PIEGE})
    assert reponse.status_code == 200
    assert reponse.json() == []
```

- Une assertion sur le statut ne distingue rien : il vaut 200 des deux côtés.
- Un test qu'on n'a jamais vu échouer ne mesure peut-être rien.
- Il porte sur la valeur qui déborde, pas sur un caractère interdit.
- Le nom dit la propriété, pas la technique employée.

<!--
Faire poser la valeur piège dans un terminal avant de la montrer dans le test, et faire constater ce que rend la version fautive.
Insister sur l'assertion : elle compare la liste rendue, le statut valant 200 des deux côtés.
Demander si le test a déjà été vu rouge, et faire dire ce qu'il mesure s'il ne l'a jamais été.
Piège : sans le commentaire final, la charge referme la chaîne sur une comparaison qui est fausse ; les deux versions rendent alors zéro ligne et le test passe aussi sur le code vulnérable.
-->

---

<!-- _class: exercise -->

## XXI. Exercices du chapitre 04

Énoncés et corrigés : [exercices 7 et 8](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/04-injections.md#04-exercices).

- 7\. Réécrire la recherche : deux filtres liés, un tri pris dans une liste fermée.
- 8\. Une commande, quatre variantes : lesquelles sont injectables, et pourquoi.

---

## XXII. Attaquer, puis corriger côté serveur

- La décision d'accès se prend **dans la requête, pas dans le client**.
- Injection : la valeur sort du texte au lieu d'être échappée.
- Les deux se prouvent : requête refusée, réponse qui le dit.
- Restent quatre familles : authentification, configuration, ressources, journaux.

---

<!-- _class: intercalaire -->
<!-- header: "05 - Conception non sécurisée et flux métier sensibles" -->
<!-- _header: "" -->

# 05 - Conception non sécurisée et flux métier sensibles




---

## I. Correctement codé, mal conçu

- Le code est juste, les tests sont verts, la fonctionnalité est livrée.
- Une relecture ligne à ligne ne trouve rien, et c'est le résultat attendu.
- La faille de conception **ne laisse aucune trace dans le code**.

---

## II. Une route qui ne laisse rien à redire

```python
# reservations.py : le parcours de réservation, réduit à trois routes
@app.post("/reservations", status_code=201)
def creer_reservation(corps: ReservationCreate, session: SessionDep) -> ReservationRead:
    salle = session.get(Salle, corps.salle_id)
    if salle is None:
        raise HTTPException(status_code=404, detail="Salle inconnue.")
    if corps.effectif > salle.capacite:
        raise RefusMetier("capacite_depassee")
    if chevauchement(session, corps.salle_id, corps.debut, corps.fin):
        raise RefusMetier("salle_indisponible")
    reservation = Reservation(**corps.model_dump())
    session.add(reservation)
    session.commit()
    session.refresh(reservation)
    return reservation
```

- Les modèles, la session et les contrôles viennent du socle du parcours.
- Chaque refus porte le code du contrat : **rien n'est levé sans enveloppe**.

<!--
Faire relire la route avec la consigne de chercher la faille, et laisser le silence s'installer.
Faire l'inventaire de ce que chaque refus garantit, en écrivant au tableau à côté des codes métier.
Demander ce qui n'est écrit nulle part dans cette fonction, et ne pas répondre : la diapositive suivante s'en charge.
Piège : une route lisible et complète met en confiance ; le défaut de conception ne se trouve pas dans les lignes mais dans ce qui manque.
-->

---

## III. Ce que chaque route garantit, ce qu'aucune ne dit

| Ce qui est garanti | Par quoi | Ce qui reste non dit |
| --- | --- | --- |
| l'effectif tient dans la salle | `capacite_depassee` | combien de réservations par demandeur |
| deux plages ne se chevauchent pas | `salle_indisponible` | quelle durée une réservation atteint |
| l'annulation n'est pas tardive | `annulation_tardive` | qui peut réserver au nom de qui |
| le corps est bien formé | le modèle Pydantic | ce qu'est une réservation active |

La colonne de droite est le sujet du chapitre.
<div class="glossaire"><strong>Pydantic</strong> : bibliothèque qui valide et sérialise à partir des annotations de type.</div>

---

## IV. Aucun état dans la table, et pourtant un état

![Les trois destins d'une réservation : active, terminée et conservée, annulée et effacée sans laisser de trace](assets/deck/m6c05-cycle-reservation.svg)

- Une annulation supprime la ligne : une réservation annulée n'existe plus.
- Une réservation terminée reste en base, parce que rien ne l'efface.
- Donc active veut dire : la fin n'est pas atteinte, et le comptage filtre sur `fin`.

---

## V. L'annulation détruit la trace

```python
@app.delete("/reservations/{reservation_id}", status_code=204)
def annuler_reservation(reservation_id: int, session: SessionDep) -> None:
    reservation = session.get(Reservation, reservation_id)
    if trop_tard(reservation.debut):
        raise RefusMetier("annulation_tardive")
    session.delete(reservation)
    session.commit()
```

- Combien un demandeur a annulé, donc qui use du service sans l'occuper.
- Combien de fois une salle a été réservée puis libérée, donc ce qu'elle a servi.
- Le défaut est aussi dans **ce qu'un choix antérieur rend impossible**.

<!--
Faire exécuter l'annulation devant le groupe, puis demander de retrouver la réservation supprimée.
Faire constater qu'aucune ligne ne subsiste, donc que la question posée par le métier devient sans réponse.
Demander ce que le code aurait dû garder pour que la trace survive, et faire nommer la différence entre supprimer et annuler.
Piège : le défaut n'est pas dans cette fonction mais dans un choix de modèle antérieur ; corriger ici seul ne rend pas la trace.
-->

---

## VI. Un plafond compterait des chaînes

- `demandeur` est une chaîne libre : ni compte lié, ni contrainte d'unicité.
- Deux graphies voisines désignent la même personne, deux homonymes se confondent.
- Un plafond **comptera des chaînes**, trop strict pour l'un, trop permissif pour l'autre.

---

## VII. Le planning que personne n'a défini

- La lecture rend l'historique d'une salle, avec le nom des demandeurs.
- Public, réservé aux demandeurs, ou vu de l'exploitant : nul ne l'a écrit.
- La question jamais posée, c'est **le premier client écrit qui y répond**.

---

## VIII. Chaque absence appartient à quelqu'un

| L'exigence absente | À qui elle revenait | Ce que son absence produit |
| --- | --- | --- |
| un plafond de réservations actives | au commanditaire | une offre absorbable par un compte |
| une durée maximale de réservation | au commanditaire, puis au développeur | trois semaines passent les mêmes contrôles |
| le droit de réserver au nom d'un tiers | à qui a spécifié `demandeur` | un comportement décidé par les tests |

- Une exigence ambiguë produit le même dégât qu'une exigence absente.

Ce qui n'appartient à personne ne se fait pas.

---

## IX. Trois gestes, aucun outil

- Réécrire le service en une phrase : des personnes réservent des salles.
- Confronter la phrase aux routes : que permet celle-ci appelée cent fois.
- Écrire les questions restées sans réponse : elles attendent un responsable.

---

## X. A06 Insecure Design, une catégorie pour l'absence

> Devant une fonctionnalité, demander ce qu'elle permet quand on l'utilise trop ou trop vite.

- Aucune des trois exigences **ne se corrige par un correctif** : on écrit la règle.
- Une liste de défauts techniques ne couvrait pas les applications qui n'ont rien décidé.
- Posée à la description, la question coûte une phrase ; après, une migration.

---

## XI. Trois questions, dans cet ordre

![Trois questions qui se répondent, et l'ordre dans lequel elles se posent](assets/deck/m6c05-modele-menace.svg)

- Un modèle de menace tient sur une page et ne demande aucun outil.
- Commencer par l'acteur produit des listes de menaces sans cible.
- L'actif d'abord : il désigne l'acteur et la frontière à valider.

---

## XII. Un actif se nomme en service rendu

- « Le serveur » ou « la base » ne décident de rien, **donc ne protègent rien**.
- Trois actifs : la disponibilité, l'équité, l'exactitude du planning.
- La confiance entamée ne revient pas : elle passe devant ce qui se répare.

---

## XIII. Ce que chaque réponse engage

| Question | Réponse sur le parcours | Ce que la réponse engage |
| --- | --- | --- |
| Que protège-t-on ? | la disponibilité, l'équité, l'exactitude du planning | un actif est un choix : non nommée, l'équité n'est défendue par personne |
| Contre qui ? | un demandeur qui automatise, un visiteur sans compte | l'acteur anonyme échappe au jeton : le contrôle change de nature |
| Où la confiance s'arrête ? | entre le client et la route, entre la route et la base | chaque flèche franchie est un endroit où valider |

Ce sont les flèches qui portent l'information utile, pas les boîtes.

---

## XIV. Trois confusions qui coûtent

| On écrit | Pourquoi cela ne protège rien |
| --- | --- |
| une adresse réseau comme acteur | c'est une topologie, pas une intention |
| un pare-feu comme frontière | la frontière est dans l'application |
| dix acteurs | des personnes ou des adresses, pas des pouvoirs |

Trois acteurs suffisent : un compte ordinaire, un compte d'administration, un visiteur sans compte.

---

## XV. Un catalogue n'est pas un modèle

- Un catalogue énumère ce qui peut arriver dans une application quelconque.
- Un modèle dit ce qui compte ici, et donc ce qui n'y compte pas encore.
- Les trois questions rendent le catalogue lisible : elles disent quoi lire d'abord.

---

## XVI. La forme d'un scénario d'abus

- En tant que tel acteur, je peux faire ceci, ce qui atteint tel actif.
- Je peux occuper toutes les plages de la semaine : la disponibilité.
- Je peux réserver au nom d'un tiers : l'exactitude du planning.
- Je peux réserver puis annuler au dernier moment : la disponibilité.

---

## XVII. Un usage, pas un mode opératoire

- Décrire un geste apprend à reproduire une attaque.
- Décrire un usage apprend un raisonnement, et il se transpose.
- Un scénario transforme une protection implicite en protection nommée.
- Il se garde après la parade : il explique pourquoi la règle existe.

---

## XVIII. Ce que l'abus coûte, ce qu'il coûte à préparer

| | mise en oeuvre facile | mise en oeuvre coûteuse |
| --- | --- | --- |
| coût élevé pour la cible | à traiter en premier | à surveiller dans les journaux |
| coût faible pour la cible | à consigner, sans priorité | à ignorer |

Un ordre de travail, **pas un jugement de gravité**.

---

## XIX. Là où un scénario survit

- Dans un document de conception, personne ne le lit au moment d'écrire la route.
- En tête du fichier de tests, il se relit à l'endroit à contredire.
- La question en revue : cette route ferme-t-elle le scénario qui la concerne.

---

## XX. Le mot qui porte la catégorie est multiplicateur

![Une requête par seconde suffit à occuper les quarante plages d'une salle en moins d'une minute](assets/deck/m6c05-multiplicateur.svg)

- API6:2023, accès non restreint aux flux métier sensibles : la catégorie du référentiel.
- Une requête coûte un prix dérisoire ; mille coûtent mille fois ce prix.
- La victime n'est pas toujours le serveur : parfois l'offre, parfois une facture.
- Le service répond, et vite : il a seulement été vidé de son contenu.

---

## XXI. Trois flux, trois victimes

| Flux | Ce qui se multiplie | Qui paie |
| --- | --- | --- |
| réserver une salle | la demande, jusqu'à saturer l'offre | les autres demandeurs |
| publier un commentaire | le stockage et la modération | l'exploitant, en heures |
| demander un code par message | un envoi facturé à l'unité | l'organisation, en argent |

Seul le premier existe dans le socle du parcours.

---

## XXII. Pourquoi la parade est rarement choisie

- L'acteur paie une seconde de script ; la victime paie une semaine de planning.
- La parade coûte tout de suite à quelqu'un qui n'est pas la victime.
- Un script écrit par un utilisateur satisfait produit le même effet, sans intention.

---

## XXIII. Sur quoi on compte, et sur quelle durée

| Clé de comptage | Ce qu'elle protège | Ce qu'elle laisse passer |
| --- | --- | --- |
| le demandeur | l'équité entre les personnes | plusieurs comptes |
| la salle | la salle la plus demandée | une réservation dans chacune |
| la période | les heures de pointe | la nuit et les fins de semaine |

Une fenêtre mensuelle **n'empêche pas d'occuper la semaine prochaine**. Et la bonne clé est celle de l'actif nommé en section II.

---

## XXIV. Aucun correctif ne ferme ce défaut

- Le code fait ce qu'il doit : il accepte une réservation valide.
- Pas de ligne à déplacer, pas de contrôle oublié.
- La règle apporte un plafond, un comportement au-delà, un responsable.
- Aucune des trois ne se déduit du code : la décision revient au commanditaire.

---

## XXV. Quatre familles, chacune laisse un trou

| Famille | Ce qu'elle fait | Ce qu'elle ne fait pas |
| --- | --- | --- |
| le plafond | un nombre maximal de réservations actives | il ne ralentit rien |
| le délai | un temps minimal avant l'échéance | il n'empêche pas d'occuper une fenêtre entière |
| la preuve de présence | une validation humaine, un code envoyé | elle ralentit l'automatisation sans l'empêcher |
| la traçabilité | journaliser et alerter au-delà d'un seuil | elle ne protège rien par elle-même |

Les trois premières se combinent : le plafond ferme l'occupation massive, le délai ferme la rafle des plages lointaines, la preuve de présence ralentit le reste.

---

## XXVI. Un quota n'est pas une limite de débit

| | une limite de débit | un quota |
| --- | --- | --- |
| ce qu'elle compte | des requêtes par intervalle | ce que l'action métier a produit |
| ce qu'elle protège | le serveur | le service |
| ce qu'elle laisse passer | occuper la semaine en dix minutes | mille requêtes par minute |

---

## XXVII. Un plafond se choisit sur une mesure

- Le demandeur le plus chargé du mois en détenait douze.
- Un plafond à cinq ferme alors un usage que personne ne jugeait abusif.
- L'exception se prévoit : une équipe qui réserve dix salles en une matinée.
- Griser un bouton **n'est pas un quota** : la route reste ouverte à qui l'appelle.

---

## XXVIII. Une exigence tient en trois parties

- Une phrase qui nomme la règle, dans les termes du métier.
- Un seuil chiffré, et ce qu'il compte : les réservations actives.
- Le comportement au-delà : le statut 409 et le code `quota_atteint`.
- Sans seuil, elle n'est pas vérifiable ; **sans refus, pas exploitable**.

---

## XXIX. La phrase modèle

Un demandeur ne peut détenir plus de cinq réservations actives. Une création qui porterait ce total à six est refusée avec le statut 409 et une enveloppe `{code, message}` dont le code vaut `quota_atteint`.

- On peut la contredire par une observation, et une seule lecture en découle.

---

## XXX. Quatre formulations à réécrire

| Ce qu'on lit | Pourquoi cela ne tient pas | À écrire à la place |
| --- | --- | --- |
| ne pas abuser du service | aucun seuil, donc aucune observation | un nombre, une période, un objet |
| limiter les réservations | par minute, par jour, au total ? | la clé de comptage |
| refuser les utilisateurs suspects | suspect n'est pas une propriété | la condition qui rend le refus reproductible |
| afficher un message d'erreur | un message n'est pas un comportement | le statut et le code métier |

---

## XXXI. Le contrat s'étend, l'enveloppe ne bouge pas

- Le socle porte trois valeurs métier, aucune ne décrit un dépassement de quota.
- La valeur n'existait pas, parce que la règle n'existait pas.
- Écrire l'exigence oblige à nommer celle qu'elle ajoute : `quota_atteint`.

---

## XXXII. Cinq ne se déduit pas de la table

- Le seuil est une politique d'accès aux salles, elle appartient au commanditaire.
- Le développeur apporte la contrainte technique qui rend le chiffre tenable.
- Un seuil que personne ne justifie **change au premier mécontentement**.

---

## XXXIII. Deux propriétés, et une troisième implicite

- Vérifiable : quelqu'un peut écrire l'observation qui la contredit.
- Bornée : elle dit ce qui se passe à la limite, pas seulement en deçà.
- Et elle nomme ce qu'elle compte : les réservations actives, pas les lignes.

---

## XXXIV. Une exigence n'est pas un critère d'acceptation

| | critère d'acceptation | exigence de sécurité |
| --- | --- | --- |
| ce qu'il dit | ce qui doit marcher pour livrer | ce qui reste vrai hors usage prévu |
| face à un délai | il se négocie | elle se reporte avec une date |
| sa violation | la fonctionnalité n'est pas livrée | elle n'est pas négociable |

---

## XXXV. Une exigence survit là où elle est contredite

- Dans un document que personne n'ouvre au moment de coder, elle n'existe pas.
- Le seul endroit où elle survit est **le test qui la vérifie à chaque exécution**.
- D'où la suite : ce n'est pas un appendice technique, c'est la même décision.

---

## XXXVI. Deux cas au minimum

```python
# tests/test_quota_reservations.py
SEUIL_ACTIVES = 5


def test_cinquieme_reservation_active_acceptee(client, quatre_actives):
    reponse = client.post("/reservations", json=corps_libre)
    assert reponse.status_code == 201


def test_sixieme_reservation_active_refusee(client, cinq_actives):
    reponse = client.post("/reservations", json=corps_libre)
    assert reponse.status_code == 409
    corps = reponse.json()
    assert corps["code"] == "quota_atteint"
    assert corps["message"]
```

- Le premier vérifie que la règle n'a pas fermé ce qu'elle devait laisser ouvert.
- Le second affirme statut, code et message : **un 409 nu trahirait le contrat**.
- Les préparations, quatre et cinq réservations actives, sont des fixtures.

<!--
Faire nommer les deux côtés de la règle : celui qui doit encore passer, et celui qui doit tomber.
Demander pourquoi le premier test compte autant que le second, et faire dire ce qu'un correctif trop large casserait.
Faire relire les trois assertions du refus et demander ce qu'un statut nu laisserait au client.
Piège : n'écrire que le cas de refus, puis découvrir en production que le seuil ferme aussi les réservations légitimes.
-->

---

## XXXVII. La propriété que personne n'écrit

```python
def test_annulation_rend_une_place_dans_le_quota(client, cinq_actives):
    identifiant = client.get("/reservations").json()[0]["id"]
    assert client.delete(f"/reservations/{identifiant}").status_code == 204
    assert client.post("/reservations", json=corps_libre).status_code == 201
```

- Sans lui, une implémentation qui compterait toutes les lignes passerait.
- Le service se fermerait à ses utilisateurs au bout d'un mois.
- Le seuil s'écrit une fois : recopié, il devient trois seuils.

---

## XXXVIII. Le plafond tient en cinq lignes

```python
def compter_actives(session: Session, demandeur: str, maintenant: datetime) -> int:
    """Compte les réservations du demandeur dont la fin n'est pas encore atteinte."""
    requete = select(func.count()).select_from(Reservation).where(
        Reservation.demandeur == demandeur,
        Reservation.fin > maintenant,
    )
    return session.exec(requete).one()


# dans creer_reservation, avant l'insertion
if compter_actives(session, corps.demandeur, horloge()) >= SEUIL_ACTIVES:
    raise RefusMetier("quota_atteint")
```

- La seule subtilité est `fin > maintenant` : le mot « actives » traduit une fois.
- Ces lignes ne sont pas la partie difficile : **c'était d'écrire l'exigence**.

<!--
Faire constater que la règle tient en cinq lignes et que la difficulté était ailleurs.
Demander ce que traduit exactement le mot actives, et faire relire la condition sur la fin plutôt que sur un état stocké.
Faire nommer le risque de recopier le seuil à trois endroits.
Piège : compter toutes les lignes de la table fermerait le service aux habitués, et cela se voit un mois plus tard.
-->

---

## XXXIX. Deux sur trois échouent d'abord

![h:250 De l'abus au test : le scénario fonde l'exigence, l'exigence fonde trois cas](assets/deck/m6c05-chaine-exigence-test.svg)

- Le second et le troisième échouent : la sixième réservation passe comme les autres.
- Le premier passe déjà : il prouve que le quota ne casse rien.
- Un test de quota vu vert le jour de son écriture **n'a pas mesuré le quota**.

---

## XL. Ce que ces tests ne prouvent pas

- Que cinq soit le bon seuil : **aucun test ne juge une politique**.
- Le comptage simultané : deux demandeurs peuvent lire quatre et créer un cinquième.
- Ni l'acteur qui change de graphie : le plafond compte des chaînes.

---

## XLI. Les comptes déjà au-dessus du seuil

- Une règle qui refuse à partir de cinq laisse ces comptes sans aucun droit.
- Les réservations déjà créées entrent-elles dans le comptage, ou non.
- Et que fait-on des comptes au-dessus du plafond le jour de la mise en service.

---

<!-- _class: exercise -->

## XLII. Exercice du chapitre 05

Énoncé et corrigé : [exercice 9](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/05-conception-et-flux-metier.md#05-exercices).

- 9\. Deux usages abusifs de la réservation, puis le plus coûteux en exigence.
- Son seuil chiffré, et le comportement attendu au-delà, avec son code métier.

---

<!-- _class: intercalaire -->
<!-- header: "06 - Authentification défaillante" -->
<!-- _header: "" -->

# 06 - Authentification défaillante




---

## I. Où vit la preuve de l’identité

![La preuve naît à la connexion, puis vit côté serveur pour une session ou côté client pour un jeton](assets/deck/m6c06-trois-mecanismes.svg)

- Authentifier répond une fois, au moment de la connexion.
- Une session garde la réponse côté serveur, un jeton la porte côté client.
- Corriger la connexion en laissant le jeton ouvert, c’est **confondre les trois**.

---

## II. A07 en 2025, API2 en 2023

- *Authentication Failures* est le nom de A07 depuis l’édition 2025.
- *Broken Authentication* était le nom de 2021 : le citer date la fiche.
- L’édition 2023 des risques API garde *Broken Authentication* pour API2.
- Ils se corrigent tous sur le serveur, jamais dans l’interface.

---

## III. L’application de labo part d’avant les trois

![Avant l’atelier, demandeur est un nom fourni ; après, il est déduit du jeton rendu par la connexion](assets/deck/m6c06-demandeur.svg)

- `demandeur` est une chaîne libre : `POST /reservations` accepte n’importe quel nom.
- Ce n’est pas un défaut de code, c’est **l’absence du mécanisme**.
- L’atelier ajoute une table `compte` et une route `POST /connexion`.
- Les six routes du socle et leurs contrats ne changent pas.

---

## IV. Quatre défauts, une même famille

| Défaut | Ce qu’il livre | Où il se corrige ici |
| --- | --- | --- |
| La réponse distingue les cas | la liste des comptes existants | section II |
| Le mot de passe est rangé en clair | tous les mots de passe, d’un coup | section III |
| Rien ne borne les tentatives | un essai illimité par seconde | section IV |
| Le jeton est accepté sans être vérifié | l’identité de n’importe qui | section V |

Chacun se prouve par une requête ou par un test, **jamais par une relecture de code**.

---

## V. Une route de connexion rend un verdict binaire

- Tout ce qu’elle ajoute au verdict est **une information offerte** à qui essaie des comptes.
- Statut, texte, en-tête et durée : quatre canaux pour la même réponse.
- Rien de tout cela n’est utile à qui se connecte légitimement.

---

## VI. Trois cas, trois réponses, et la liste des comptes

| Cas envoyé | Statut | Code rendu | Ce que l’appelant apprend |
| --- | --- | --- | --- |
| compte inconnu | 404 | `compte_inconnu` | ce courriel n’a pas de compte |
| mot de passe faux | 401 | `mot_de_passe_incorrect` | ce courriel a un compte |
| compte désactivé | 403 | `compte_desactive` | ce courriel a un compte, et son état |

Quatre requêtes suffisent pour lister les comptes, sans forcer un seul mot de passe.

---

## VII. Le code de départ, cas par cas

```python
@app.post("/connexion")
def connexion(identifiants: Identifiants, session: SessionDep) -> dict[str, str]:
    compte = session.exec(
        select(Compte).where(Compte.courriel == identifiants.courriel)
    ).first()
    if compte is None:
        raise Refus(404, "compte_inconnu", "Compte inconnu.")
    if compte.mot_de_passe != identifiants.mot_de_passe:
        raise Refus(401, "mot_de_passe_incorrect", "Mot de passe incorrect.")
    if not compte.actif:
        raise Refus(403, "compte_desactive", "Compte désactivé.")
    return {"jeton": creer_jeton(compte)}
```

`Refus` porte un statut, un code et un message, et un gestionnaire le rend en `{code, message}`.

<!--
Poser la route comme celle qu'on écrirait naturellement, et faire défendre chaque refus par le groupe.
Demander combien de requêtes suffisent pour savoir quels courriels existent.
Faire remarquer que le mot de passe est comparé à une chaîne, ce qui sera corrigé plus loin dans le chapitre.
Piège : le code est lisible et suit le contrat du socle ; le défaut n'est pas dans sa forme mais dans ce que chaque réponse distincte apprend.
-->

---

## VIII. La réponse uniforme

```python
def identifiants_invalides() -> Refus:
    return Refus(401, "identifiants_invalides", "Identifiants invalides.")


@app.post("/connexion")
def connexion(identifiants: Identifiants, session: SessionDep) -> dict[str, str]:
    compte = session.exec(
        select(Compte).where(Compte.courriel == identifiants.courriel)
    ).first()
    if compte is None:
        raise identifiants_invalides()
    if not verifier(identifiants.mot_de_passe, compte.empreinte):
        raise identifiants_invalides()
    if not compte.actif:
        raise identifiants_invalides()
    return {"jeton": creer_jeton(compte)}
```

Une seule fabrique de refus, employée trois fois : les trois textes ne peuvent plus diverger.

<!--
Faire comparer les deux versions ligne à ligne, et entourer les trois endroits qui ont perdu leur distinction.
Demander ce que la fabrique garantit en plus d'éviter la recopie : les textes ne peuvent plus diverger.
Faire poser la question qui vient tout de suite, celle de la durée de réponse, et l'annoncer pour la suite du chapitre.
Piège : croire qu'un refus unique suffit, alors que le temps de traitement et le journal racontent encore l'histoire.
-->

---

## IX. Ce que la réponse uniforme ne règle pas

- Le refus d’un compte désactivé se journalise côté serveur, pas dans la réponse.
- Le corps doit garder la même longueur : **un texte qui varie trahit le cas**.
- La durée, elle, reste différente : c’est le canal suivant.

---

## X. Le temps de réponse parle aussi

![Le compte absent répond sans hacher, le compte présent hache : l’écart se mesure depuis l’extérieur](assets/deck/m6c06-temps-reponse.svg)

- Un compte absent rend une réponse immédiate, un compte présent paie une empreinte lente.
- L’écart se mesure requête après requête, sans lire une ligne de code.
- Ralentir le cas rapide, **jamais accélérer le cas lent** : l’inverse annule le hachage.

---

## XI. Vérifier contre une empreinte factice

```python
import bcrypt

EMPREINTE_FACTICE = bcrypt.hashpw(b"mot de passe de demonstration", bcrypt.gensalt(rounds=12))


def verifier_compte(compte: Compte | None, mot_de_passe: str) -> bool:
    """Vérifie dans le même temps qu'un compte existe ou non."""
    if compte is None:
        bcrypt.checkpw(mot_de_passe.encode(), EMPREINTE_FACTICE)
        return False
    return bcrypt.checkpw(mot_de_passe.encode(), compte.empreinte.encode())
```

- La mesure reste bruitée par le réseau : elle demande des séries et une moyenne.
- Le compteur ajoute un écart : **un compte bloqué répond sans hachage**.

<!--
Faire lire la fonction en partant du cas absent, le plus contre-intuitif : on hache pour ne rien vérifier.
Demander pourquoi l'empreinte factice existe et ce qu'elle coûte à chaque appel.
Faire constater que la mesure depuis l'extérieur est bruitée, et qu'elle demande des séries et une moyenne.
Piège : régénérer l'empreinte factice à chaque appel rend le cas absent plus lent que le cas présent, et retourne le signal.
-->

---

## XII. L’inscription pose la même question

- Annoncer qu’un courriel est déjà pris transforme le formulaire en annuaire.
- Elle répond sans authentification, et sans tenter un mot de passe.
- On rend la même réponse dans les deux cas, et un message part à l’adresse.
- Seule la boîte du destinataire apprend la vérité.

---

## XIII. Un mot de passe ne se stocke pas

```python
from sqlmodel import Field, SQLModel


class Compte(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    courriel: str = Field(index=True, unique=True)
    mot_de_passe: str
    actif: bool = True
```

- On n’en garde qu’une empreinte dont on ne revient pas.
- Le modèle de départ la range dans une colonne de texte et la compare à l’identique.
- La fuite n’est pas une faille d’accès : **elle est instantanée** le jour où la base sort.

<!--
Montrer le modèle de départ sans commentaire, et demander ce qui se passe le jour où la base sort.
Faire dire ce qu'une colonne de texte garde exactement, et pourquoi la comparaison à l'identique est le signe du défaut.
Faire nommer la différence entre une faille d'accès et une faille de stockage.
Piège : la faille est instantanée et sans trace d'usage ; personne ne la voit tant que la base reste dedans.
-->

---

## XIV. Une empreinte, un sel, un coût

![Inscription : sel tiré et fonction lente ; connexion : recalcul et comparaison de l’empreinte rangée](assets/deck/m6c06-empreinte.svg)

- Une empreinte **ne se relit pas** : elle se recalcule et se compare.
- Le sel n’est pas un secret : il voyage avec l’empreinte, et son unicité suffit.
- Le coût décide du nombre d’essais par seconde d’un attaquant muni de la base.
- Ni le sel ni le coût ne réparent une fuite déjà survenue.
<div class="glossaire"><strong>sel</strong> : valeur aléatoire ajoutée avant hachage, pour que deux mots de passe identiques diffèrent.</div>

---

## XV. Ce que porte la valeur rangée

```text
$2b$12$KIXQJ4Y9pWc0nS3j7Zx8QeY1r2Lm5Nv6Bd4Tf0Gh3Jk8Wp1Cq2Rs
  |  |  |                                             |
  |  |  +- sel, puis empreinte, encodés ensemble         |
  |  +---- coût, 12 itérations                          |
  +------- variante de l’algorithme                      |
```

Un seul texte porte les trois informations : la vérification n’a besoin de rien d’autre.

---

## XVI. La recette maison tient en une ligne, et elle est fausse

```python
import hashlib


def empreindre_maison(mot_de_passe: str, sel: str) -> str:
    return hashlib.sha256((sel + mot_de_passe).encode()).hexdigest()
```

- Elle a un sel, une fonction à sens unique, et elle ne protège de rien.
- SHA-256 est faite pour être rapide : une carte graphique en calcule des milliards.
- La corriger demande de réinventer un paramétrage qu’une bibliothèque expose déjà.

---

## XVII. bcrypt : saler, coûter, comparer

```python
import bcrypt


def empreindre(mot_de_passe: str) -> str:
    return bcrypt.hashpw(mot_de_passe.encode(), bcrypt.gensalt(rounds=12)).decode()


def verifier(mot_de_passe: str, empreinte: str) -> bool:
    return bcrypt.checkpw(mot_de_passe.encode(), empreinte.encode())
```

- Le coût se règle, il ne se copie pas : douze itérations sont un point de départ.
- bcrypt n’emploie que 72 octets : le comportement de la version retenue se teste.
- `checkpw` compare en temps constant, ce qu’une égalité de chaînes ne garantit pas.

<!--
Faire lire les deux fonctions et demander ce que la bibliothèque fait à la place de l'auteur.
Faire chercher où est le sel, puisqu'il n'apparaît nulle part dans le code.
Insister sur la comparaison en temps constant, puis poser la question des 72 octets.
Piège : recopier le coût trouvé ailleurs au lieu de le régler sur sa machine, et croire qu'un coût élevé compense un mot de passe faible.
-->

---

## XVIII. Migrer à la connexion

```python
from secrets import compare_digest


def verifier_et_migrer(compte: Compte, mot_de_passe: str, session: SessionDep) -> bool:
    if compte.empreinte.startswith("$2b$"):
        return verifier(mot_de_passe, compte.empreinte)
    if not compare_digest(compte.empreinte, mot_de_passe):
        return False
    compte.empreinte = empreindre(mot_de_passe)
    session.add(compte)
    session.commit()
    return True
```

- On **ne calcule pas** l’empreinte d’une valeur qu’on n’a jamais reçue.
- Pour un compte sans mot de passe connu, la réinitialisation est la seule sortie.

<!--
Poser le problème avant le code : une base qui contient déjà des mots de passe en clair.
Faire lire les trois branches et demander dans quel cas l'empreinte est écrite.
Demander ce qu'on fait d'un compte dont le mot de passe n'est pas connu, et faire dire que la réinitialisation est la seule sortie.
Piège : hacher à la première lecture un mot de passe qu'on n'a jamais reçu verrouille le compte pour de bon.
-->

---

## XIX. Compter par quoi

| Clé de comptage | Ce qu’elle arrête | Ce qu’elle laisse passer | Son coût collatéral |
| --- | --- | --- | --- |
| le compte | l’acharnement sur un compte | la pulvérisation, un essai par compte | un tiers verrouille le compte d’autrui |
| l’adresse d’origine | une source unique et insistante | la rotation d’adresses | une salle entière partage une adresse |
| le couple compte et adresse | le cas le plus courant | la pulvérisation distribuée | un compteur par couple, donc des lignes |
| le jeton ou la session | l’abus d’une session volée | la connexion, qui n’a pas de jeton | hors de la route de connexion |

Une limitation rend une campagne plus chère, elle ne rend pas un mot de passe plus fort.

---

## XX. La fenêtre glissante

![Un appel passe le filtre de la fenêtre, le plafond atteint rend 429, sinon l’instant est enregistré](assets/deck/m6c06-compteur.svg)

- La clé est le couple compte et adresse ; la fenêtre ne compte que les essais récents.
- Un refus 429 `trop_de_tentatives` sort par la même enveloppe que les autres refus.

---

## XXI. Le compteur, dans la mémoire du processus

```python
import time

TENTATIVES: dict[tuple[str, str], list[float]] = {}
PLAFOND = 5
FENETRE = 300.0


def compter(cle: tuple[str, str], maintenant: float | None = None) -> int:
    """Rend le nombre de tentatives dans la fenêtre, et enregistre celle-ci."""
    instant = maintenant if maintenant is not None else time.monotonic()
    essais = [t for t in TENTATIVES.get(cle, []) if instant - t < FENETRE]
    if len(essais) >= PLAFOND:
        TENTATIVES[cle] = essais
        raise Refus(429, "trop_de_tentatives", "Trop de tentatives.")
    essais.append(instant)
    TENTATIVES[cle] = essais
    return len(essais)
```

- Le dictionnaire meurt au redémarrage : chaque déploiement offre un quota neuf.
- Il ne vaut que pour un processus : quatre instances, quatre fois le plafond.
- Il n’expire pas les clés inutilisées : une fuite de mémoire lente.

Un cache partagé ou une table dédiée est la suite logique : cela se dit au commanditaire, cela ne s’improvise pas le dernier jour.

<!--
Faire lire le dictionnaire global et demander où il vit : dans le processus, nulle part ailleurs.
Demander ce qui arrive au plafond après un déploiement, puis avec quatre instances derrière un répartiteur.
Faire nommer les trois défauts écrits sous le code, et demander lequel se corrige sans changer d'architecture.
Piège : le compteur semble fonctionner en démonstration parce qu'il n'y a qu'un processus ; la production le multiplie en silence.
-->

---

## XXII. Ce qu’une borne ne protège pas

- Le mot de passe réutilisé ailleurs : **la campagne ne se répète jamais sur un compte**.
- Elle se ralentit par un mot de passe unique et une liste de valeurs compromises.
- La fuite par une autre route : réinitialisation bavarde, journal qui garde la valeur.

---

## XXIII. Le verrouillage d’autrui et le compteur

- Verrouiller le compte d’un tiers **n’a pas besoin d’y entrer**, il suffit de l’en empêcher.
- C’est l’argument de la fenêtre glissante contre le verrouillage définitif.
- Le compteur est un état écrit par un appelant non authentifié, sans borne de taille.

---

## XXIV. Un jeton se vérifie sur trois éléments

![Un jeton porte un en-tête, une charge lisible par tous et une signature recalculée avec la clé du serveur](assets/deck/m6c06-jeton.svg)

- Une bibliothèque de jetons n’impose rien : elle applique ce qu’on lui passe.
- Algorithme, clé et champs attendus se fixent à l’appel, jamais dans le jeton.

---

## XXV. Trois façons de ne pas vérifier

```python
import jwt

charge = jwt.decode(jeton, options={"verify_signature": False}, algorithms=["HS256"])
```

```python
entete = jwt.get_unverified_header(jeton)
charge = jwt.decode(jeton, CLE, algorithms=[entete["alg"]])
```

- La première lit la charge sans contrôler la signature : tout jeton est valide.
- La seconde demande au client avec quelle clé il souhaite être cru.
- Un en-tête `none` désigne l’absence de signature.
- Un algorithme symétrique fait vérifier avec la clé publique, qui est publique.

Le troisième défaut est le même, écrit autrement : une clé publique rangée dans une variable nommée secrète.

---

## XXVI. La vérification qui impose les trois

```python
import jwt

charge = jwt.decode(
    jeton,
    CLE,
    algorithms=["HS256"],
    options={"require": ["exp", "sub"]},
)
```

> Un jeton est une donnée de l’appelant : il dit qui parle, **jamais ce que l’appelant a le droit de faire**.

La clé se lit dans l’environnement, jamais dans le dépôt : ici HMAC, sans fournisseur d’identité.

<!--
Faire comparer l'appel à celui de la diapositive précédente, et entourer les arguments ajoutés.
Demander ce que le champ obligatoire change pour un jeton qui n'a pas de date d'expiration.
Faire lire la citation à voix haute et demander ce qu'elle interdit de ranger dans un jeton.
Piège : exiger la présence de la date ne vérifie pas qu'elle est passée ; c'est le décodage qui refuse un jeton expiré, et il faut le savoir avant de conclure.
-->

---

## XXVII. Expiration, révocation, renouvellement

```python
import jwt

charge = jwt.decode(jeton, CLE, algorithms=["HS256"], options={"require": ["exp", "sub", "ver"]})
compte = session.get(Compte, int(charge["sub"]))
if compte is None or charge["ver"] != compte.version:
    raise Refus(401, "jeton_revoque", "Jeton invalide.")
```

- Quinze minutes transforment une prise définitive en quelques minutes d’accès.
- Sans `exp`, la vérification ne contrôle rien : `require` rend le jeton invalide.
- La révocation demande un état : un entier de version, incrémenté avec le compte.
- Le jeton de rafraîchissement est le vrai secret : longue durée, révocable, rangé.

Ce contrôle coûte une lecture par appel : soit on relit l’état, soit on accepte que la révocation prenne effet à l’expiration.

<!--
Faire lire les deux lignes de contrôle qui suivent le décodage, et demander ce qu'elles coûtent par appel.
Poser le compromis : relire l'état à chaque requête, ou accepter que la révocation attende l'expiration.
Faire nommer ce qui doit être rangé et ce qui doit rester hors du jeton.
Piège : un jeton signé n'est pas un jeton révocable ; sans entier de version, il reste valide jusqu'à sa date.
-->

---

<!-- _class: exercise -->

## XXVIII. Exercices du chapitre 06

Énoncés et corrigés : [exercices 10 et 11](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/06-authentification-defaillante.md#06-exercices).

- 10\. Du clair au hachage : remplacer le stockage en clair, migrer les comptes de test, prouver que la vérification passe.
- 11\. Une réponse qui ne dit rien : deux requêtes, une seule réponse.

---

<!-- _class: intercalaire -->
<!-- header: "07 - Configuration, supply chain et intégrité" -->
<!-- _header: "" -->

# 07 - Configuration, supply chain et intégrité




---

## I. Quatre réglages, quatre portes

| Réglage | Ce qu'il ouvre |
| --- | --- |
| `/docs`, `/redoc`, `/openapi.json` | le catalogue des routes, à jour, en JSON |
| mode debug | chemin source, numéro de ligne, versions |
| `allow_origins=["*"]` | tout site lit les réponses |
| compte de démonstration | un accès oublié, avec ses droits |

A02:2025 note que toutes les applications examinées présentaient au moins une faute de cette famille.
<div class="glossaire"><strong>JSON</strong> : JavaScript Object Notation, format texte à six types de valeur que l'API échange.</div>

---

## II. Trois adresses que personne n'a déclarées

![Le réglage ferme les trois adresses d'un coup : elles rendent 404, la route n'existe plus](assets/deck/m6c07-documentation-publiee.svg)

- `/openapi.json` est la plus bavarde : six routes, chaque schéma, en JSON.
- Une exception non gérée nomme le fichier, la ligne et les versions (CWE-209).
- Hors démonstration les trois valent `None`, et l'adresse rend 404.

---

## III. La documentation se ferme par le réglage

```python
# app/main.py, adresses de documentation pilotées par le réglage
from fastapi import FastAPI

from app.config import Reglages, reglages_du_processus


def creer_app(reglages: Reglages) -> FastAPI:
    """Construit l'application pour un jeu de réglages donné."""
    return FastAPI(
        title="API de réservation",
        docs_url="/docs" if reglages.expose_docs else None,
        redoc_url="/redoc" if reglages.expose_docs else None,
        openapi_url="/openapi.json" if reglages.expose_docs else None,
    )


app = creer_app(reglages_du_processus)
```

- `creer_app` rend l'application paramétrable, donc testable : la section V s'en sert.

<!--
Faire remarquer que l'application est construite par une fonction et non au niveau du module : c'est ce qui la rend testable.
Demander ce qu'une valeur absente produit concrètement, et faire vérifier l'adresse pour constater le 404.
Faire nommer le lieu du réglage, hors du code, et pourquoi il doit y être.
Piège : fermer la documentation sans jamais le tester, alors qu'une variable oubliée rouvre les trois adresses au démarrage suivant.
-->

---

## IV. Désarmer CORS élargit la surface

```python
# app/main.py, politique ouverte
from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)
```

La politique correcte est une liste fermée, écrite dans la configuration.

```python
# app/main.py, origines et méthodes déclarées
app.add_middleware(
    CORSMiddleware,
    allow_origins=reglages.origines_admises,
    allow_methods=["GET", "POST", "DELETE"],
    allow_headers=["Content-Type"],
)
```

- CORS : le navigateur demande au serveur quels sites peuvent lire ses réponses.
- L'étoile dit que tout site les lit : **la surface n'est plus le contrat**.

<!--
Poser les deux politiques côte à côte et faire entourer les trois étoiles de la première.
Demander qui applique la politique, du navigateur ou du serveur, et faire dire ce que CORS protège réellement.
Faire décrire ce qu'un site tiers peut lire avec l'étoile, puis ce qui reste possible sans elle.
Piège : croire que CORS protège l'API des appels qui ne viennent pas d'un navigateur, alors qu'il ne règle que la lecture d'une réponse par une page d'un autre site.
-->

---

## V. Deux en-têtes qui ne coûtent rien

```python
# app/main.py, directives de réponse
from fastapi import Request, Response


@app.middleware("http")
async def entetes_de_securite(requete: Request, suite) -> Response:
    reponse = await suite(requete)
    reponse.headers["X-Content-Type-Options"] = "nosniff"
    reponse.headers["Cache-Control"] = "no-store"
    return reponse
```

- Sans `Cache-Control`, une réservation annulée **survit dans le cache** du navigateur.

<!--
Faire exécuter deux requêtes, avant et après le middleware, et faire lire les en-têtes dans la réponse.
Demander ce que le cache interdit empêche exactement, et faire raconter le cas de la réservation annulée qui revient à l'écran.
Faire dire pourquoi ces deux en-têtes et pas une liste de dix.
Piège : les croire posés sur les seules réponses de succès, alors que le middleware les pose sur toutes, refus compris.
-->

---

## VI. Le compte de démonstration survit au déploiement

- Le jeu de démonstration sème un compte dont le mot de passe est dans le dépôt.
- Déployé tel quel, **il garde les droits qu'on lui a donnés**.
- A02:2025 : comptes par défaut restés actifs et inchangés.

> Une valeur de configuration ne se cite pas, fût-elle fictive.

---

## VII. Une API de six routes installe quarante paquets

- Aucun n'a été écrit, lu ni choisi dans l'équipe.
- A03:2025 : la moitié des répondants la classe première.
- Chaque arrêt du trajet, de la source au poste, ne vérifie qu'une chose.

---

## VIII. Directe, transitive, figée

![Trois dépendances déclarées tirent une quarantaine de paquets, et le verrou nomme celui qui tire chacun](assets/deck/m6c07-arbre-dependances.svg)

- Une transitive **n'a été choisie par personne** : c'est ce qui la rend facile à oublier.
- Le commentaire `# via` sépare une dépendance choisie d'une dépendance subie.

---

## IX. Des bornes flottantes au verrou

```toml
# pyproject.toml, bornes flottantes
[project]
dependencies = [
    "fastapi>=0.115",
    "sqlmodel>=0.0.22",
    "pytest>=8",
]
```

```text
# requirements.txt, une entrée par paquet de l'arbre résolu
fastapi==0.115.6
    # via -r requirements.in
pydantic==2.10.3
    # via fastapi, sqlmodel
starlette==0.41.3
    # via fastapi
```

- Deux postes installés à trois semaines d'intervalle ne posent pas les mêmes versions.
- Un changement de version au verrou est une ligne, relue en demande de fusion.
<div class="glossaire"><strong>pytest</strong> : outil de test Python : il découvre les fichiers test_*.py et exécute leurs fonctions.</div>

<!--
Faire lire les deux fichiers sans les comparer tout de suite, puis demander ce qui manque au premier.
Faire nommer ce que produit une borne ouverte sur un poste installé trois semaines plus tard, et ce que le second fichier garantit.
Faire remarquer le commentaire qui distingue la dépendance choisie de la dépendance subie.
Piège : prendre le verrou pour une garantie de sûreté ; il fige l'arbre, il ne dit rien de la vulnérabilité des versions figées.
-->

---

## X. Un verrou dit ce qu'on installe, pas si c'est sûr

- Il fixe l'arbre : mêmes versions partout, même build en intégration.
- Un verrou parfaitement lisible **peut figer un paquet vulnérable**.
- Une dépendance figée depuis deux ans est stable et abandonnée à la fois.

---

## XI. Le défaut n'est pas dans le code

| Année | Ce qui est compromis | Comment c'est entré |
| --- | --- | --- |
| 2019 | SolarWinds, environ dix-huit mille organisations | une mise à jour signée, légitime |
| 2025 | plus de cinq cents versions de paquets npm | un script à l'installation, des jetons volés |

L'application n'avait aucun défaut : **ce qu'elle installe en avait un**.

---

## XII. Un inventaire n'est pas un audit

```bash
python -m pip_audit -r requirements.txt -f cyclonedx-json -o sbom.json
```

- Le SBOM dit ce que le logiciel contient, **pas si ce contenu est dangereux**.
- Produit à la construction et publié avec l'artefact, il décrit le livrable.
- Une liste datée de six mois décrit une application qui n'existe plus.

---

## XIII. Un verrou se lit et s'installe sans réseau

```text
# requirements.txt, version exacte et empreinte
fastapi==0.115.6 --hash=sha256:...
pydantic==2.10.3 --hash=sha256:...
```

```bash
python -m pip install --require-hashes -r requirements.txt
```

- Les points de suspension remplacent soixante-quatre caractères hexadécimaux.
- `--require-hashes` refuse tout paquet dont la ligne n'en porte pas.
- Une entrée sans empreinte est à traiter, pas à ignorer.

---

## XIV. Sans réseau, l'outil ne conclut pas

![Un audit connecté interroge PyPI ou OSV et rend 0 ou 1 ; sans réseau l'appel échoue proprement et seule une base datée prend le relais](assets/deck/m6c07-audit-hors-ligne.svg)

- Sur un poste isolé l'appel échoue, et il échoue proprement.
- Un audit hors ligne ne remplace pas un audit connecté, il le prolonge.

---

## XV. Deux codes de sortie, tout ce qu'un pipeline demande

```bash
python -m pip_audit -r requirements.txt
python -m pip_audit -r requirements.txt -s osv -f json -o audit.json
```

- `0` quand aucun avis connu ne touche l'arbre, `1` dès qu'un avis existe.
- `--cache-dir` est un cache HTTP : il n'obtient rien sans réseau.
<div class="glossaire"><strong>HTTP</strong> : HyperText Transfer Protocol, protocole de requête et de réponse sans état où une méthode dit l'intention.</div>

---

## XVI. Une base locale ne vaut que par sa date

```json
[
  {"paquet": "exemple-paquet", "affectees": "<2.0.1", "corrigee": "2.0.1"}
]
```

- Le nom de paquet est fictif, et c'est volontaire.
- Elle ignore les avis publiés après sa dernière mise à jour.
- Elle ne dira jamais qu'un paquet absent est sûr.

---

## XVII. Un rapport se lit par colonne

| Colonne | Ce qu'elle décide |
| --- | --- |
| paquet | de quoi on parle |
| versions touchées | le projet est-il concerné |
| version corrigée | l'ordre des travaux |

Une ligne dont la version corrigée est déjà installée est un faux positif de lecture.

---

## XVIII. Une empreinte couvre un contenu

```bash
sha256sum api-reservation-1.4.0.tar.gz
```

- On compare la valeur à celle que l'éditeur publie à côté du fichier.
- Deux empreintes différentes désignent deux contenus différents.
- **C'est le fichier téléchargé** qu'on compare, pas la ligne de version du projet.

---

## XIX. Ce qu'une empreinte ne dit pas

- Elle ne dit rien de l'auteur du fichier.
- Elle ne protège pas celui qui contrôle le fichier et l'empreinte publiée.
- Une roue et une archive source de la même version portent deux empreintes.
- Un dépôt Git qui suit une branche installe autre chose un jour.

---

## XX. Ce qu'une signature ajoute

![Verrou, empreinte, signature : chacune répond à une question et laisse la suivante ouverte](assets/deck/m6c07-trois-verifications.svg)

- Elle est produite avec une clé privée, vérifiée avec la clé publique.
- Une signature valide prouve l'origine et l'intégrité, **jamais l'innocuité**.

---

## XXI. La signature a tenu sa promesse

- La mise à jour livrée était signée par son éditeur, correctement.
- Elle contenait néanmoins une porte dérobée : l'éditeur était compromis en amont.
- Confondre les deux garanties, c'est croire un fournisseur sur parole.
- A08:2025 : Software or Data Integrity Failures.

---

## XXII. Une donnée reçue, un artefact promu

- Une charge désérialisée sans schéma : `pickle`, `eval`, YAML permissif.
- Un schéma Pydantic borne ce qui entre.
- L'artefact se promeut d'un environnement à l'autre, **il ne se reconstruit pas**.
- Reconstruit à chaque étape, la recette ne dit plus rien.

---

## XXIII. Un test qui affirme une absence

```python
# tests/test_configuration.py
from fastapi.testclient import TestClient

from app.config import Reglages
from app.main import creer_app

PRODUCTION = Reglages(expose_docs=False, origines_admises=["https://app.exemple.test"])


def test_documentation_absente_hors_demonstration():
    client = TestClient(creer_app(PRODUCTION))
    assert client.get("/docs").status_code == 404
    assert client.get("/openapi.json").status_code == 404
```

- Il ne vérifie pas qu'une adresse répond : **il vérifie qu'elle ne répond plus**.

<!--
Faire lire le nom du test avant son contenu, et demander ce qu'il affirme.
Montrer que l'application est construite pour un jeu de réglages de production, ce qui rend l'absence vérifiable.
Demander ce que ce test protégerait le jour où quelqu'un remet l'adresse de documentation en dur.
Piège : écrire un test qui vérifie que l'adresse répond, ce qui est l'inverse de la propriété voulue et passera dans les deux configurations.
-->

---

## XXIV. L'assertion qui attrape la trace rendue

```python
def test_erreur_suit_lenveloppe_du_contrat():
    client = TestClient(creer_app(PRODUCTION))
    reponse = client.get("/reservations/999999")
    assert reponse.status_code == 404
    assert set(reponse.json()) == {"code", "message"}
```

- Elle compare l'ensemble des clés : **un champ de debug ajouté fait tomber le test**.

---

## XXV. La valeur interdite se dérive du réglage

```python
def test_valeur_interne_absente_des_reponses():
    reglages = Reglages(expose_docs=False, adresse_interne="http://10.0.0.12:8000")
    client = TestClient(creer_app(reglages))
    assert reglages.adresse_interne not in client.get("/salles").text
```

- La valeur n'apparaît qu'une fois, et sert aussi à construire l'application.
- Elle attrape ce qu'un schéma de sortie laisse passer : un champ oublié.

---

## XXVI. Trois règles propres aux tests de configuration

- Ils ne lisent jamais l'environnement : la valeur vient d'un objet du test.
- Le nom de l'interdit s'écrit une fois, dans un module dédié, et y reste.
- Une assertion porte sur le statut et sur l'enveloppe `{code, message}`.

---

## XXVII. Un seul ajout, avant la construction

```yaml
      - name: Contrôles de configuration et d'intégrité
        run: |
          python -m pytest tests/test_configuration.py -q
          python -m pip_audit -r requirements.txt
```

- L'étape casse la chaîne sur un code de sortie non nul.
- Aucun service, aucun compte, aucun réglage du dépôt à ajouter.

---

## XXVIII. Ce que l'échec arrête

![Deux commandes avant la construction ; un code de sortie non nul arrête l'étape et rien ne part](assets/deck/m6c07-pipeline.svg)

- Un test rouge arrête le travail, et `pip_audit` rend 1 sur un avis connu.

---

## XXIX. Ce que ce contrôle ne fait pas

- Il ne corrige rien : **il constate**.
- Il ne remplace pas un audit de sécurité.
- Il empêche une régression connue de revenir.
- Il ne protège que ce qu'il regarde : un réglage d'un autre fichier lui échappe.

---

## XXX. Un contrôle qu'on finit par désactiver

- Sans réseau, l'étape garde la configuration et laisse l'audit à un relevé daté.
- `--ignore-vuln` accepte un identifiant ; l'usage utile porte une date et une raison.
- Un contrôle qui échoue pour l'infrastructure **finit par être désactivé**.

---

<!-- _class: exercise -->

## XXXI. Exercice du chapitre 07

Énoncé et corrigé : [exercice 12](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/07-configuration-supply-chain-integrite.md#07-exercices).

- 12\. Trois défauts de configuration, un contrôle : corriger trois réglages dangereux, puis écrire le contrôle qui échoue si l'un revient.

---

## XXXII. La chaîne se contrôle, elle ne se croit pas

- Une configuration se vérifie par un test qui affirme une absence.
- La valeur interdite se dérive du réglage, jamais recopiée.
- Une signature prouve l'origine et l'intégrité, jamais l'innocuité.
- Le contrôle s'ajoute au pipeline existant, il ne réécrit rien.

---

<!-- _class: intercalaire -->
<!-- header: "08 - Défaillances cryptographiques" -->
<!-- _header: "" -->

# 08 - Défaillances cryptographiques




---

## I. Trois états, trois menaces, trois réponses

![Une même donnée en transit, au repos et en mémoire, la menace propre à chaque état et la réponse qui lui correspond](assets/deck/m6c08-trois-etats.svg)

- Une même donnée est dans les trois états, pas dans un seul.
- Aucune des trois réponses **ne remplace les deux autres**.

---

## II. L'état que personne ne surveille

- Une ligne de journal qui recopie le corps déplace la donnée vers un fichier non protégé.
- Un vidage mémoire sur incident la déplace vers un fichier de même nature.
- Ce qui n'a pas besoin d'être écrit **ne s'écrit pas**.

---

## III. Un mot de passe ne se stocke pas, il se vérifie

- Il n'appartient à aucun des trois états : **il ne se range pas, il se compare**.
- La base garde une empreinte, jamais la valeur.
- Même en connaissant la fonction employée, l'empreinte ne rend pas le mot de passe.

---

## IV. Ce qu'A04 ne demande pas

- Chiffrer suppose une clé, et une clé rangée avec la donnée n'achète rien.
- A04 demande de nommer la donnée, un mécanisme éprouvé, l'endroit de la clé.
- Elle **ne demande pas d'écrire un algorithme**.
- MD5, SHA-1, DES, Triple DES : raisonnables avant d'être cassés.

---

## V. Rien à chiffrer au repos

- En transit, c'est le corps JSON de `POST /reservations`.
- Au repos, c'est sa ligne dans le fichier SQLite, gardé par les droits du système.
- Aucun compte réel, service lié à `127.0.0.1` : le mécanisme serait sans menace.
- Le champ `demandeur` est le seul qui désigne une personne.
<div class="glossaire"><strong>SQLite</strong> : moteur SQL sans serveur : la base est un fichier.</div>

---

## VI. Côté API, aucune catégorie cryptographique

- Les dix intitulés de l'API Security Top 10 2023 traitent autorisation et authentification.
- Ils traitent aussi consommation, configuration et inventaire, jamais le chiffrement.
- Un défaut cryptographique constaté sur une API se lit donc dans A04.

---

## VII. Le code d'une catégorie vaut pour son édition

| Code | Intitulé, édition 2025 |
| --- | --- |
| A02 | Security Misconfiguration |
| A04 | Cryptographic Failures |

- Un commentaire de 2021 disant `# A02 : chiffrement` ne désigne plus la même famille.
- Une décision qui n'est pas datée **ne se révise jamais**.
- Une bibliothèque qui expose encore DES ne le recommande pas.

---

## VIII. Quatre verbes, quatre garanties

| Verbe | Ce qu'il garantit | Ce qu'il ne garantit pas |
| --- | --- | --- |
| Encoder | rien | rien : qui reçoit la chaîne la décode |
| Chiffrer | la confidentialité, tant que la clé reste secrète | l'origine, ni l'intégrité si le mode ne l'authentifie pas |
| Hacher | qu'on ne remonte pas à l'entrée | la solidité de l'entrée : une valeur devinable se retrouve par essais |
| Signer | l'origine et l'intégrité, vérifiées par la clé publique | que le contenu soit sans défaut, ni qu'il soit vrai |

- Symétrique : une seule clé, rapide, employée pour les volumes.
- Asymétrique : une paire, l'une publique, pour échanger une clé et signer.
- Un fichier intact veut un hachage rapide, **un mot de passe veut un hachage lent**.

---

## IX. Une connexion ordinaire les traverse tous

![Le mot de passe est haché à l'inscription, comparé à la connexion, la réponse porte un jeton signé, le tout dans un canal chiffré](assets/deck/m6c08-connexion-quatre-verbes.svg)

- Une seule phrase malheureuse désigne ces quatre opérations.
- Signer ne rend pas un contenu vrai.
- Chaque garantie se traduit par une propriété testable, pas par un nom.

---

## X. L'encodage n'est pas une protection

```python
>>> import base64
>>> base64.b64encode(b"mot-de-passe")
b'bW90LWRlLXBhc3Nl'
```

- Base64 range trois octets dans quatre caractères, sans clé, sans secret.
- Un jeton JWT est signé, **pas chiffré** : le lire n'est pas le falsifier.
- Une chaîne illisible ressemble à une chaîne protégée, et personne ne la vérifie.
<div class="glossaire"><strong>JWT</strong> : JSON Web Token, jeton signé qui porte des revendications, vérifiable sans consulter de base.</div>

---

## XI. Ce que TLS couvre, et où il s'arrête

![La connexion chiffrée s'arrête au mandataire inverse ; derrière, la requête circule en clair jusqu'au serveur puis au disque](assets/deck/m6c08-tls-frontiere.svg)

- Il chiffre le trajet et authentifie le serveur qui termine la connexion.
- Il ne protège ni le disque, ni l'écran, ni la sauvegarde, ni le journal.
- `http://127.0.0.1` n'a pas besoin de TLS : la boucle locale ne traverse aucun réseau.

---

## XII. Le certificat n'est pas un supplément

- Dès que le service quitte la machine, le https devient obligatoire.
- Sans certificat, **rien ne dit que le serveur en face est le bon**.
- Trois vérifications échouent séparément : la chaîne, le nom, la date.
- Un certificat expiré produit l'erreur d'un certificat imité.

---

## XIII. Le contrôle qu'on coupe pour faire taire une erreur

```python
import httpx

async def lire_partenaire(url: str) -> dict:
    async with httpx.AsyncClient(verify=False) as client:  # contrôle du certificat, coupé
        return (await client.get(url)).json()
```

- La correction **n'est pas de couper le contrôle**, mais d'installer le certificat.
- Derrière un mandataire, l'en-tête qui annonce le protocole vient du client.
- Une redirection, un lien absolu ou une comparaison de schéma deviennent faux, sans bruit.

---

## XIV. La clé ne vit pas dans le dépôt

- L'environnement du processus.
- Un coffre de secrets interrogé au démarrage.
- Un fichier hors du dépôt, droits restreints au compte qui lance le service.
- `.env` reste hors du dépôt ; `.env.example` y reste, avec les noms et **aucune valeur**.

---

## XV. Le dépôt garde la mémoire

![La clé retirée au commit suivant reste lisible dans l'historique, par git log -p comme par un clone ou un cache d'intégration](assets/deck/m6c08-cle-historique.svg)

- Réécrire l'historique ne retire rien des copies déjà distribuées.
- `git log -p` rend le commit précédent à qui clone le dépôt.

---

## XVI. Une rotation se prépare avant l'incident

- Deux clés acceptées en même temps, une date de retrait écrite.
- Un chemin de lecture qui sait laquelle a servi.
- Une clé publiée est compromise : **la supprimer ne la révoque pas**.
- Ce qu'elle protégeait est lisible jusqu'à la rotation.

---

## XVII. Le défaut n'est pas l'arithmétique

- Un algorithme publié a été attaqué pendant des années.
- Une fonction composée un mardi après-midi n'a connu qu'un lecteur.
- La question n'est pas est-ce que ça marche, mais quelle garantie, et où.
- Aucun de ces défauts ne casse un test ni ne lève une alerte.

---

## XVIII. ECB : la forme du contenu survit au chiffrement

```python
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

cle, bloc_a, bloc_b = bytes(32), b"A" * 16, b"B" * 16
chiffreur = Cipher(algorithms.AES(cle), modes.ECB()).encryptor()
for bloc in (bloc_a, bloc_b, bloc_a):
    print(chiffreur.update(bloc).hex())

# 7e0e7577ef9c30a6bf0b25e0621e827e
# dea7b525b02ea7032b5f4efd2a53188f
# 7e0e7577ef9c30a6bf0b25e0621e827e
```

- Le premier et le troisième bloc donnent la même sortie : le motif se lit.

<!--
Faire exécuter l'extrait devant le groupe et faire lire les trois sorties à voix haute.
Faire constater que la première et la troisième sont identiques, et demander ce que cela apprend à un observateur qui ne connaît pas la clé.
Insister : le chiffrement est correct, c'est la façon de l'enchaîner qui ne l'est pas.
Piège : conclure qu'AES est en cause, alors que c'est le mode d'opération qui laisse le motif apparaître.
-->

---

## XIX. Chiffrer sans authentifier laisse l'écriture ouverte

- Retourner un bit donne un déchiffré différent, sans aucun signal.
- Un mode authentifié joint une empreinte calculée avec la clé.
- Le déchiffrement échoue alors si un octet a bougé.
- La correction vient d'une bibliothèque : AES-GCM ou ChaCha20-Poly1305.

---

## XX. Clé en dur, sel absent, vecteur réutilisé

| Défaut | Où il se voit | La garantie perdue |
| --- | --- | --- |
| Clé en dur | le code, une fixture de test, une configuration versionnée | la confidentialité, car la clé est publique |
| Sel absent ou constant | le calcul de l'empreinte | l'unicité : deux comptes se ressemblent |
| Vecteur réutilisé | un mode CBC, un IV fixé une fois | l'indépendance : deux messages commencent pareil |

- Le sel n'a pas besoin d'être secret : son rôle est d'être neuf à chaque entrée.
- Sans sel, une table précalculée **couvre tous les comptes d'un coup**.
<div class="glossaire"><strong>fixture</strong> : préparation réutilisable qu'un test reçoit en paramètre ; pytest l'ouvre avant et la libère après.</div>

---

## XXI. Passer à GCM ne suffit pas

- Un nonce réutilisé laisse reconstruire la clé d'authentification sur deux messages.
- Le message forgé passe ensuite : l'intégrité tombe à son tour.
- La valeur qui doit être unique se tire à chaque message, se transmet avec lui.
- Elle ne se range jamais dans une constante du module.

```python
import os
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

cle = AESGCM.generate_key(bit_length=256)
nonce = os.urandom(12)
chiffre = AESGCM(cle).encrypt(nonce, b'{"salle": "A101"}', None)
```

<!--
Faire lire le code en dernier, après les puces : la leçon est dans la ligne qui tire la valeur unique à chaque message.
Demander ce qui se passe si cette valeur devient une constante du module, et faire décrire l'attaque en deux messages.
Faire nommer où l'unicité doit vivre : dans le tirage, pas dans le rangement.
Piège : croire que passer à un mode authentifié corrige tout, alors qu'une valeur réutilisée rend la clé reconstructible.
-->

---

## XXII. Une bibliothèque, pas une recette

- `bcrypt` ou `argon2-cffi` pour un mot de passe, `cryptography` pour le reste.
- Le paramètre de coût se règle une fois, se mesure sur la machine cible.
- Il se documente à côté du code qui l'emploie.

---

## XXIII. Ce qui se confie à un spécialiste

- Le format de stockage, la durée de vie, la rotation d'une clé.
- La migration du déjà chiffré, la compatibilité avec un partenaire.
- Trois chiffres manquent au code : volume, durée, coût d'indisponibilité.
- En revue, on reconnaît un mauvais usage et on refuse de l'écrire.

---

<!-- _class: exercise -->

## XXIV. Exercice du chapitre 08

Énoncé et corrigé : [exercice 13](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/08-cryptographie.md#08-exercices).

- 13\. Classer six extraits en correct, à corriger ou à confier à un spécialiste, avec la raison en une phrase pour chacun.

---

<!-- _class: intercalaire -->
<!-- header: "09 - Consommation de ressources, SSRF, inventaire et API tierces" -->
<!-- _header: "" -->

# 09 - Consommation de ressources, SSRF, inventaire et API tierces




---

## I. Quatre axes, un seul décideur

| Axe | Ce qui n'est pas borné | Ce que cela coûte |
| --- | --- | --- |
| taille | corps accepté, objets rendus, fichier déposé | mémoire et bande passante, sur une requête |
| temps | durée d'une requête, attente d'un appel sortant | un processus immobilisé pendant qu'il attend |
| nombre | requêtes d'un client, opérations d'une requête | la file sature, puis le refus tombe pour tous |
| coût externe | appels à un service facturé à l'unité | une facture, sans aucune panne visible |

La fiche API4:2023 énumère huit limites : ces quatre axes les recouvrent. Le coût externe **ne se voit dans aucune mesure du serveur**.

---

## II. La taille vient du jeu de données, pas de la route

```python
# app/routes/reservations.py, version du labo
@app.get("/salles/{salle_id}/reservations")
def lister_par_salle(salle_id: int, session: Session = Depends(get_session)):
    requete = select(Reservation).where(Reservation.salle_id == salle_id)
    return session.exec(requete).all()
```

- Deux cents réservations pour la salle la plus remplie : la route tient sans effort.
- Elle tient **parce que la base est petite**, pas parce qu'elle serait bornée.
- Une salle à trois mille réservations ne prévient pas avant de rendre la main.

---

## III. Une requête, plusieurs appels

![Une requête cliente comptée une fois à l'entrée, et jusqu'à dix appels sortants qu'aucun compteur ne mesure](assets/deck/m6c09-multiplicateur.svg)

- Une requête déclenche plusieurs appels : vérifier, compter, interroger, journaliser.
- Le compteur de débit compte à l'entrée, **donc il compte des intentions**.
- Six requêtes par minute sous une limite de soixante font soixante appels sortants.

> Un compteur posé à l'entrée compte des intentions ; la ressource se consomme à la sortie.

---

## IV. Compter par quoi

| Clé du compteur | Ce qu'elle protège | Comment elle se contourne |
| --- | --- | --- |
| adresse cliente | un poste ou un réseau qui insiste | un parc d'adresses, ou un proxy qui les fait tourner |
| compte authentifié | un utilisateur identifié | plusieurs comptes, ou une route qui n'exige pas de compte |
| route appelée | une opération coûteuse en particulier | l'éparpillement sur les autres routes du service |

- Aucune des trois **ne suffit seule**, et les combiner ne les additionne pas.
- Derrière un répartiteur de charge, `request.client.host` rend l'adresse du répartiteur.

---

## V. Borner dans l'annotation

```python
LIMITE_MAX = 100


@app.get("/salles/{salle_id}/reservations")
def lister_par_salle(
    salle_id: int,
    limit: int = Query(20, ge=1, le=LIMITE_MAX),
    offset: int = Query(0, ge=0),
    session: Session = Depends(get_session),
):
    requete = (
        select(Reservation)
        .where(Reservation.salle_id == salle_id)
        .order_by(Reservation.id)
        .offset(offset)
        .limit(limit)
    )
    return session.exec(requete).all()
```

<!--
Construire la route devant le groupe, dans l'IDE, sans recopier la diapositive : le formateur tape la signature, l'apprenant voit l'ordre des paramètres.
Faire ouvrir la page de documentation après le premier appel, et y faire lire les bornes que le cadre affiche de lui-même.
Demander ce qui se passerait si le plafond était écrit dans le corps de la fonction plutôt que dans l'annotation.
Piège : la borne porte sur le paramètre reçu, pas sur la valeur par défaut, qui ne refuse rien.
-->

---

## La même route, ligne par ligne

- La valeur par défaut ne refuse rien : **seul le maximum est un contrôle**.
- La borne `le=LIMITE_MAX` est vérifiée avant l'entrée dans la fonction.
- `limit=500` n'atteint donc jamais la requête SQL.

---

## VI. Le décalage se décale tout seul

![Une réservation supprimée entre deux pages : le décalage saute une ligne, le curseur repart de l'identifiant reçu](assets/deck/m6c09-offset-curseur.svg)

- Une insertion ou une suppression entre deux pages décale tout ce qui suit.
- Une ligne est rendue deux fois, ou sautée, sans qu'aucun test ne le voie.
- Le curseur repart du dernier identifiant reçu : il ne glisse pas.

---

## VII. Le curseur exige une clé stable

```python
@app.get("/salles/{salle_id}/reservations")
def lister_par_salle(
    salle_id: int,
    depuis: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=LIMITE_MAX),
    session: Session = Depends(get_session),
):
    requete = (
        select(Reservation)
        .where(Reservation.salle_id == salle_id, Reservation.id > depuis)
        .order_by(Reservation.id)
        .limit(limit)
    )
    return session.exec(requete).all()
```

- La clé d'ordre doit être stable, unique et croissante : l'identifiant l'est.
- Sur une date de début, deux réservations partagent la même valeur.
- L'ordre porte alors sur le couple de la date et de l'identifiant.

<!--
Comparer cette route à celle du décalage, et faire entourer la seule ligne qui a changé, la condition sur l'identifiant.
Demander pourquoi la clé d'ordre doit être unique, et faire trouver le cas où une date de début ne suffit pas.
Faire proposer l'ordre de secours, le couple de la date et de l'identifiant.
Piège : garder un curseur sur une colonne non unique saute ou répète des lignes sans qu'aucun test ne le voie.
-->

---

## VIII. Deux refus, deux auteurs

| Ce qui déborde | Ce que le cadre rend | Ce que le client en fait |
| --- | --- | --- |
| la borne de pagination | 422, corps du cadre, avant la fonction | corrige son propre paramètre |
| le débit de la route | 429, avec l'en-tête `Retry-After` | attend le délai annoncé |

- Le 429 est défini par la RFC 6585, l'en-tête `Retry-After` par la RFC 9110.
- Le corps du refus de débit garde l'enveloppe maison, `{code, message}`.

---

## IX. Le compteur de débit

```python
# app/securite/debit.py, fenêtre fixe d'une minute
FENETRE = 60
MAX_REQUETES = 60
_compteurs: dict[str, tuple[int, float]] = {}


def verifier_debit(client: str) -> None:
    """Compte les requêtes d'un client sur une fenêtre fixe, et refuse au-delà."""
    maintenant = time.monotonic()
    compte, debut = _compteurs.get(client, (0, maintenant))
    if maintenant - debut >= FENETRE:
        compte, debut = 0, maintenant
    compte += 1
    _compteurs[client] = (compte, debut)
    if compte > MAX_REQUETES:
        raise RefusDebit(attente=int(FENETRE - (maintenant - debut)) + 1)
```

- La dépendance s'accroche à la seule route visée : `Depends(verifier_debit)`.
- Le refus remonte par le gestionnaire d'exception, qui garde une seule enveloppe.

<!--
Faire lire le dictionnaire et la fenêtre fixe, puis demander ce qui se passe à la seconde qui suit la remise à zéro.
Faire décrire le pic de requêtes possible à cheval sur deux fenêtres.
Demander où le refus devient une réponse, et faire constater que la route n'en sait rien.
Piège : la fenêtre fixe autorise deux fois le plafond en peu de temps, et le compteur en mémoire meurt au redéploiement.
-->

---

## X. Ce que le compteur en mémoire ne couvre pas

| Le trou | Ce qui se passe |
| --- | --- |
| deux processus | deux compteurs séparés, donc deux fois la limite |
| un redémarrage | le compte repart de zéro, sans que personne ne le sache |
| une fenêtre fixe | deux fois la limite à cheval sur deux fenêtres |

- Un cache réseau partagé corrige les trois, mais ajoute une dépendance non installée.

---

## XI. SSRF : le serveur devient l'instrument

![Le client fournit l'adresse, l'API appelle à sa place, et l'adresse écrite en chiffres atteint les métadonnées de l'instance](assets/deck/m6c09-ssrf.svg)

- Une API qui récupère une adresse fournie par le client sans la valider fait SSRF.
- La requête **ne franchit aucune frontière** : le serveur parle depuis l'intérieur.
- La SSRF visible ramène la réponse ; l'aveugle ne se lit qu'au temps de réponse.
- Le pare-feu ne répond pas : il voit une requête sortante légitime.

---

## XII. La route d'import du labo

```python
# app/routes/import.py, version du labo
@app.post("/salles/import")
def importer_salles(source: str, session: Session = Depends(get_session)):
    contenu = httpx.get(source, follow_redirects=True, timeout=5).content
    return charger_csv(contenu, session)
```

- `follow_redirects=True` **laisse la réponse choisir la destination finale**.
- Sans contrôle sur `source`, la route atteint toute adresse que le serveur joint.
- La liste web de 2025 ne porte pas de SSRF : ce risque se lit en API7.

---

## XIII. Quatre contrôles, dans cet ordre

| Ordre | Contrôle | Ce qu'il refuse |
| --- | --- | --- |
| 1 | schéma | `file` et tout protocole hors `http` et `https` |
| 2 | hôte | une destination absente de la liste fermée |
| 3 | port | un port hors de ceux que le service attend |
| 4 | redirection | une réponse qui renvoie vers un hôte hors liste |

- Chaque contrôle rend le suivant moins utile à contourner.

---

## XIV. La redirection, le contrôle qu'on oublie

![Les quatre contrôles en cascade sur une URL fournie par le client, et les deux sorties : l'appel part, ou rien ne sort](assets/deck/m6c09-liste-blanche.svg)

- Le premier appel est correct : c'est la réponse qui désigne une autre destination.
- Suivre les redirections tout seul revient à **ne vérifier que l'adresse de départ**.
- Chaque saut repasse par la même fonction, et le nombre de sauts est plafonné.

---

## XV. Le port qui n'est pas un nombre

```python
from urllib.parse import urlsplit

parties = urlsplit("https://partenaire.example:abc/salles.csv")
parties.port
# ValueError: Port could not be cast to integer value as 'abc'
```

- `parties.port` lève une erreur sur un port qui n'est pas un nombre.
- Une erreur non traitée rend **un 500 là où le client attend un refus**.

---

## XVI. Ce que le contrôle d'adresse attrape

```python
from ipaddress import ip_address

for texte in ("169.254.169.254", "127.0.0.1", "192.0.2.10"):
    adresse = ip_address(texte)
    print(texte, adresse.is_private, adresse.is_loopback, adresse.is_link_local)
```

| Adresse essayée | `is_private` | `is_loopback` | `is_link_local` |
| --- | --- | --- | --- |
| `169.254.169.254` | vrai | faux | vrai |
| `127.0.0.1` | vrai | vrai | faux |
| `192.0.2.10` | vrai | faux | faux |

- Les plages de documentation sont privées : elles ne servent pas d'exemple public.

---

## XVII. Le rebinding DNS reste ouvert

- Entre la résolution et la connexion, le nom peut changer d'adresse.
- Se connecter à l'adresse validée, ou revérifier au moment de la connexion.
- Une liste qui ne vérifie que des noms **se contourne avec un nom**.
- La résolution est un paramètre : le test pose la réponse, sans réseau.

---

## XVIII. API9 : deux protections qui se cumulent

![La liste d'autorisation dans le code et le segment réseau sortant : deux barrières dont aucune ne remplace l'autre](assets/deck/m6c09-deux-protections.svg)

- La liste est dans le code ; le segment réseau, dans l'infrastructure.
- `169.254.169.254` rend des informations d'identification sans authentification.
- Une liste fermée qui porte sur l'adresse résolue l'écarte ; une interdiction, non.

---

## XIX. L'inventaire est un document daté

| Ce que l'inventaire porte | Pourquoi il évite un défaut |
| --- | --- |
| les hôtes et les versions réellement déployés | une version ancienne qui répond n'est plus maintenue |
| les environnements par version | une recette joignable expose ses données de test |
| les routes retirées du code mais encore servies | le déploiement a gardé l'ancienne image |
| la documentation réellement publiée | une page d'essai décrit les routes qu'on croyait cachées |

- API9 ne se voit sur aucune route du labo : il se prouve par un état.

---

## XX. Ne pas croire une API tierce

| Ce que le tiers annonce | Ce qui peut arriver |
| --- | --- |
| un entier | un texte, ou une chaîne vide |
| dix éléments | deux mille éléments |
| son format documenté | un contenu d'un autre format |

- API10 nomme le déséquilibre : la donnée du tiers est moins validée que celle du client.
- L'attaquant attaque **le service qui intègre, pas le tiers**.
- La réponse brute du tiers ne se relaie jamais : elle nomme des adresses et des versions.

---

## XXI. Quand le tiers ne répond plus

- Un délai d'attente court et explicite, un nombre d'essais borné.
- Une dégradation honnête, jamais une réponse partielle dite complète.
- Un tiers n'est pas dans votre périmètre : on corrige ce qu'on en fait.
- Le labo simule le partenaire localement, au même format.

---

<!-- _class: exercise -->

## XXII. Exercices du chapitre 09

Énoncés et corrigés : [exercices 14 et 15](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/09-risques-api.md#09-exercices).

- 14\. Borner la route de liste : pagination de 1 à 100, débit de 60 par minute, deux refus.
- 15\. La liste d'autorisation de l'import : schéma, hôte, port, redirection, rebinding.

---

<!-- _class: intercalaire -->
<!-- header: "10 - Journalisation, alerting et conditions exceptionnelles" -->
<!-- _header: "" -->

# 10 - Journalisation, alerting et conditions exceptionnelles




---

## I. Quatre événements, et rien de plus

| Événement | Statut rendu | Niveau | Seuil d'alerte |
| --- | --- | --- | --- |
| Échec d'authentification | 401 | `WARNING` | 20 sur un compte en 10 minutes |
| Refus d'autorisation | 403, ou 404 masqué | `WARNING` | 5 sur un compte en 10 minutes |
| Entrée rejetée | 400, 422 | `INFO` | 50 sur une route en 5 minutes |
| Erreur interne | 500 | `ERROR` | 1, avec un destinataire nommé |

- Une ligne d'accès se compte par milliers, **un événement de sécurité doit rester rare**.
- Le niveau décide de ce qu'un filtre laisse passer en production.

---

## II. Le seuil se pose sur un rythme

![Un échec isolé reste sous le seuil, vingt échecs sur le même compte en dix minutes le franchissent et partent au destinataire nommé](assets/deck/m6c10-seuil.svg)

- Un échec isolé est un doigt qui glisse, **vingt sur un compte est une tentative**.
- Une alerte trop bavarde ne rate pas un signal, elle abîme la crédibilité des suivants.

---

## III. Le refus masqué en 404

![La réservation absente et celle d'un autre rendent le même 404 au client, et ne se séparent que dans le journal](assets/deck/m6c10-refus-masque.svg)

- Rendre 404 plutôt que 403 évite de confirmer l'existence de la réservation.
- La réponse ne distingue plus rien : **seul le journal garde la nuance**.

---

## IV. Trois éléments font une alerte

- Un motif qui se reconnaît sans réflexion
- Un seuil toujours posé avec sa fenêtre
- Un destinataire nommé, qui sait quoi faire ensuite
- **Une ligne que personne ne lit** n'est qu'un stockage

> Une alerte sort du périmètre : un compte, un nombre, une route. Jamais la valeur refusée.

---

## V. Deux messages, un même incident

| Ce que le client voit | Ce que le serveur garde |
| --- | --- |
| un code stable et un message court | la cause, la pile, la route, l'acteur |
| `X-Request-ID`, pour signaler l'incident | la même valeur, dans la ligne de journal |
| jamais la valeur refusée | le motif du refus, sans le contenu saisi |

- Les confondre est la cause commune des deux défauts qui suivent.
- Un compteur incrémental laisserait énumérer les requêtes des autres.

---

## VI. Le gestionnaire qui garde la cause

Dans `main.py` :

```python
from fastapi import Request
from fastapi.responses import JSONResponse


@app.exception_handler(Exception)
async def erreur_interne_handler(request: Request, exc: Exception) -> JSONResponse:
    """Rend une enveloppe stable et garde la cause côté serveur."""
    request_id = getattr(request.state, "request_id", "inconnu")
    champs = {"request_id": request_id, "acteur": acteur_courant(request)}
    champs["route"] = f"{request.method} {request.url.path}"
    logger.error("erreur_interne", exc_info=exc, extra=champs)
    contenu = {"code": "erreur_interne", "message": "Une erreur interne est survenue."}
    return JSONResponse(500, contenu, headers={"X-Request-ID": request_id})
```

- La réponse au client ne change plus, **la ligne de journal porte tout**.

<!--
Faire lire le décorateur et demander ce qu'il attrape, puis ce qu'il n'attrape pas.
Insister sur la trace transmise au journal, et sur le fait qu'elle ne part jamais dans la réponse.
Demander d'où vient l'identifiant de requête et ce qui se passe s'il est absent.
Piège : un gestionnaire qui avale l'exception sans la journaliser rend l'incident invisible alors que la réponse est propre.
-->

---

## VII. Ce que le client reçoit, ce que le serveur garde

![Le refus que le cadre sait traduire garde son statut, l'erreur imprévue part au gestionnaire qui rend un 500 stable et écrit la pile au journal](assets/deck/m6c10-gestionnaire.svg)

- Le gestionnaire ne cache pas l'erreur, il la rend visible au bon endroit.
- Il ne reçoit pas les refus déjà traduits, sinon chaque 403 deviendrait un 500.

---

## VIII. La pile tient dans un champ

```python
    except SQLAlchemyError as exc:
        raise ErreurMetier(
            statut=503, code="base_indisponible", message="Le service est indisponible."
        ) from exc
```

- La pile tient dans un champ de la ligne, pas à sa suite : le formateur la garde.
- Sans `from`, on journalise l'exception levée et **on perd celle qui l'a provoquée**.
- Une décision, un écrit : deux entrées pour un incident, deux causes différentes.

---

## IX. Une entrée, un jeu de champs fermé

Dans `app/securite.py` :

```python
import logging

MOTIFS = (
    "identifiants_invalides",
    "role_insuffisant",
    "proprietaire_different",
    "format_invalide",
)
```

- Jeu fermé : horodatage, niveau, evenement, request_id, acteur, route, motif.
- Un motif inventé le jour de l'incident **ne se compte pas, donc ne déclenche rien**.

<!--
Faire lire la liste des motifs et demander combien de temps elle tiendra.
Faire nommer ce qui se passe le jour où quelqu'un écrit un motif de sa façon, et pourquoi un comptage ne le verra pas.
Demander qui décide de la liste, et à quel moment elle se révise.
Piège : une liste ouverte laisse passer un motif inventé qui ne sera jamais alerté, ce qui donne une journalisation complète et aveugle.
-->

---

## X. La fonction qui écrit l'événement

```python
def evenement_securite(
    logger: logging.Logger,
    nom: str,
    *,
    request_id: str,
    acteur: str,
    route: str,
    motif: str | None = None,
) -> None:
    """Écrit un événement de sécurité, avec un motif pris dans une liste fermée."""
    if motif is not None and motif not in MOTIFS:
        raise ValueError(f"motif hors liste : {motif}")
    champs = {"request_id": request_id, "acteur": acteur, "route": route}
    if motif is not None:
        champs["motif"] = motif
    logger.warning(nom, extra=champs)
```

Le motif hors liste lève avant d'écrire : **une entrée refusée ne laisse pas de trace trompeuse**.

<!--
Faire suivre un appel de bout en bout, depuis la route jusqu'à la ligne écrite.
Demander pourquoi la vérification du motif précède l'écriture, et ce qu'une entrée trompeuse coûterait à l'analyse.
Faire remarquer les paramètres nommés obligatoires après l'étoile, qui empêchent un appel par position.
Piège : attraper l'erreur de motif dans un bloc large transforme une faute de code en incident silencieux.
-->

---

## XI. Un refus d'authentification

```json
{
  "horodatage": "2026-12-10T08:19:52+00:00",
  "niveau": "WARNING",
  "evenement": "refus_authentification",
  "request_id": "3f9a1c",
  "acteur": "anonyme",
  "route": "POST /auth/login",
  "motif": "identifiants_invalides"
}
```

- L'acteur est `anonyme` : la ligne **dit qu'un compte a été visé, pas lequel**.

<!--
Faire lire la ligne et demander qui est l'acteur, puis ce que la ligne apprend malgré tout.
Faire constater que le compte visé n'apparaît nulle part, et demander où cette information existe encore.
Annoncer la comparaison avec la ligne de la diapositive suivante.
Piège : ajouter le courriel essayé pour faciliter l'enquête constitue un fichier des tentatives sur des comptes réels.
-->

---

## XII. Le refus d'autorisation, et sa différence

```json
{
  "horodatage": "2026-12-10T08:19:52+00:00",
  "niveau": "WARNING",
  "evenement": "refus_autorisation",
  "request_id": "7c21be",
  "acteur": "u_7",
  "route": "GET /reservations/42",
  "motif": "proprietaire_different"
}
```

- Ici l'appelant est authentifié : la ligne dit qui a demandé l'objet d'un autre.
- Ni l'une ni l'autre ne dit ce qui a été essayé.

<!--
Poser les deux lignes côte à côte et faire entourer la seule différence qui compte : l'acteur.
Demander à quoi sert de distinguer les deux événements pour l'alerte.
Faire dire ce que ni l'une ni l'autre ne contient, et pourquoi c'est voulu.
Piège : fusionner les deux événements empêche de compter séparément les tentatives d'authentification et les atteintes à la propriété.
-->

---

## XIII. Le motif remplace la valeur

| Motif | Ce qu'il établit |
| --- | --- |
| `identifiants_invalides` | le couple présenté ne correspond à aucun compte |
| `role_insuffisant` | le compte existe, son rôle ne couvre pas la fonction appelée |
| `proprietaire_different` | l'objet existe, son propriétaire n'est pas l'appelant |
| `format_invalide` | la valeur ne respecte pas le contrat de la route |

- Le champ le plus informatif est la valeur refusée : **c'est celle qu'on n'écrit pas**.

---

## XIV. Deux façons d'écrire le même incident

```text
refus_autorisation acteur=u_7 route=GET /reservations/42 jeton=<presente> valeur_comparee=<nom du proprietaire>
refus_autorisation acteur=u_7 route=GET /reservations/42 motif=proprietaire_different
```

- La première nomme le propriétaire légitime, donc une donnée personnelle.
- La question posée n'est pas quelle valeur, mais **combien de fois, sur quel compte**.

---

## XV. Ce qu'aucune entrée ne peut garantir

- Une durée de conservation par défaut n'est pas une décision, c'est un oubli.
- Un journal est souvent moins protégé que la base qu'il décrit.
- La règle de non-fuite tient **même quand le fichier fuit**.

---

## XVI. Une capture trop large

```python
# app/routes/reservations.py
@app.get("/salles/{salle_id}/reservations")
def reservations_de_la_salle(salle_id: int, session: SessionDep):
    """Rend les réservations d'une salle."""
    try:
        salle = session.get(Salle, salle_id)
        return list(session.exec(
            select(Reservation).where(Reservation.salle_id == salle.id)
        ))
    except Exception:
        return {"code": "erreur_interne", "message": "Une erreur est survenue."}
```

- L'intention est défendable : **ne jamais rendre une erreur brute au client**.

<!--
Faire lire la fonction et demander ce qu'elle attrape exactement, puis ce qui reste à la trace.
Faire constater que l'intention est bonne et que le résultat est pire que l'absence de traitement.
Demander quel statut le client reçoit, et ce qu'un analyseur en fait.
Piège : croire qu'attraper tout protège la route, alors que cela affirme qu'elle n'a pas de panne imprévue et jette la seule trace disponible.
-->

---

## XVII. Trois conséquences, dans cet ordre

- La réponse : statut 200, corps d'erreur, un client qui casse dans son analyseur.
- La trace : plus d'exception, plus de ligne de journal, plus d'alerte.
- La cause : sans `as` ni remontée, la pile est jetée où elle était disponible.

---

## XVIII. Ce qu'on attrape, et ce qui remonte

- On n'attrape que ce qu'on sait nommer : erreur métier, validation, absence.
- Le reste remonte au gestionnaire global, avec son contexte intact.
- Un `except Exception` autour d'une route affirme qu'elle n'a pas de panne imprévue.

---

## XIX. Une trace recopiée au client

```python
    except Exception as exc:
        return JSONResponse(
            status_code=500,
            content={"code": "erreur_interne", "message": str(exc)},
        )
```

- `str(exc)` **fuit un jour sur dix** : requête SQL, nom d'objet interne.

---

## XX. Ce qu'une pile donne à lire

- Des chemins absolus, avec un nom de personne et une organisation.
- Les versions exactes des bibliothèques, rapprochables des avis publiés.
- La requête envoyée à la base, avec le modèle et parfois une valeur.
- Des routes et des noms internes absents de tout inventaire publié.

---

## XXI. Les deux réponses, pour le même incident

```text
HTTP/1.1 500 Internal Server Error
{"detail": "Traceback (most recent call last):\n  File \"/srv/app/routes/reservations.py\", line 41..."}

HTTP/1.1 500 Internal Server Error
X-Request-ID: b04d5e
{"code": "erreur_interne", "message": "Une erreur interne est survenue."}
```

- Le second corps ne perd rien d'utile : le client peut seulement signaler.
- Le premier donne un vocabulaire : l'appel suivant nomme routes, tables, versions.

<!--
Faire comparer les deux réponses ligne à ligne, et demander laquelle laisse le client signaler l'incident.
Faire l'inventaire de ce que la première nomme, et pourquoi c'est une invitation.
Demander ce qui, côté serveur, porte la même information et lui survit.
Piège : masquer la trace dans la réponse ne la supprime pas, elle doit être écrite au journal avec son identifiant de requête.
-->

---

## XXII. Le mode debug est un réglage

- Hors poste de développement, il publie la page, les variables, un interpréteur.
- Ce n'est pas une ligne de code à corriger, c'est une configuration à fermer.

---

## XXIII. Provoquer le cas, et le retrouver

| Requête | Statut | Événement | Ce qui doit manquer |
| --- | --- | --- | --- |
| connexion, mot de passe faux | 401 | refus_authentification | le mot de passe, le compte saisi |
| réservation de u_9 avec le jeton de u_7 | 404 | refus_autorisation | le nom du demandeur, le jeton |
| salle supprimée entre-temps | 500 | erreur_interne | la pile dans la réponse |

- On cherche `X-Request-ID` dans le journal, jamais l'heure approximative de l'essai.

---

## XXIV. L'essai, et l'identifiant à recopier

```bash
curl -i -X POST http://127.0.0.1:8000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"utilisateur": "u_7", "mot_de_passe": "faux"}'
```

- `-i` affiche les en-têtes : l'identifiant de corrélation est la valeur à recopier.

---

## XXV. Quatre contrôles par ligne

- L'identifiant de la réponse est celui de la ligne.
- Le motif appartient à la liste fermée.
- La pile est là pour l'erreur interne, absente pour les deux refus.
- Aucune valeur essayée n'y figure : celui-là demande de chercher.

---

## XXVI. Le seuil se vérifie en le dépassant

- Une règle à cinq refus en dix minutes se teste avec six requêtes.
- Une règle jamais franchie est une ligne de configuration, pas une alerte.
- L'échec d'authentification s'écrit dans la dépendance, avant la route.
- Chaque événement se journalise là où la décision est prise.

---

## XXVII. Ce que le module précédent a déjà posé

| Déjà en place | Ce que ce chapitre ajoute |
| --- | --- |
| le middleware qui mesure chaque requête | rien, il tire déjà l'identifiant |
| le formateur JSON et son jeu de champs | un champ `motif`, et la pile quand il y en a une |
| la propagation de l'identifiant | son retour au client dans `X-Request-ID` |
| la liste des champs autorisés | la liste fermée des motifs |
| une ligne d'accès par requête | un événement nommé pour les quatre cas |

- Rien n'est à refaire : deux formats font deux endroits où chercher un incident.

---

## XXVIII. Deux lignes par requête refusée

![Une requête refusée laisse une ligne d'accès et une ligne de sécurité ; la même ligne écrite deux fois double le compteur et fait partir un seuil de cinq à trois requêtes](assets/deck/m6c10-deux-lignes.svg)

- Une ligne d'accès, une ligne de sécurité : le compteur des seuils reste juste.
- Une ligne écrite deux fois **rend faux tous les seuils** du chapitre.
- Relire dix lignes au hasard : si le récit manque, la ligne est incomplète.

---

<!-- _class: exercise -->

## XXIX. Exercice du chapitre 10

Énoncé et corrigé : [exercice 16](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/10-journalisation-exceptions.md#10-exercices).

- 16\. Journaliser un refus sans fuite : l'événement, ses champs, ce qui n'y figure pas.

---

## XXX. Le TP-04, en six familles

- Point de départ : le socle tagué `tp-03`, contrat inchangé.
- Six défauts ouverts l'un après l'autre, un par famille.
- Une preuve par famille : requête et réponse, extrait de journal, test rouge puis vert.
- Le dépôt se relit sans vous demander comment.

Énoncé : [TP-04, remettre en sécurité une API vulnérable](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/11-TP-04-api-vulnerable.md)

---

## XXXI. Les six familles du TP-04

- Contrôle d'accès objet et propriétés exposées.
- Injection et stockage des mots de passe.
- Erreur interne rendue au client, donnée personnelle au journal.
- Chaque correctif vient avec sa limite écrite.


---

<!-- _class: lead -->
<!-- _header: "" -->

# Ce qu'on emporte

- Une catégorie se cite avec son édition, et un rang n'est pas une gravité.
- Une autorisation se vérifie sur l'objet, dans la requête, jamais dans l'interface.
- Une valeur ne devient pas de la syntaxe : elle se lie, elle ne s'échappe pas mieux.
- Un mot de passe se hache lentement et salé ; une erreur se dit au client et se garde au serveur.
- La suite du parcours : Sécurité logicielle avec Python.
