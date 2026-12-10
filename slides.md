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
header: "Module 6 - OWASP pour les applications web et les API"
footer: "![height:20px](assets/Logo-diginamic-color-blk.png)"
---

<!-- _class: lead -->
<!-- _header: "" -->
<!-- _paginate: false -->

# OWASP pour les applications web et les API

## Module 6 - Diagnostiquer puis corriger une application vulnérable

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
<!-- header: "Module 6 · 01 - OWASP, ses référentiels et leur impact" -->
<!-- _header: "" -->

# 01 - OWASP, ses référentiels et leur impact

## Une fondation qui publie, pas un label qui certifie

- Une fondation, pas un label
- Quatre documents, quatre usages
- Comment naît une catégorie
- Le coût, et les limites du référentiel

Exercices 1 et 2.

---

## Ce qu'OWASP publie, et sous quelle licence

- Une communauté ouverte, une fondation à but non lucratif, presque toutes les personnes bénévoles : des outils, des standards, de la recherche, des livres, des fiches pratiques, des conférences.
- Aucune affiliation à une entreprise de technologie : c'est la condition d'une information non biaisée.
- Le Top 10 2025 paraît sous Creative Commons Attribution - Partage dans les mêmes conditions, version 4.0.
- Citer correctement, c'est nommer trois choses : le document, son millésime, son adresse.
- La licence qui compte est celle écrite dans le document cité : un document sans mention de licence n'est pas un document libre.

---

## Ce qu'OWASP ne délivre pas

- OWASP ne réalise aucun audit, ne délivre aucun certificat et n'atteste aucune conformité.
- Ce n'est pas une lacune, c'est sa nature : la fondation publie des exigences et des méthodes, elle ne produit pas de verdict sur un système donné.
- L'ASVS 5.0.0 l'écrit lui-même : toute attestation, marque de confiance ou certification se réclamant de la conformité ASVS n'est pas approuvée par OWASP.
- Un prestataire qui annonce une certification OWASP se trompe ou vous trompe ; ce qui peut exister est un audit mené par un tiers, contre un niveau d'exigences, et dont le rapport se lit.
- Référentiel recouvre quatre objets : une liste de sensibilisation, un standard d'exigences, une méthode de test, un outil. Seul le second se prête à une conformité, et il faut encore dire contre quel niveau.

---

## Deux listes, deux millésimes, deux publics

- L'OWASP Top 10 2025 couvre les applications web, l'API Security Top 10 2023 couvre les API : dix entrées chacune, deux objets différents.
- Les deux sont des documents de sensibilisation : ils nomment des familles et donnent un vocabulaire commun.
- Ce qu'on en fait : ouvrir une revue, cadrer une discussion, choisir des sujets de sensibilisation.
- Ce qu'on n'en fait pas : une liste de courses à cocher, un plan de test, une preuve de conformité.
- La liste web s'adresse aux développeurs d'interfaces et de services, la liste API à ceux qui exposent un contrat d'échange ; et un code cité sans son année ne veut rien dire.

---

## Un référentiel par question

| Document | Question à laquelle il répond | Forme |
| --- | --- | --- |
| ASVS | quelles exigences satisfaire, et comment les vérifier | exigences numérotées, 5.0.0 |
| Cheat Sheet Series | comment faire, concrètement, sur un sujet | fiches courtes, sans version unique |
| WSTG | comment tester, et dans quel ordre | guide de test, 4.2 |
| Dependency-Check | quelles dépendances portent une vulnérabilité connue | outil d'analyse de composition |

- Les deux Top 10 répondent à une cinquième question, sensibiliser : ils nomment des familles, ils ne disent pas quoi vérifier.
- L'ordre d'usage ne s'inverse pas : les exigences, la recette, le test, puis les dépendances.
- OWASP ne délivre ni audit, ni certificat, ni conformité : l'ASVS écrit lui-même qu'une certification n'est pas approuvée par le projet.

---

## Comment naît une catégorie

- Huitième édition : des organisations participantes versent des résultats de test, la communauté répond à une enquête, l'équipe du projet agrège et classe dix familles.
- Une famille regroupe des faiblesses désignées par leur identifiant CWE : quarante pour A01, seize pour A02, cinq pour A03, trente-deux pour A04, trente-huit pour A05.
- 3,73 % des applications testées portaient au moins une faiblesse de A01, 3,00 % une faiblesse de A02.
- Ces chiffres sont la part d'un échantillon déclaratif : ni une probabilité pour votre application, ni une fréquence d'attaque.
- Les contributeurs ne sont pas un tirage au sort, et ce qui n'est pas testé ne remonte pas : A09 est structurellement absente des données, faute d'outil qui la mesure.

---

## Le rang n'est pas la gravité

- A03 Software Supply Chain Failures a le moins d'occurrences de l'échantillon 2025, et arrive troisième : le rang mêle fréquence, exploitabilité attendue et vote de la communauté.
- 3,73 % des applications testées portaient une faiblesse de A01 : une part d'échantillon déclaratif, ni une probabilité pour votre application, ni une fréquence d'attaque.
- Un code change de sens d'une édition à l'autre : A03 valait Injection en 2021. Citer un code sans son édition, c'est citer deux choses.
- Votre application n'est pas dans l'échantillon : le rang ouvre une discussion, il ne la classe pas.

---

## Quatre coûts, dont un qui ne se répare pas

| Coût | Ce qui est perdu | Réparation |
| --- | --- | --- |
| données | des informations qui ne redeviennent jamais privées | jamais ; au mieux des mesures pour les personnes touchées |
| service | la disponibilité pendant la remise en état | par la restauration, et le temps passé hors ligne |
| confiance | la réputation, une part de la clientèle | lentement, par la preuve et la durée |
| obligations | de l'argent, parfois une responsabilité personnelle | par le paiement, la notification, la mise en conformité |

- Une injection n'est pas un coût, c'est une cause : le coût, c'est la donnée exposée, le service arrêté, le client parti, l'amende reçue.
- Equifax 2017 : environ cent quarante-sept millions de personnes, un règlement d'au moins 575 millions de dollars.
- MOVEit 2023 : CVE-2023-34362, injection SQL exploitée à partir du 27 mai 2023, chez les clients de l'éditeur.
- Uber 2016 : une clé d'accès publiée sur un site de partage de code, plus de vingt-cinq millions de noms et d'adresses électroniques ; ce qui alourdit le règlement n'est pas la faille, c'est le silence qui l'a suivie.

---

## Ce qu'un Top 10 ne remplace pas

- Un Top 10 ne remplace pas un audit : dix familles décrivent des défauts possibles, elles ne disent ni lesquels sont dans votre code, ni combien, ni depuis quand. Une liste énumère, un audit constate.
- Il ne remplace pas non plus une couverture : restent dehors la logique métier de l'application, l'organisation et ses règles internes, la chaîne humaine, et l'état réel du système.
- Ce qu'il fait bien : donner un nom, rendre une conversation possible, éviter de réinventer une taxonomie. Aucun des trois n'est une preuve de sécurité.
- Il ne dit pas par quoi commencer : nous suivons l'OWASP Top 10 décrit une intention, ce qui se vérifie est un inventaire, une exigence écrite, un test qui échoue quand la protection tombe.

---

<!-- _class: exercise -->

## Exercices du chapitre 01

Énoncés et corrigés : [exercices 1 et 2](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/01-owasp-et-impact.md#01-exercices).

- 1\. Relier un incident à deux catégories et à une mesure de prévention vérifiable.
- 2\. Choisir le référentiel : des demandes réelles, le document qui y répond, et ce qui ne relève d'aucun.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 02 - Lire l'OWASP Top 10 2025 et l'API Security Top 10 2023" -->
<!-- _header: "" -->

# 02 - Lire l'OWASP Top 10 2025 et l'API Security Top 10 2023

## Deux listes, deux millésimes, une seule question : que teste-t-on

- Les dix catégories de 2025
- Les dix catégories API de 2023
- Correspondances et différences
- De la catégorie à une propriété vérifiable

Exercices 3 et 4.

---

## Les dix catégories de 2025

| Code | Intitulé |
| --- | --- |
| A01 | Broken Access Control |
| A02 | Security Misconfiguration |
| A03 | Software Supply Chain Failures |
| A04 | Cryptographic Failures |
| A05 | Injection |
| A06 | Insecure Design |
| A07 | Authentication Failures |
| A08 | Software or Data Integrity Failures |
| A09 | Security Logging and Alerting Failures |
| A10 | Mishandling of Exceptional Conditions |

---

## Chaque famille web, son mécanisme et sa contre-mesure

| Code | Ce que la famille recouvre | La contre-mesure |
| --- | --- | --- |
| A01 | une fonction, ou l'objet d'un autre, atteint sans contrôle | condition dans la requête, refus par défaut, 403 pour une fonction, 404 pour un objet |
| A02 | un réglage par défaut resté ouvert : docs, debug, CORS, compte de démonstration | trois adresses fermées hors démonstration, et un test qui affirme une absence |
| A03 | une dépendance directe, transitive ou non figée entre dans l'arbre | fichier de verrouillage, empreintes, inventaire audité et rejoué |
| A04 | une donnée sensible en clair, ou sous un mauvais usage | TLS, hachage lent et salé, mode authentifié, clé hors du dépôt |
| A05 | une valeur de l'appelant devient de la syntaxe | requête paramétrée, liste fermée pour les noms, chemin résolu |
| A06 | une règle métier qui n'a jamais été écrite | modèle de menace, scénario d'abus, exigence avec seuil et comportement |
| A07 | une réponse qui distingue les cas, un mot de passe faible, aucune limite | 401 unique, hachage lent, compteur par compte, jeton vérifié |
| A08 | un artefact ou une donnée reçu, tenu pour valide sans vérification | empreinte, signature, schéma d'entrée qui borne la désérialisation |
| A09 | l'incident ne laisse pas de ligne, ou la ligne ne déclenche rien | quatre événements, seuil avec fenêtre, destinataire nommé |
| A10 | une capture trop large, ou une trace rendue au client | enveloppe stable, X-Request-ID, cause gardée côté serveur |

---

## Ce que le classement mesure

- Le rang n'est pas une note de gravité : c'est un indice composite qui mêle prévalence observée, exploitabilité et impact moyens des CVE associés, et rattrapage par enquête.
- L'échantillon compte 589 faiblesses élémentaires, plafonnées à quarante par catégorie, pour que la plus grosse ne prenne pas toute la place.
- A04 est cité dans 3,80 % des applications testées et n'arrive que quatrième ; A03 a le moins d'occurrences et arrive troisième.
- A09 est structurellement absente des données de test, faute d'outil qui la mesure : une catégorie peut manquer au classement sans manquer au terrain.
- Un rang ouvre une discussion, il ne la clôt pas.

---

## Pourquoi une seconde liste

- L'API Security Top 10 est un projet distinct, deuxième édition après celle de 2019, et aucun des deux projets ne remplace l'autre.
- La liste web classe des familles de faiblesses ; la liste API classe des niveaux d'autorisation, trois exactement : l'objet, la propriété, la fonction.
- C'est ce découpage qui rend A01 illisible seul côté API : une case web, trois cases API, donc trois correctifs différents.
- L'ordre d'une liste n'est pas une priorité : la troisième entrée n'est pas le troisième chantier.

---

## Les dix catégories API de 2023

| Code | Intitulé |
| --- | --- |
| API1 | Broken Object Level Authorization |
| API2 | Broken Authentication |
| API3 | Broken Object Property Level Authorization |
| API4 | Unrestricted Resource Consumption |
| API5 | Broken Function Level Authorization |
| API6 | Unrestricted Access to Sensitive Business Flows |
| API7 | Server Side Request Forgery |
| API8 | Security Misconfiguration |
| API9 | Improper Inventory Management |
| API10 | Unsafe Consumption of APIs |

---

## Chaque famille API, son mécanisme et sa contre-mesure

| Code | Ce que la famille recouvre | La contre-mesure |
| --- | --- | --- |
| API1 | la route vérifie l'existence, pas le propriétaire | condition demandeur == appelant dans la requête, 404 |
| API2 | un mécanisme d'authentification contournable | hachage lent, 401 unique, compteur de tentatives, jeton vérifié |
| API3 | un champ de trop sort, ou un champ réservé entre | response_model nommé, schéma d'entrée dédié, extra="forbid" |
| API4 | taille, temps, nombre ou coût externe non bornés | le=LIMITE_MAX, curseur, 429 avec Retry-After, délai sortant borné |
| API5 | une fonction d'administration atteinte par un compte ordinaire | exige_role, refus par défaut, inventaire des routes d'écriture |
| API6 | un flux légitime à l'unité, nuisible en volume | plafond, délai, preuve de présence, traçabilité alertée |
| API7 | l'API récupère une URL fournie par le client, depuis l'intérieur | schéma, hôte, port, redirection, résolution refusée, réseau isolé |
| API8 | même famille que A02, côté API | les mêmes réglages, et le même test |
| API9 | une version ou un environnement exposé hors de tout inventaire | inventaire daté : hôtes, versions, environnements, routes retirées |
| API10 | la réponse d'un tiers est crue comme une entrée sûre | validation de la réponse, délais et essais bornés, dégradation honnête |

---

## Où les listes se recouvrent

![h:220](assets/owasp-deux-referentiels.svg)

- A01 couvre ce que la liste API sépare en trois cases : l'objet, la propriété, la fonction.
- A05 Injection n'a plus de répondant API depuis 2023 ; SSRF a rejoint A01 et se lit en API7.
- Quatre catégories API n'ont aucun répondant web : API4, API6, API9, API10.

---

## Un code change de sens d'une édition à l'autre

| Code | Sens en 2021 | Sens en 2025 |
| --- | --- | --- |
| A02 | Cryptographic Failures | Security Misconfiguration |
| A03 | Injection | Software Supply Chain Failures |
| A04 | Insecure Design | Cryptographic Failures |
| A05 | Security Misconfiguration | Injection |
| A06 | Vulnerable and Outdated Components | Insecure Design |
| A10 | SSRF | Mishandling of Exceptional Conditions |

- A01 est le seul code qui garde son sujet d'une édition à l'autre.
- A07, A08 et A09 changent d'intitulé sans changer de fond ; A08 passe de and à or, A09 de monitoring à alerting.
- SSRF, autonome en 2021, rejoint A01 en 2025, et se lit côté API en API7.
- Un commentaire de code qui cite A02 pour parler de chiffrement date de 2021 et désigne aujourd'hui autre chose.

---

## Quatre catégories API sans répondant web

- API4 Consommation non bornée : la taille de page est un paramètre du client, et rien ne borne le nombre de pages qu'il demande.
- API6 Accès non borné aux flux métier : un client automatisé devant un formulaire pensé pour un humain.
- API9 Gestion d'inventaire : routes plus nombreuses, versions parallèles, environnements oubliés.
- API10 Consommation non sûre d'API tierces : la réponse d'un tiers est traitée avec moins de méfiance qu'une entrée d'utilisateur.
- Le mouvement inverse existe aussi : A05 Injection n'a plus de répondant côté API depuis 2023, la liste API ne couvre pas les injections.

---

## Une propriété qui peut échouer

- Une propriété nomme trois choses : la route concernée, l'état de l'entrée, ce qu'on observe en sortie.
- Elle doit pouvoir être contredite par une seule requête : GET /reservations/{id} rend 404 à un non-demandeur, et 200 à son propriétaire.
- L'éprouver demande deux comptes, une ressource et un modèle de qui peut voir quoi : sans cela, le 404 ne prouve rien.
- Le contrat d'erreur s'éprouve de la même façon : enveloppe {code, message}, avec salle_indisponible, capacite_depassee, annulation_tardive.
- Une propriété qu'aucune requête ne peut contredire n'est pas une propriété, c'est un commentaire.

---

## Ce qu'un scan ne voit pas

- Il voit : un en-tête absent ou permissif, une dépendance connue comme vulnérable, une documentation interactive restée ouverte, une politique d'origine trop large, une requête assemblée par interpolation.
- Il ne voit pas l'absence d'un contrôle sur un objet : distinguer un 404 d'un 200 fautif suppose deux comptes et un modèle de droits. Un scanner peut le faire quand on le lui configure, il ne l'invente jamais.
- Il ne voit pas qu'un champ de trop sort d'un corps de réponse par ailleurs correct.
- Il ne voit pas qu'une règle métier manque, ni qu'un refus n'a laissé aucune trace dans le journal.
- C'est une répartition du travail, pas un classement des outils : ce que l'outil trouve se surveille en pipeline, ce qu'il ne trouve pas se prouve par un test écrit à la main.

---

## Six familles en atelier

| Catégories | Chapitre qui les travaille |
| --- | --- |
| A01, API1, API3, API5, API7 | 03 Contrôle d'accès |
| A05 | 04 Injections |
| A07, API2 | 06 Authentification défaillante |
| A02, API8, A03, A08 | 07 Configuration, chaîne et intégrité |
| API4 | 09 Ressources, SSRF, inventaire |
| A09, A10 | 10 Journalisation et conditions exceptionnelles |

- Six chapitres portent un atelier, et ils couvrent quinze catégories sur vingt.
- En atelier, le défaut est reproduit sur le labo, corrigé, puis prouvé par un test qui échouait avant.
- En repère, la catégorie est lue et située, sans correction : elle demande une décision de conception, un inventaire ou un mécanisme hors module.
- La colonne des contreparties se lit dans les deux sens : A01 renvoie à quatre codes API, et chacun renvoie à A01. La case web est plus large, jamais l'inverse.

---

## Cinq repères, et leur renvoi

- A04 Défaillances cryptographiques se travaille au chapitre 08, en classification d'usages : choisir un algorithme, un mode ou une bibliothèque se décide avec un spécialiste.
- A06 Conception non sécurisée et API6 Accès non borné aux flux métier se lisent au chapitre 05 : les deux portent sur une exigence absente, et aucun correctif local ne les ferme.
- API9 Gestion d'inventaire et API10 Consommation non sûre d'API tierces se situent au chapitre 09 : un état des versions et des hôtes, une validation de ce qui vient d'ailleurs.
- Aucune des deux dernières ne se voit sur une route du labo : la moitié des vingt catégories ne porte pas sur une route.
- Une catégorie non corrigée n'est pas une catégorie ignorée.

---

<!-- _class: exercise -->

## Exercices du chapitre 02

Énoncés et corrigés : [exercices 3 et 4](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/02-lire-les-top-10.md#02-exercices).

- 3\. Remplir la carte : pour chaque catégorie, la route du labo concernée et la propriété visée.
- 4\. Croiser quatre catégories sur un cas : ce que chaque lecture ajoute au même défaut.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 03 - Contrôle d'accès défaillant" -->
<!-- _header: "" -->

# 03 - Contrôle d'accès défaillant

## La route répond : à qui, et sur quel objet

- Deux questions, deux mécanismes
- La fonction sans droit
- L'objet d'un autre
- Ce qui sort et ce qui entre

Exercices 5 et 6.

---

## Authentifier n'autorise rien

![h:220](assets/controle-acces-quatre-portes.svg)

- Un jeton valide dit qui appelle ; il ne dit pas ce que l'appelant peut faire.
- Quatre décisions se succèdent : le jeton, le rôle, le propriétaire, le champ. Chacune a son code de refus.
- Une route masquée dans l'interface reste une route ouverte : le client ne garantit rien.
- Refuser par défaut : une route oubliée dans une liste d'autorisations reste fermée.

---

## Le contrôle déplacé dans l'interface

- Masquer un bouton, filtrer une liste côté client, taire la documentation : la route reste, l'adresse reste, et n'importe quel client HTTP peut l'appeler.
- Le jeu du labo : trois comptes, six réservations, deux par compte, et la réservation 4 appartient à bilal.
- GET /reservations/4 avec le jeton d'anna rend 200, et le corps porte "demandeur": "bilal".
- Quatre placements possibles, un seul vaut : une dépendance de la route, côté serveur, pour tous les appelants.
- Un contrôle que le serveur n'exécute pas au moment de l'appel n'existe pas.

---

## Un rôle déclaré n'est pas un droit

- Le jeton d'anna porte "role": "apprenant" ; aucune route ne lit ce champ, et POST /salles rend 201.
- Un rôle porté par un jeton est une déclaration d'identité, pas une permission : il se confronte à une règle serveur à chaque appel.
- exige_role(*roles) rend une dépendance, posée sur la route d'écriture : dependencies=[Depends(exige_role("gestionnaire"))].
- Le refus est un 403 porteur de son propre code, acces_refuse : les trois codes métier du socle ne couvrent pas un refus d'autorisation.
- Une dépendance le fait une fois pour toutes les routes qui l'emploient, et le contrat d'erreur ne change pas de forme.

---

## Refuser par défaut

- Une liste d'interdictions laisse passer l'imprévu : une route est fermée tant que quelqu'un n'a pas écrit qu'elle est ouverte.
- Deux dispositifs se complètent : l'exigence portée par le routeur, pour qu'une route ajoutée hérite du contrôle, et un test qui échoue dès qu'une écriture apparaît sans déclaration.
- ECRITURES_DECLAREES = {("POST", "/salles"), ("POST", "/reservations"), ("DELETE", "/reservations/{reservation_id}")}.
- test_toute_route_decriture_est_declaree parcourt app.routes sur POST, PUT, PATCH et DELETE, puis compare l'ensemble constaté à l'ensemble déclaré.
- Ce test ne prouve pas qu'une route est protégée : il prouve qu'aucune n'a été ajoutée en silence.

---

## L'objet d'un autre

```python
# version du labo : l'existence est vérifiée, le droit ne l'est pas
requete = select(Reservation).where(Reservation.id == reservation_id)
return session.exec(requete).first()
```

- L'identifiant change dans le chemin, et la ressource suit : le contrôle porte sur la ligne lue ou écrite.
- Vérifier que l'objet existe ne dit pas que l'appelant y a droit.
- Le correctif se place dans la requête, pas après elle : il ne peut plus être oublié entre le chargement et l'usage.
- 401 aucune identité, 403 fonction interdite, 404 objet d'autrui : la convention du labo, écrite une fois, fixée par les tests.

---

## Le schéma de sortie comme contrôle

```python
class PlageOccupee(BaseModel):
    debut: datetime
    fin: datetime
    effectif: int


class ReservationLue(PlageOccupee):
    id: int
    salle_id: int
    demandeur: str
```

- Sans `response_model`, la réponse suit la table entière, y compris les colonnes ajoutées la semaine prochaine.
- Deux schémas pour une table sont deux contrats : ce qui entre, ce qui sort.
- Le schéma d'entrée ne reprend pas le modèle de table : `demandeur` vient du jeton, pas du corps de la requête.

---

## 403 ou 404 : choisir, et s'y tenir

| Code | Signification | Quand il s'emploie |
| --- | --- | --- |
| 401 | aucune identité valable présentée | jeton absent, expiré ou invalide |
| 403 | l'identité est connue, le droit manque | fonction réservée à un rôle |
| 404 | la ressource n'existe pas pour cet appelant | objet d'autrui, ou identifiant inconnu |

- La convention du labo est la plus stricte : 403 pour une fonction interdite, 404 pour un objet d'autrui.
- Une fonction interdite est publique dans la documentation : masquer son existence n'apprend rien à personne.
- Un objet d'autrui n'a aucune raison d'être signalé comme existant : un 403 confirmerait que l'identifiant essayé correspond à une vraie réservation.
- Ce qui est faux n'est pas le choix, c'est l'incohérence : une route qui rend 403 ici et 404 là rétablit par sa variété l'information qu'elle voulait taire.
- La décision se prend une fois, s'écrit dans la documentation du dépôt, et les tests la fixent.

---

## L'écriture de masse

- Prendre le modèle de table comme schéma d'entrée, c'est laisser le client choisir les colonnes qu'il remplit, y compris celles qui viennent de son identité.
- Avec ce schéma, un appelant crée une réservation au nom d'un autre, et le jeu de données ne dit plus qui a fait quoi.
- Le schéma d'entrée ne reprend que ce que le client a le droit de fournir : salle_id, debut, fin, effectif.
- Le champ demandeur n'appartient pas au schéma, et la route l'écrit depuis le jeton : demandeur=appelant.identifiant.
- extra="forbid" n'est pas le correctif : il transforme en refus explicite un champ inconnu que Pydantic ignorerait sinon. Le correctif est que le champ n'appartienne pas au schéma.
- Deux schémas pour une même table ne sont pas une duplication : ce sont deux contrats, l'un pour ce qui entre, l'autre pour ce qui sort.

---

## Corriger, puis prouver

- Un correctif d'autorisation recopié à cinq endroits est un correctif qui manquera au sixième : le contrôle se ramène à un seul endroit, puis on écrit la preuve qui le tient.
- La dépendance porte les deux contrôles à la fois, le rôle puis la propriété de la ligne : les routes qui touchent une réservation la déclarent et n'y pensent plus.
- reservation_de_l_appelant(reservation_id, session, appelant) rend la réservation, ou refuse en 404 selon la convention du projet.
- Le test s'écrit avant le correctif, et il échoue : il appelle l'objet d'un autre compte et attend 200 sur la version fautive.
- Il passe après le correctif, et il nomme la propriété, pas l'implémentation : la route rend 404 pour un non-demandeur, 200 pour le propriétaire.
- La preuve se rejoue à chaque exécution : c'est elle qui empêche la condition de disparaître au premier remaniement.

---

<!-- _class: exercise -->

## Exercices du chapitre 03

Énoncés et corrigés : [exercices 5 et 6](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/03-controle-acces.md#03-exercices).

- 5\. Placer le contrôle au bon endroit : trois routes et le contrôle qu'elles appliquent aujourd'hui ; dire où il doit se trouver.
- 6\. Écrire la dépendance de propriété dans sa variante qui rend 403, et la comparer au 404 de la section V.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 04 - Injections" -->
<!-- _header: "" -->

# 04 - Injections

## La valeur qui cesse d'être une valeur

- Une entrée qui devient du code
- La concaténation
- La requête paramétrée
- L'injection hors de la base

Exercices 7 et 8.

---

## Une entrée qui devient du code

![h:220](assets/injection-sequence.svg)

- Ce qui décide, c'est la couche qui reçoit le texte : SQL, commande système, chemin de fichier, gabarit.
- Quatre familles, un principe : une valeur interprétée passe du côté de la syntaxe.
- Échapper traite un caractère ; sortir la valeur du texte traite la cause.

---

## La concaténation

```python
requete = f"SELECT id, nom, capacite FROM salle WHERE nom LIKE '%{q}%'"
lignes = session.execute(text(requete)).mappings().all()
```

```sql
SELECT id, nom, capacite FROM salle WHERE nom LIKE '%x%' OR '1'='1%'
```

- La route fonctionne : les tests écrits sur des noms ordinaires passent.
- La trace qui prouve le défaut est la requête reçue par le pilote, pas l'écran.
- Les deux versions rendent la même réponse, champ pour champ : c'est ce qui rend le défaut invisible à un test de forme.
- Échapper les guillemets laisse ouverts le nombre sans guillemet, l'identifiant de colonne, le commentaire et la fin de chaîne.

---

## La requête paramétrée

```python
requete = text("SELECT id, nom, capacite FROM salle WHERE nom LIKE :motif")
lignes = session.execute(requete, {"motif": f"%{q}%"}).mappings().all()
```

- Le texte part d'un côté, les valeurs de l'autre : au moment où le plan est construit, rien de l'appelant n'a été lu.
- `text()` reste du SQLModel : ce qui protège est la construction de la requête, pas la présence d'un ORM.
- Trois gestes ramènent l'assemblage : une f-string dans `text()`, un tri dont la colonne vient de l'appelant, un `in_()` mis en texte à la main.
- Le pilote ne valide pas la valeur : une valeur absurde liée proprement reste absurde.

---

## La commande qui reçoit du texte

```python
resultat = subprocess.run(
    f"wc -l notes/{nom_fichier}",
    shell=True,
    capture_output=True,
    text=True,
)
```

- Avec shell=True, la chaîne est confiée à un shell, qui applique sa grammaire : ; && | et $(...) y deviennent de la syntaxe.
- Le défaut ne se voit pas : la route fonctionne tant qu'on lui donne un nom de fichier ordinaire.
- Le correctif ne consiste pas à filtrer le point-virgule, il consiste à ne pas passer par un shell.
- subprocess.run(["wc", "-l", f"notes/{nom_fichier}"], shell=False, capture_output=True, text=True) sépare le programme de ses arguments.
- os.system et os.popen sont les mêmes portes d'entrée, écrites autrement : aucune ne reçoit de liste d'arguments.
- Les quatre familles de la section I se corrigent d'un même geste : la valeur cesse d'être du texte interprété.

---

## Un chemin, pas un nom

```python
BASE = Path("notes")

def lire_note(nom: str) -> str:
    return (BASE / nom).read_text(encoding="utf-8")
```

- L'opérateur de jointure ne vérifie pas que le résultat reste sous BASE, et le système de fichiers obéit : il ne connaît pas la notion de dossier prévu.
- Un nom qui remonte l'arborescence sort du dossier ; un nom absolu remplace la base au lieu de s'y ajouter.
- Le correctif résout, puis compare : `chemin = (racine / nom).resolve()`, puis `chemin.is_relative_to(racine)`, sinon 404.
- Comparer les chaînes avant résolution ne vaut rien : un préfixe textuel se contourne par un chemin absolu, par un encodage différent, ou par une remontée qui ne disparaît qu'à la résolution.
- `resolve()` suit aussi le lien symbolique, qu'une comparaison de chaînes ne voit pas : on ne contrôle pas ce que l'appelant a écrit, on contrôle ce que le système va ouvrir.

---

## Valider borne, paramétrer sépare

- Le contrat d'entrée décide de ce qui est accepté : type, bornes, liste fermée, champ supplémentaire refusé.
- `q: str = Field(default="", max_length=80)` et `tri: Literal["nom", "capacite"] = "nom"` ferment deux portes : une longueur démesurée et une colonne inventée.
- L'ordre est stable : le contrat refuse la forme, la couche métier refuse le sens avec son code, la requête lie ce qui reste.
- Seule la troisième protège de l'injection, parce que seule elle sépare la donnée de la syntaxe.
- Une valeur de quatre-vingts caractères est dans les bornes, du bon type, et peut encore refermer une chaîne : la validation a borné, elle n'a pas séparé.

---

## Le test qui échoue avant

```python
FILTRE_PIEGE = "x%' OR '1'='1"
```

- Le test utile n'est pas celui qui vérifie que la route répond : c'est celui qui échoue sur l'ancienne version et passe sur la nouvelle.
- Il porte la valeur piège, pas une valeur ordinaire : des noms ordinaires passent sur les deux versions.
- Il vérifie aussi que la réponse ne change pas de forme : le contrat reste le même une fois la requête paramétrée.
- Un correctif sans test se défait au premier remaniement, et personne ne s'en aperçoit avant l'incident.

---

<!-- _class: exercise -->

## Exercices du chapitre 04

Énoncés et corrigés : [exercices 7 et 8](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/04-injections.md#04-exercices).

- 7\. Réécrire la recherche : deux filtres liés, un tri choisi dans une liste fermée, contrat de réponse inchangé.
- 8\. Une commande, quatre variantes : dire lesquelles sont injectables et réécrire celles qui le sont.

---

## Attaquer, puis corriger côté serveur

- Contrôle d'accès : la décision se prend dans la requête, et aucune interface ne la remplace.
- Injection : la valeur sort du texte au lieu de s'échapper mieux.
- Les deux familles se prouvent de la même façon : une requête qui devait être refusée, et la réponse qui l'était.
- Restent quatre familles à ouvrir : authentification, configuration, ressources, journalisation.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 05 - Conception non sécurisée et flux métier sensibles" -->
<!-- _header: "" -->

# 05 - Conception non sécurisée et flux métier sensibles

## La faille qui précède le code

- La faille qui vient d'avant le code
- Un modèle de menace minimal
- Automatiser un flux légitime
- Écrire une exigence vérifiable

Exercice 9.

---

## Correctement codé, mal conçu

- Trente lignes de parcours de réservation, et aucune faute : corps validé, effectif confronté à la capacité, chevauchement refusé, annulation tardive rejetée, refus métier dans la même enveloppe.
- Une relecture ligne à ligne ne trouve rien, et c'est le résultat attendu : la faille de conception ne laisse pas de trace dans le code.
- Ce que chaque route garantit, et ce qu'aucune ne dit : combien de réservations un même demandeur peut détenir, quelle durée une plage peut atteindre, qui a le droit de réserver au nom de qui.
- Le modèle de table ne porte aucun état : une réservation est active tant que sa fin n'est pas atteinte, définition jamais écrite, et une clause where oubliée rendra le comptage faux.
- L'annulation supprime la ligne : combien un demandeur a annulé, combien de fois une salle a été réservée puis libérée, à quelle heure une place s'est libérée, plus rien ne permet de le dire.
- Le défaut n'est pas seulement dans ce qui manque, il est dans ce qu'un choix antérieur rend désormais impossible.

---

## L'exigence qui manquait

- Reprendre chaque absence et poser la seule question qui compte : à qui appartenait cette exigence ?
- Un plafond de réservations actives, une durée maximale, le droit de réserver au nom d'un tiers : au commanditaire, qui seul connaît la politique d'accès aux salles.
- Ce qui n'appartient à personne ne se fait pas : le champ demandeur existe, aucune règle ne dit combien de lignes il peut porter.
- Une exigence ambiguë produit le même dégât qu'une exigence absente : demandeur désigne l'appelant ou un bénéficiaire, et le comportement réel est choisi par les tests écrits.
- Trois gestes, aucun outil : réécrire le service en une phrase de métier, confronter cette phrase aux routes une par une, écrire les questions restées sans réponse.
- A06 Insecure Design existe pour cette famille : aucune des trois ne se corrige par un correctif, on ne peut qu'écrire la règle puis la faire respecter.

---

## Trois questions, un schéma

![h:220](assets/modele-menace-frontieres.svg)

- Que protège-t-on, contre qui, et jusqu'où va la confiance : trois questions, dans cet ordre.
- Un actif se nomme en service rendu ; "le serveur" ne décide de rien et ne se mesure pas.
- Trois acteurs suffisent : un compte ordinaire, un compte d'administration, un visiteur sans compte.
- Un catalogue n'est pas un modèle : il énumère ce qui peut arriver partout, le modèle choisit ce qui compte ici.
- Le scénario d'abus nomme l'usage et son effet, jamais la suite de gestes qui y conduit.

---

## Le scénario d'abus

- Une phrase : en tant que tel acteur, je peux faire ceci, ce qui atteint tel actif.
- En tant que demandeur authentifié, je peux créer des réservations sur toutes les plages de la semaine, ce qui atteint la disponibilité des salles pour les autres demandeurs.
- En tant que demandeur authentifié, je peux réserver au nom d'une personne qui n'a rien demandé, ce qui atteint l'exactitude du planning et engage un tiers.
- En tant que demandeur authentifié, je peux réserver puis annuler au dernier moment autorisé, ce qui atteint la disponibilité sans jamais détenir de réservation.
- Il nomme l'usage et son effet, jamais la suite de gestes : décrire un geste apprend à reproduire une attaque, décrire un usage apprend à reconnaître un raisonnement.
- Le classement croise deux axes : ce que l'abus coûte à l'actif, et ce qu'il coûte à mettre en oeuvre. Coûteux pour la cible et facile pour l'acteur : à traiter en premier ; ruineux mais long à préparer : à surveiller dans les journaux.

---

## Le multiplicateur

- API6:2023 Accès non restreint aux flux métier sensibles : une API expose un flux sans compenser ce qu'il coûte à l'entreprise s'il est utilisé de manière excessive et automatisée.
- Une requête coûte un prix dérisoire, mille requêtes coûtent mille fois ce prix, et la victime n'est pas toujours le serveur : parfois l'offre, parfois un prestataire facturé à l'unité, parfois le temps de relecture d'une personne.
- Quarante plages dans la semaine et un demandeur qui en occupe une par seconde : tout ce qu'une salle peut offrir disparaît en moins d'une minute, et le coût par requête reste négligeable.
- Ce n'est pas un déni de service classique : le service répond, il répond même très vite, il a seulement été vidé de son contenu.
- L'asymétrie explique pourquoi la parade est rarement choisie spontanément : l'acteur paie une seconde de script, la victime paie une semaine de planning.
- Le multiplicateur n'est pas réservé au demandeur hostile : un script écrit par un utilisateur satisfait produit le même effet sans aucune intention.

---

## Ce n'est pas un bug d'implémentation

- Aucun correctif ne ferme ce défaut : le code fait ce qu'il doit, il accepte une réservation valide. Il n'y a pas de ligne à déplacer ni de contrôle oublié.
- Une règle métier ajoute trois choses qu'un correctif n'apporte jamais : un plafond dans les termes du métier, un comportement défini au-delà, un responsable capable de dire pourquoi cinq et pas trois.
- Quatre familles de compensation : le plafond, le délai, la preuve de présence, la traçabilité. Chacune laisse un trou que les autres bouchent, et une seule famille appliquée ferme une porte sur trois.
- Un quota n'est pas une limite de débit : la limite compte des requêtes par intervalle et protège le serveur, le quota compte ce que l'action métier a produit et protège le service. Les deux coexistent.
- Un plafond se choisit sur une mesure : si le demandeur le plus chargé du mois écoulé en détenait douze, un plafond à cinq ferme un usage qui existait déjà.
- Une application qui grise un bouton après trois réservations n'a pas de quota, elle a une suggestion d'interface : la route reste ouverte à qui l'appelle directement.

---

## De l'abus à l'exigence

- Une exigence utile tient en trois parties : la règle nommée, un seuil chiffré, le comportement attendu au-delà du seuil. Sans seuil elle n'est pas vérifiable, sans comportement au-delà elle n'est pas exploitable.
- Un demandeur ne peut détenir plus de cinq réservations actives ; une création qui porterait le total à six est refusée avec le statut 409 et un code quota_atteint.
- Les formulations à réécrire : ne pas abuser du service (aucun seuil), limiter les réservations (aucune clé de comptage), refuser les utilisateurs suspects (suspect n'est pas une propriété du système), afficher un message (un message n'est pas un comportement).
- Le seuil ne se justifie jamais par le code : cinq ne se déduit pas de la table, c'est une politique d'accès, et elle appartient au commanditaire.
- L'exigence nomme ce qu'elle compte : réservations actives, c'est-à-dire les lignes dont la fin n'est pas encore atteinte.
- Une exigence de sécurité n'est pas un critère d'acceptation : elle ne se négocie pas contre un délai, elle se reporte avec une date.

---

## De l'exigence au test

- Deux cas au minimum : celui qui doit passer et celui qui doit être refusé. Le premier vérifie que la règle n'a pas fermé ce qu'elle devait laisser ouvert.
- Le seuil s'écrit une fois, dans une constante : un cinq recopié à trois endroits devient trois seuils le jour d'une révision.
- Le refus s'affirme sur le statut et sur le code : un 409 sans code métier respecte le statut et trahit le contrat.
- Un troisième test vérifie la propriété implicite : une annulation rend une place dans le quota. Sans lui, une implémentation qui compterait toutes les lignes passerait les deux premiers.
- Écrits avant la règle, deux des trois échouent d'abord : un test de quota vu vert le jour de son écriture n'a pas mesuré le quota.

---

<!-- _class: exercise -->

## Exercice du chapitre 05

Énoncé et corrigé : [exercice 9](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/05-conception-et-flux-metier.md#05-exercices).

- 9\. Deux abus et une exigence : décrire deux usages abusifs du parcours de réservation, puis transformer le plus coûteux en exigence vérifiable, avec son seuil et le comportement attendu au-delà.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 06 - Authentification défaillante" -->
<!-- _header: "" -->

# 06 - Authentification défaillante

## Trois mécanismes, trois lieux où la preuve se perd

- Ce que recouvre la catégorie
- Les messages qui parlent trop
- Stocker un mot de passe
- Borner les tentatives
- Valider un jeton sans se tromper

Exercices 10 et 11.

---

## Trois mécanismes, un défaut chacun

| Mécanisme | Ce qu'il établit | Ce qui l'annule |
| --- | --- | --- |
| Authentification | qui parle, à l'instant de la connexion | rien : l'événement est passé |
| Session | qui parle, aux appels suivants, côté serveur | expiration, déconnexion, redémarrage |
| Jeton signé | qui parle, aux appels suivants, côté client | expiration, révocation explicite |

- Le défaut se cherche au mauvais endroit quand les trois sont confondus : on corrige la connexion et on laisse le jeton ouvert.
- A07 s'appelle Authentication Failures depuis 2025 ; *Broken Authentication* était le nom de 2021.

---

## Un hachage lent, salé

![h:220](assets/mot-de-passe-hachage.svg)

- Une empreinte ne se relit pas : elle se recalcule et se compare.
- Le sel n'est pas un secret : il est dans la valeur rangée, et c'est son unicité qui sert.
- Le coût décide du nombre d'essais par seconde d'un attaquant muni de la base ; il se mesure sur la machine cible, il ne se recopie pas.
- Un sel et un seul tour de SHA-256 restent une faute : la fonction est conçue pour être rapide.
- Ni le sel ni le coût ne réparent une fuite déjà survenue : un mot de passe faible reste deviné, plus tard.

---

## Une réponse qui ne dit rien

| Cas envoyé | Statut | Ce que l'appelant apprend |
| --- | --- | --- |
| compte inconnu | 404 | ce courriel n'a pas de compte |
| mot de passe faux | 401 | ce courriel a un compte |
| compte désactivé | 403 | ce courriel a un compte, et son état |

- Quatre requêtes suffisent à lister les comptes, sans lire une ligne de code et sans forcer un mot de passe.
- La version corrigée rend 401 `identifiants_invalides` dans les trois cas.
- Le temps de réponse est un second canal : il se compare entre deux cas, pas à l'oeil.

---

## Borner les tentatives, et par quoi compter

| Clé de comptage | Ce qu'elle arrête | Ce qu'elle laisse passer | Son coût collatéral |
| --- | --- | --- | --- |
| le compte | l'acharnement sur un compte précis | la pulvérisation, un essai par compte | un tiers peut verrouiller le compte d'autrui |
| l'adresse d'origine | une source unique et insistante | la rotation d'adresses, un parc distribué | une salle entière partage une adresse publique |
| le couple compte et adresse | le cas le plus courant | la pulvérisation distribuée | un compteur par couple, donc beaucoup de lignes |
| le jeton ou la session | l'abus d'une session volée | la connexion, qui n'a pas encore de jeton | ne concerne pas la route de connexion |

- Une limitation ne rend pas un mot de passe plus fort : elle rend une campagne plus chère. Le choix de la clé décide de ce qu'on borne, et de ce qu'on laisse passer.
- Le socle n'a ni cache ni second service : le compteur vit dans la mémoire du processus.
- TENTATIVES: dict[tuple[str, str], list[float]], PLAFOND = 5, FENETRE = 300, et un refus 429 trop_de_tentatives.
- Trois limites à écrire dans la documentation : le dictionnaire meurt au redémarrage, il ne vaut que pour un processus, et il n'expire pas les clés inutilisées.
- Le stockage partagé est la suite logique ; il se dit au commanditaire plutôt que de s'improviser le dernier jour.

---

## Ce qu'une limitation ne protège pas

- Le mot de passe réutilisé ailleurs : l'attaquant ne devine rien, il rejoue des couples venus d'un autre service, une fois par compte. Aucune borne par compte ne voit passer une campagne qui ne se répète jamais.
- La fuite par une autre route : un message d'erreur détaillé, une réinitialisation trop bavarde, un journal qui garde la valeur reçue. La connexion peut être bornée pendant que le reste raconte la même chose sans plafond.
- Le déni de service par verrouillage : celui qui verrouille le compte d'un tiers n'a pas besoin d'y entrer, il lui suffit de l'empêcher d'entrer. D'où une fenêtre glissante plutôt qu'un verrouillage définitif.
- Le compteur lui-même : c'est une donnée d'état, écrite par un appelant non authentifié, sans borne de taille. Une cible, pas seulement un garde-fou.
- Une réponse uniforme vaut mieux qu'un message qui annonce le blocage : le blocage annoncé confirme l'existence du compte.

---

## Un jeton se vérifie sur trois éléments

- Le premier défaut est direct : la charge est lue sans que la signature soit contrôlée, avec options={"verify_signature": False}. N'importe qui fabrique alors un jeton valide pour n'importe quel compte.
- Le deuxième paraît prudent : lire l'algorithme dans l'en-tête du jeton et le passer à la vérification, c'est demander au client avec quelle clé il souhaite être cru.
- Un en-tête qui annonce none désigne l'absence de signature ; un en-tête qui annonce un algorithme symétrique fait vérifier une signature calculée avec la clé publique, qui est publique.
- Le troisième est le même, écrit autrement : une clé publique rangée dans une variable nommée secrète.
- La version correcte fixe les trois : jwt.decode(jeton, CLE, algorithms=["HS256"], options={"require": ["exp", "sub"]}), et refuse tout le reste.
- Rien de ce que porte le jeton n'est vrai avant la vérification, et rien de ce qu'il porte n'autorise un accès après : il dit qui parle, jamais ce qu'on peut faire.

---

## Expiration, révocation, renouvellement

- Une durée courte est la seule protection qui reste quand la révocation n'existe pas : un jeton volé vaut jusqu'à son expiration, et quinze minutes transforment une prise définitive en quelques minutes d'accès.
- La date d'expiration n'est contrôlée que si la revendication existe et si la vérification la contrôle : l'option require rend invalide un jeton sans exp, ce qui vaut mieux que de compter sur la discipline de qui émet.
- La révocation demande un état, puisque la signature reste valable par construction : un entier de version rangé avec le compte, incrémenté pour tout invalider, recopié dans la charge à l'émission.
- Le contrôle coûte une lecture par appel, et c'est le compromis que le jeton sans état promettait d'éviter : soit on relit l'état, soit on accepte que la révocation prenne effet à l'expiration.
- Le renouvellement complète l'ensemble : un jeton de rafraîchissement, longue durée et révocable, s'échange contre un jeton d'accès court. C'est lui, le vrai secret du système, et c'est lui qu'on range et qu'on révoque.

---

<!-- _class: exercise -->

## Exercices du chapitre 06

Énoncés et corrigés : [exercices 10 et 11](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/06-authentification-defaillante.md#06-exercices).

- 10\. Du clair au hachage : remplacer le stockage en clair, migrer les comptes de test, prouver que la vérification passe.
- 11\. Une réponse qui ne dit rien : deux requêtes, une seule réponse.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 07 - Configuration, supply chain et intégrité" -->
<!-- _header: "" -->

# 07 - Configuration, supply chain et intégrité

## Le projet autour du code

- La configuration exposée
- La chaîne d'approvisionnement
- Auditer sans réseau
- L'intégrité des logiciels et des données
- Contrôler la configuration sans l'exposer

Exercice 12.

---

## La configuration exposée

| Réglage | Ce qu'il ouvre |
| --- | --- |
| `/docs`, `/redoc`, `/openapi.json` | le catalogue des routes, à jour, en JSON |
| mode debug | chemin source, numéro de ligne, versions, parfois la requête envoyée |
| `allow_origins=["*"]` | tout site lit les réponses ; la surface n'est plus le contrat |
| compte de démonstration | un accès oublié, avec les droits qu'on lui a donnés |

- Le correctif est un réglage, pas une ligne retirée à la main : trois adresses passées à `None` hors démonstration, et elles rendent 404.
- A02:2025 et API8:2023 portent le même intitulé, et toutes les applications examinées présentaient au moins une faute de cette famille.

---

## Directe, transitive, figée

![h:220](assets/supply-chain-chaine.svg)

- Une dépendance directe est déclarée ; une transitive est tirée par une autre, et personne ne l'a choisie.
- Le fichier de verrouillage fixe l'arbre entier ; une borne flottante laisse deux postes diverger sans trace.
- Le commentaire `# via` sépare une dépendance choisie d'une dépendance subie.
- Un verrou dit ce qu'on installe, pas si c'est sûr : l'empreinte de l'artefact et la signature répondent à l'autre question.

---

## Un verrou ne dit pas la sûreté

- Un fichier de verrouillage fixe l'arbre entier : mêmes versions sur les deux postes, même build en intégration continue, et une révision se relit.
- L'option --require-hashes fait porter à chaque ligne son empreinte, soixante-quatre caractères hexadécimaux, et refuse tout paquet qui ne correspond pas.
- Une entrée sans empreinte est une entrée à traiter, pas une entrée à ignorer : c'est exactement par là qu'un paquet non prévu entre.
- Un verrou parfaitement lisible peut figer un paquet vulnérable : il dit ce qu'on installe, jamais si c'est sûr.
- Il ne dit rien non plus de la maintenabilité : une dépendance figée depuis trois ans est stable et abandonnée à la fois.

---

## Une base d'avis locale, un rapport lisible

- pip-audit, ou python -m pip_audit -r requirements.txt, confronte l'arbre installé aux avis publiés, par l'API de PyPI ou par OSV.
- Deux codes de sortie, et c'est tout ce dont un pipeline a besoin : 0 quand aucun avis connu ne touche l'arbre, 1 dès qu'un avis existe.
- Hors réseau, l'outil échoue proprement ; --cache-dir désigne un cache HTTP, il évite de redemander deux fois la même réponse, il n'en obtient pas une première sans réseau.
- La base locale est un export JSON versionné, ou un tableau manuel avec la version corrigée : elle ne vaut que par sa date, et elle ne dira jamais qu'un paquet absent est sûr.
- Un audit hors ligne ne remplace pas un audit connecté, il le prolonge.
- Une ligne dont la version corrigée est déjà installée est un faux positif de lecture, pas une alerte.

---

## Une empreinte ne dit pas qui a écrit

```bash
sha256sum api-reservation-1.4.0.tar.gz
```

- L'empreinte se compare à celle publiée par l'éditeur, et c'est le fichier réellement téléchargé qu'on compare, pas la ligne de version du projet.
- Une roue et une archive source de la même version ont deux empreintes différentes : comparer la mauvaise produit un faux sentiment de vérification.
- L'empreinte ne dit rien de l'auteur du fichier, et elle ne protège pas celui qui contrôle à la fois le fichier et l'empreinte publiée.
- Le défaut le plus discret est une dépendance tirée d'une adresse sans empreinte, ou d'un dépôt Git qui suit une branche au lieu d'un commit : la commande réussit tous les jours, et un jour elle installe autre chose.

---

## Ce qu'une signature prouve

| Ce qu'on possède | Ce que cela prouve | Ce que cela ne prouve pas |
| --- | --- | --- |
| un verrou | l'arbre exact qui sera installé | que ces versions soient sûres |
| une empreinte | que le fichier reçu est celui publié | l'auteur, ni que l'empreinte publiée soit authentique |
| une signature | l'origine et l'intégrité, vérifiées par la clé publique | que le contenu soit sans défaut |

- Une signature valide prouve l'origine et l'intégrité ; elle ne prouve jamais l'innocuité.
- SolarWinds : la mise à jour livrée était signée par son éditeur, correctement, et elle contenait néanmoins une porte dérobée.
- Côté données, A08 couvre la même famille : une charge désérialisée sans schéma, un eval, un pickle chargé, un chargeur YAML permissif.
- Un schéma Pydantic borne ce qui entre ; et l'artefact se promeut d'un environnement à l'autre plutôt que de se reconstruire à chaque étape.

---

## Un test qui affirme une absence

```python
def test_documentation_fermee(client):
    assert client.get("/docs").status_code == 404
    assert client.get("/openapi.json").status_code == 404
```

- Il ne vérifie pas qu'une adresse répond : il vérifie qu'elle ne répond plus, et c'est la seule forme qui survit à un réglage par défaut.
- La valeur interdite se dérive du réglage, jamais recopiée : un test qui l'écrit trois fois finit par en oublier une.
- Ces tests ne lisent jamais l'environnement : une valeur prise dans le système rend le test vrai sur le poste où il a été écrit, faux ailleurs, et finit par être désactivé.
- Un test qui écrit une adresse interne en dur la publie dans le dépôt : il ferme une porte et en ouvre une autre.
- L'assertion porte sur le statut et sur l'enveloppe {code, message}, comme le reste du contrat d'erreur.

---

## Où le brancher dans le pipeline

- Deux commandes, avant construction : python -m pytest tests/test_configuration.py -q et python -m pip_audit -r requirements.txt.
- L'étape échoue sur code de sortie non nul : pip-audit rend 1 dès qu'un avis connu touche une dépendance, aucune analyse de sortie n'est nécessaire.
- Le contrôle s'ajoute à ce qui tourne déjà : il ne réécrit ni le linter, ni le vérificateur de types, ni les tests du domaine.
- Il ne corrige rien, il constate ; il ne remplace pas un audit de sécurité, il empêche une régression connue de revenir.
- Il ne protège que ce qu'il regarde : sans audit planifié quand le réseau manque, et sans date sur un --ignore-vuln, l'ignorance devient permanente.
- Un contrôle qui échoue à chaque exécution pour une raison d'infrastructure est un contrôle qu'on finit par désactiver.

---

<!-- _class: exercise -->

## Exercice du chapitre 07

Énoncé et corrigé : [exercice 12](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/07-configuration-supply-chain-integrite.md#07-exercices).

- 12\. Trois défauts de configuration, un contrôle : corriger trois réglages dangereux, puis écrire le contrôle qui échoue si l'un revient.

---

## La chaîne se contrôle, elle ne se croit pas

- Une configuration se vérifie par un test qui affirme une absence, sans recopier la valeur dans le test.
- Un inventaire se date et se rejoue ; publié sans rapprochement avec une base d'avis, il rassure sans garantir.
- Une signature prouve l'origine et l'intégrité, jamais l'innocuité du contenu.
- Le contrôle s'ajoute au pipeline existant : il ne réécrit rien de ce qui tourne déjà.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 08 - Défaillances cryptographiques" -->
<!-- _header: "" -->

# 08 - Défaillances cryptographiques

## Quatre verbes qu'une phrase confond

- Ce qui doit être protégé
- Quatre verbes, quatre garanties
- TLS et les données au repos
- Les mauvais usages qui se rencontrent

Exercice 13.

---

## En transit, au repos, en mémoire

- En transit : la donnée traverse un réseau. La menace est l'écoute sur le chemin, la réponse est un canal chiffré avec un serveur authentifié.
- Au repos : disque, sauvegarde, journal. La menace est celui qui obtient le fichier sans passer par l'application, la réponse est de ne pas garder, ou de chiffrer avec une clé rangée ailleurs.
- En mémoire : la donnée vit dans le processus le temps d'une requête. La menace est un vidage mémoire, une image de conteneur, une page de débogage, une ligne de journal.
- Aucune bibliothèque ne répond au troisième état : ce sont des règles de développement, et la première est que ce qui n'a pas besoin d'être écrit ne s'écrit pas.
- Un mot de passe ne se stocke pas, il se vérifie : la base garde une empreinte, jamais la valeur.

---

## Ce qu'A04 ne demande pas

- A04 Cryptographic Failures, édition 2025, ne demande pas de tout chiffrer : chiffrer suppose une clé, et une clé rangée à côté de la donnée ne protège rien.
- Elle ne demande pas d'écrire un algorithme. Elle demande de nommer les données à protéger, d'employer un mécanisme éprouvé, et de dire où vit la clé, qui la lit, quand elle change.
- MD5, SHA-1, DES, Triple DES : des choix qui furent raisonnables et ne le sont plus, parce que le temps et le matériel ont changé, pas la définition.
- Sur l'API du parcours, base SQLite protégée par les droits du système de fichiers, service lié à la boucle locale, aucun compte réel : il n'y a rien à chiffrer au repos, et c'est une réponse, pas un oubli.
- La liste API 2023 ne porte aucune catégorie cryptographique : le sujet se lit côté web, et seulement côté web.

---

## Quatre verbes, quatre garanties

| Verbe | Ce qu'il garantit | Ce qu'il ne garantit pas |
| --- | --- | --- |
| Encoder | rien | rien : qui reçoit la chaîne la décode |
| Chiffrer | la confidentialité, tant que la clé reste secrète | l'origine, ni l'intégrité si le mode ne l'authentifie pas |
| Hacher | qu'on ne remonte pas à l'entrée | la solidité de l'entrée : une valeur devinable se retrouve par essais |
| Signer | l'origine et l'intégrité, vérifiées par la clé publique | que le contenu soit sans défaut, ni qu'il soit vrai |

- Un jeton JWT est signé, pas chiffré : le lire n'est pas le falsifier, et la signature empêche la falsification sans rien cacher.
- Base64 range trois octets dans quatre caractères : pas de clé, donc aucun secret à garder.
- Une chaîne illisible ressemble à une chaîne protégée, et personne ne vérifie ce qui a l'air de fonctionner.

---

## Ce que TLS protège, et de qui

- TLS chiffre le trajet entre le client et le serveur qui termine la connexion, et authentifie ce serveur par son certificat.
- Il protège contre celle ou celui qui écoute le réseau : la borne, le mandataire, l'opérateur d'un accès.
- Il ne protège rien après ce point : la connexion se termine à un mandataire inverse ou au serveur applicatif, et ce qui circule derrière circule en clair sur un réseau local.
- Il ne protège ni la donnée au repos, ni l'écran de la personne qui consulte, ni la sauvegarde nocturne, ni le journal où la requête a été écrite.
- Une adresse en http://127.0.0.1 n'a pas besoin de TLS ; le service devient https obligatoire dès qu'il quitte la machine, et le certificat est la condition pour que le chiffrement ait un sens.
- Trois vérifications échouent séparément : la chaîne jusqu'à une autorité de confiance, le nom demandé, la date de validité. Un certificat expiré produit exactement l'erreur d'un certificat imité.

---

## Ce que TLS ne règle pas côté client et côté serveur

- verify=False dans un appel httpx supprime le seul contrôle qui distingue le bon serveur d'un serveur imité : la correction est d'installer le certificat qui manque, jamais de désactiver le contrôle.
- Derrière un mandataire inverse, l'application lit un en-tête qui annonce le protocole d'origine ; cet en-tête vient du client, qui y écrit ce qu'il veut.
- L'effet est silencieux : une adresse de redirection, un lien absolu, une comparaison de schéma deviennent faux, et le canal réel n'est plus celui qu'on croit.
- La règle : un en-tête qui décrit le transport ne fait foi que s'il est posé par l'élément qui termine le TLS, sur un chemin où le client ne peut pas écrire.

---

## La clé ne vit pas dans le dépôt

- Trois emplacements acceptables : l'environnement du processus, un coffre de secrets interrogé au démarrage, un fichier hors du dépôt dont les droits sont restreints au compte qui lance le service.
- Aucun n'est le dépôt, ni un fichier de configuration versionné, ni une valeur par défaut dans le code.
- Le dépôt garde la mémoire : un fichier supprimé reste dans le commit précédent, lisible par git log -p, par un clone, par un cache d'intégration continue ; réécrire l'historique ne retire rien des copies distribuées.
- Une clé publiée est compromise : la supprimer ne la révoque pas, seule une rotation côté service remet le compte à zéro.
- Une rotation se prépare : deux clés acceptées en même temps, une date de retrait écrite, et un chemin de lecture qui sait laquelle a servi.
- .env reste hors du dépôt ; .env.example y reste, avec les noms de variables et aucune valeur.

---

## Algorithme maison, mode choisi à la main

- Le défaut n'est presque jamais l'arithmétique, c'est l'absence de relecture : un algorithme publié a été attaqué pendant des années, une fonction composée un mardi après-midi n'a connu qu'un lecteur.
- AES.new(cle, AES.MODE_ECB).encrypt(bloc) chiffre chaque bloc séparément avec la même clé : deux blocs identiques en clair donnent deux blocs identiques en chiffré, et la forme du contenu survit au chiffrement.
- Aucune faute de syntaxe, aucun test cassé, aucune alerte : c'est ce qui rend ce défaut durable. La question utile n'est pas est-ce que ça marche, mais quelle garantie, et où.
- La correction est une bibliothèque qui expose des modes authentifiés : AES en mode GCM, ou ChaCha20-Poly1305, où l'intégrité se vérifie avec le déchiffrement.
- Un mode non authentifié laisse passer une modification : un bit retourné donne un message déchiffré différent, sans aucun signal.
- Chiffrer sans authentifier, c'est protéger la lecture et laisser l'écriture ouverte.

---

## Clé en dur, sel absent, vecteur réutilisé

- Cause commune aux trois : une valeur qui devait être unique ou secrète est constante et publique.
- Clé en dur : elle arrive par le code, par une fixture de test ou par un fichier de configuration versionné, souvent suivie d'un commentaire qui annonce un changement plus tard.
- Sel absent ou constant : le sel est une valeur tirée au hasard, une par entrée, rangée à côté de l'empreinte ; sans lui, une table précalculée couvre tous les comptes à la fois.
- Vecteur d'initialisation réutilisé : en CBC, deux messages chiffrés avec la même clé et le même IV commencent par les mêmes octets.
- Passer à GCM ne suffit pas : un nonce réutilisé laisse reconstruire la clé d'authentification à partir de deux messages, et un message forgé passe ensuite. On a remplacé un défaut de confidentialité par un défaut d'intégrité.
- La valeur qui doit être unique se tire à chaque message, se transmet avec lui, et ne se range jamais dans une constante : bcrypt ou argon2-cffi pour un mot de passe, cryptography pour le reste.

---

## Ce qui se confie à un spécialiste

- Le format de stockage d'une donnée chiffrée, la durée de vie et la rotation d'une clé, la migration de données déjà chiffrées, la compatibilité avec un partenaire.
- Ces décisions demandent trois chiffres que le code ne donne pas : le volume, la durée de conservation, le coût d'indisponibilité.
- Ce qui reste dans une revue de code est plus modeste et plus sûr : reconnaître un mauvais usage à la lecture, et refuser de l'écrire.
- Une revue qui rencontre un choix cryptographique nouveau ne tranche pas : elle ouvre une question, avec la date et le nom de qui doit y répondre.

---

<!-- _class: exercise -->

## Exercice du chapitre 08

Énoncé et corrigé : [exercice 13](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/08-cryptographie.md#08-exercices).

- 13\. Classer six extraits en correct, à corriger ou à confier à un spécialiste, avec la raison en une phrase pour chacun.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 09 - Consommation de ressources, SSRF, inventaire et API tierces" -->
<!-- _header: "" -->

# 09 - Consommation de ressources, SSRF, inventaire et API tierces

## Le client choisit le volume, puis la destination

- La ressource non bornée
- Pagination, débit et refus
- SSRF
- Isolation, inventaire, API tierces

Exercices 14 et 15.

---

## La ressource non bornée

| Axe | Ce qui n'est pas borné | Ce que cela coûte |
| --- | --- | --- |
| taille | corps accepté, objets rendus, fichier déposé | mémoire et bande passante, sur une seule requête |
| temps | durée d'une requête, attente d'un appel sortant | un processus immobilisé pendant qu'il attend |
| nombre | requêtes d'un client, opérations d'une même requête | la file sature, puis le refus tombe pour tous |
| coût externe | appels à un service facturé à l'unité | une facture, sans aucune panne visible |

- La taille d'une réponse n'est pas une propriété de la route, c'est une propriété du jeu de données.
- Une route qui émet dix appels par requête, appelée six fois par minute sous une limite de soixante, produit soixante appels sortants que rien n'a mesurés.

---

## Compter par quoi

| Clé du compteur | Ce qu'elle protège | Comment elle se contourne |
| --- | --- | --- |
| adresse cliente | un poste ou un réseau qui insiste | un parc d'adresses, ou un proxy qui les fait tourner |
| compte authentifié | un utilisateur identifié | plusieurs comptes, ou une route sans authentification |
| route appelée | une opération coûteuse en particulier | l'éparpillement sur les autres routes |

- Aucune des trois ne suffit seule, et les combiner ne les additionne pas.
- Derrière un répartiteur de charge, l'adresse vue est celle du répartiteur : tous les clients partagent un compteur.
- Une pagination hors bornes rend 422 avant la fonction ; un débit dépassé rend 429 avec `Retry-After`.

---

## Quatre contrôles, dans cet ordre

![h:220](assets/ssrf-liste-blanche.svg)

- Schéma, hôte, port, redirection : chacun rend le suivant moins utile à contourner.
- La redirection est le contrôle qu'on oublie : `follow_redirects=True` laisse la réponse choisir la destination.
- La résolution vient après les contrôles, et refuse l'adresse privée, la boucle locale et l'adresse locale de lien.
- Le pare-feu ne répond pas : la requête sort de l'intérieur, avec les droits du serveur.

---

## Une taille maximale, un curseur

- Borner une réponse demande deux réglages distincts : combien d'objets partent dans une réponse, et combien de réponses un client peut demander. Le premier protège la mémoire, le second protège le service.
- Deux nombres portent le nom de limite : la valeur par défaut ne protège pas, le maximum est le seul des deux qui soit un contrôle.
- limit: int = Query(20, ge=1, le=LIMITE_MAX), offset: int = Query(0, ge=0), avec LIMITE_MAX = 100.
- La borne le=LIMITE_MAX est vérifiée avant l'entrée dans la fonction : limit=500 n'atteint jamais la requête SQL.
- Le décalage se décale tout seul : une insertion ou une suppression entre deux pages fait rendre une ligne deux fois, ou en saute une.
- Le curseur repart du dernier identifiant reçu, et exige une clé stable, unique et croissante ; sur une date de début, l'ordre porte sur le couple de la date et de l'identifiant.

---

## Refuser un dépassement proprement

- Un dépassement de pagination rend 422, refusé par le cadre applicatif avant la fonction, avec son propre corps et sans l'enveloppe maison : deux contrats d'erreur coexistent, et c'est un choix assumé.
- Un débit dépassé rend 429, statut défini par la RFC 6585, avec l'en-tête Retry-After défini par la RFC 9110.
- Le corps du refus garde la forme du socle : {"code": "trop_de_requetes", "message": "trop de requêtes sur cette route"}.
- FENETRE = 60, MAX_REQUETES = 60, un dictionnaire de compteurs indexé par client, time.monotonic, et une fenêtre fixe.
- Le compteur en mémoire a trois trous : deux processus font deux compteurs, un redémarrage remet à zéro, et une fenêtre fixe laisse passer deux fois la limite à cheval.
- Un cache réseau partagé corrige les trois points et ajoute une dépendance qui n'est pas installée : une phrase à dire au commanditaire, pas un correctif à improviser.

---

## Le réseau isolé et l'inventaire

- Deux protections se cumulent et ne se remplacent pas : la liste d'autorisation dans le code, et le réseau, où le mécanisme sortant s'exécute dans un segment qui n'atteint ni l'administration ni les services internes.
- Le cas qui justifie la seconde : 169.254.169.254, service de métadonnées d'instance, local au lien, sans authentification, qui rend des informations d'identification.
- Une liste fermée qui porte aussi sur l'adresse résolue l'écarte ; une liste d'interdictions, ou un contrôle sur le seul nom, laisse passer l'adresse écrite en chiffres.
- Le rebinding DNS reste hors de portée d'une résolution faite une fois : la correction est de se connecter à l'adresse validée, ou de revérifier au moment de la connexion.
- L'inventaire est un document daté : hôtes et versions réellement déployés, environnements par version, routes retirées du code mais encore servies, documentation réellement publiée.
- API9 ne se voit sur aucune route du labo : il se prouve par un état, pas par une requête.

---

## Ne pas croire une API tierce

- API10 nomme le déséquilibre : la donnée d'une API tierce est traitée avec des exigences plus faibles que celle d'un utilisateur, et l'attaquant attaque le service intégré, pas le tiers.
- Une réponse tierce est une entrée : schéma, types, longueurs, nombre d'éléments, encodage attendu. Un texte là où un entier est attendu, deux mille entrées au lieu de dix, un format annoncé et non respecté.
- Quand le tiers ne répond plus : délai d'attente court et explicite, nombre d'essais borné, et une dégradation honnête plutôt qu'une réponse partielle présentée comme complète.
- La réponse brute du tiers ne se relaie jamais : elle nomme des adresses, des versions et des messages internes, et vous en devenez l'éditeur.
- Un tiers n'est pas dans votre périmètre : ce qui se corrige est ce que le service fait de ce qu'il reçoit, et combien de temps il attend.
- Le labo n'appelle aucun service tiers : un partenaire simulé localement, même format, suffit à éprouver les délais et les refus.

---

<!-- _class: exercise -->

## Exercices du chapitre 09

Énoncés et corrigés : [exercices 14 et 15](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/09-risques-api.md#09-exercices).

- 14\. Borner la route de liste : pagination de 1 à 100, 60 requêtes par minute, et ce que le cadre rend pour `limit=500`.
- 15\. Une liste d'autorisation qui tient : l'import borné à `partenaire.example` et `catalogue.example`, ports 80 et 443, et la redirection traitée.

---

<!-- _class: intercalaire -->
<!-- header: "Module 6 · 10 - Journalisation, alerting et conditions exceptionnelles" -->
<!-- _header: "" -->

# 10 - Journalisation, alerting et conditions exceptionnelles

## Ce qu'on retrouvera après l'incident

- Journaliser pour décider
- Ce qui entre dans une entrée
- La condition exceptionnelle mal traitée
- Échouer proprement
- Vérifier qu'une alerte se déclenche

Exercice 16.

---

## Les quatre événements utiles

| Événement | Statut | Niveau | Seuil d'alerte |
| --- | --- | --- | --- |
| Échec d'authentification | 401 | WARNING | 20 sur un compte en 10 minutes |
| Refus d'autorisation | 403, ou 404 masqué | WARNING | 5 sur un compte en 10 minutes |
| Entrée rejetée | 400, 422 | INFO | 50 sur une route en 5 minutes |
| Erreur interne | 500 | ERROR | 1, avec un destinataire nommé |

- Le seuil se pose sur un rythme, jamais sur une unité : un échec isolé est un doigt qui glisse, vingt sur le même compte est une tentative.
- Le refus masqué en 404 rend l'incident invisible côté client : le journal est le seul endroit où la distinction survit.

---

## Échouer proprement

| Ce que le client voit | Ce que le serveur garde |
| --- | --- |
| un code stable et un message court | la cause, la pile, la route, l'acteur |
| `X-Request-ID`, pour signaler l'incident | la même valeur, dans la ligne de journal |
| jamais la valeur refusée | le motif du refus, sans le contenu saisi |

- Un gestionnaire global rend l'enveloppe du socle et garde la cause : la réponse ne change plus, la ligne de journal porte tout.
- Il ne reçoit pas les refus que le cadre traduit déjà : sinon chaque 403 deviendrait une erreur interne, et la distinction journalisée disparaîtrait.
- Une trace recopiée au client publie les chemins, les modules et les versions de l'application.

---

## Ce qui entre dans une entrée

```python
evenement_securite(logger, "refus_autorisation", request_id="7c21be",
                   acteur="u_7", route="GET /reservations/42",
                   motif="proprietaire_different")
```

- Le jeu de champs est fermé, et c'est lui qui protège : horodatage, niveau, evenement, request_id, acteur, route, motif. L'erreur interne remplace motif par trace.
- La liste des motifs est fermée elle aussi : un motif inventé le jour de l'incident ne se compte pas, donc ne déclenche rien.
- Le motif dit la décision, pas le contenu : proprietaire_different nomme la règle, jamais la valeur refusée.
- La durée de conservation se fixe sur ce qu'on doit pouvoir reconstituer et sur quelle profondeur : une durée par défaut n'est pas une décision, c'est un oubli.
- Un journal est souvent moins protégé que la base qu'il décrit : la règle de non-fuite tient même si le fichier fuit.

---

## Une capture trop large

```python
try:
    return reservations(salle.id)
except Exception:
    return {"code": "erreur_interne", "message": "Une erreur est survenue."}
```

- Trois conséquences, dans cet ordre : une réponse incohérente, un incident invisible, une cause perdue.
- Incohérente, parce que le statut reste 200 et que le corps change de forme quand un AttributeError est avalé.
- Invisible, parce qu'il n'y a plus de trace ni d'identifiant de corrélation : l'alerte de la section I ne se déclenche pas.
- Perdue, parce que except Exception sans as ni remontée efface la pile au moment où elle était la plus utile.
- On n'attrape que l'erreur métier du parcours, l'erreur de validation, l'absence d'une ressource. Le reste remonte au gestionnaire global.
- Un try qui attrape Exception autour d'une route affirme que cette route n'a pas de panne imprévue, ce qui n'est jamais vrai.

---

## Une trace recopiée au client

```python
except Exception as exc:
    return JSONResponse(status_code=500, content={"code": "erreur_interne", "message": str(exc)})
```

- str(exc) fuit de façon variable : inoffensif sur une erreur de conversion, la requête et parfois la valeur sur une erreur de base, le nom d'objet interne sur une erreur d'attribut.
- Une pile complète livre davantage : chemins absolus, versions exactes des bibliothèques, requête SQL avec son modèle, routes et noms internes non publiés.
- La bonne réponse est courte : statut 500, en-tête X-Request-ID, corps {"code": "erreur_interne", "message": "Une erreur interne est survenue."}.
- Le mode debug laissé actif hors poste de développement publie une page entière, avec les variables locales et parfois un interpréteur de code : c'est un réglage de configuration, pas une ligne de code.
- Deux lecteurs, deux durées de vie : le message au client ne change pas, la ligne de journal porte tout.

---

## Provoquer le cas, et le retrouver

| Requête | Statut | Événement | Ce qui doit manquer |
| --- | --- | --- | --- |
| connexion, mot de passe faux | 401 | refus_authentification | le mot de passe, le compte saisi |
| réservation de u_9 avec le jeton de u_7 | 404 | refus_autorisation | le nom du demandeur, le jeton |
| salle supprimée entre-temps | 500 | erreur_interne | la pile dans la réponse |

- On relève X-Request-ID dans la réponse, puis on cherche cette valeur dans le journal, jamais l'heure approximative de l'essai.
- Quatre contrôles par ligne, dans l'ordre : l'identifiant de la réponse est celui de la ligne, le motif appartient à la liste fermée, la pile est présente pour l'erreur interne et absente pour les deux refus, aucune valeur essayée n'y figure.
- Le seuil se vérifie en le dépassant : une règle à cinq refus en dix minutes se teste avec six requêtes, pas à l'intuition.
- L'échec d'authentification survient dans une dépendance, avant la route : chaque événement se journalise là où la décision est prise.
- Une alerte qu'on n'a jamais vue se déclencher n'est pas une alerte, c'est une intention.

---

## Ce que le module précédent a déjà posé

- Déjà en place : un middleware qui ouvre et ferme chaque requête, un formateur qui rend une ligne JSON, un identifiant de corrélation propagé, une liste de champs autorisés.
- Ce chapitre ajoute cinq choses : un champ motif, une pile quand il y en a une, le retour de l'identifiant dans X-Request-ID, la liste fermée des motifs, un événement nommé pour chacun des quatre cas.
- Le contrôle de propreté : chaque requête refusée laisse exactement deux lignes, une d'accès et une de sécurité.
- Sans ce contrôle, le compteur double et tous les seuils sont faux : une alerte posée à cinq refus se déclenche à trois.
- Relire dix lignes au hasard et raconter l'incident reste le meilleur contrôle de forme : si le récit manque, la ligne est incomplète.

---

<!-- _class: exercise -->

## Exercice du chapitre 10

Énoncé et corrigé : [exercice 16](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/10-journalisation-exceptions.md#10-exercices).

- 16\. Journaliser un refus sans fuite : l'événement du refus d'autorisation, les champs qu'il porte, et ce qui n'y figure pas.

---

## Le TP-04, en six familles

- Point de départ : le socle tagué `tp-03`, contrat inchangé, six défauts ouverts l'un après l'autre.
- Six familles à refermer : contrôle d'accès objet, propriétés exposées, injection, stockage des mots de passe, erreur interne rendue au client, donnée personnelle au journal.
- Une preuve par famille : requête et réponse, extrait de journal, et le test qui échoue avant puis passe après.
- Chaque correctif vient avec sa limite écrite, et le dépôt se relit sans vous demander comment.
- Énoncé : [TP-04, remettre en sécurité une API vulnérable](https://github.com/DiginamicAcademy/cours-owasp-applications-api/blob/main/11-TP-04-api-vulnerable.md)

---

<!-- _class: lead -->
<!-- _header: "" -->

# Ce qu'on emporte

- Une catégorie se cite avec son édition, et un rang n'est pas une gravité.
- Une autorisation se vérifie sur l'objet, dans la requête, jamais dans l'interface.
- Une valeur ne devient pas de la syntaxe : elle se lie, elle ne s'échappe pas mieux.
- Un mot de passe se hache lentement et salé ; une erreur se dit au client et se garde au serveur.
- La suite du parcours : Sécurité logicielle avec Python.
