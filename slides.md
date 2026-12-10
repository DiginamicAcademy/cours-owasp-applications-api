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

## Le rang n'est pas la gravité

- A03 Software Supply Chain Failures a le moins d'occurrences de l'échantillon 2025, et arrive troisième : le rang mêle fréquence, exploitabilité attendue et vote de la communauté.
- 3,73 % des applications testées portaient une faiblesse de A01 : une part d'échantillon déclaratif, ni une probabilité pour votre application, ni une fréquence d'attaque.
- Un code change de sens d'une édition à l'autre : A03 valait Injection en 2021. Citer un code sans son édition, c'est citer deux choses.
- Votre application n'est pas dans l'échantillon : le rang ouvre une discussion, il ne la classe pas.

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

## Où les listes se recouvrent

![h:220](assets/owasp-deux-referentiels.svg)

- A01 couvre ce que la liste API sépare en trois cases : l'objet, la propriété, la fonction.
- A05 Injection n'a plus de répondant API depuis 2023 ; SSRF a rejoint A01 et se lit en API7.
- Quatre catégories API n'ont aucun répondant web : API4, API6, API9, API10.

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

## Trois questions, un schéma

![h:220](assets/modele-menace-frontieres.svg)

- Que protège-t-on, contre qui, et jusqu'où va la confiance : trois questions, dans cet ordre.
- Un actif se nomme en service rendu ; "le serveur" ne décide de rien et ne se mesure pas.
- Trois acteurs suffisent : un compte ordinaire, un compte d'administration, un visiteur sans compte.
- Un catalogue n'est pas un modèle : il énumère ce qui peut arriver partout, le modèle choisit ce qui compte ici.
- Le scénario d'abus nomme l'usage et son effet, jamais la suite de gestes qui y conduit.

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
