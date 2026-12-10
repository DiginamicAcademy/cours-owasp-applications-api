[← Chapitre précédent](01-owasp-et-impact.md) · [Sommaire](Readme.md) · [Chapitre suivant →](03-controle-acces.md)

# 02 - Lire l'OWASP Top 10 2025 et l'API Security Top 10 2023

## Objectifs

Le chapitre précédent a installé OWASP (Open Worldwide Application Security Project) comme
producteur de documents publics, et retiré l'idée qu'une liste soit un label. Il reste à
ouvrir celle qu'on cite le plus, et à constater qu'elle est deux : un Top 10 pour les
applications web, un autre pour les interfaces de programmation d'application (API). Vingt
intitulés en tout, dont six familles seulement passeront en atelier.

À l'issue de ce chapitre, vous serez capable de :

- nommer les dix catégories de 2025 et les dix de 2023, sans mélanger les millésimes ;
- expliquer pourquoi deux référentiels coexistent pour une même famille de menaces ;
- apparier une catégorie web à une catégorie API, et dire ce que l'appariement laisse dehors ;
- traduire une catégorie en propriété qu'un test peut contredire ;
- situer les six familles travaillées en atelier et les cinq catégories qui restent des repères.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. Les dix catégories de 2025](#02-i-les-dix-catégories-de-2025)
- [II. Les dix catégories API de 2023](#02-ii-les-dix-catégories-api-de-2023)
- [III. Correspondances et différences](#02-iii-correspondances-et-différences)
- [IV. De la catégorie à une propriété vérifiable](#02-iv-de-la-catégorie-à-une-propriété-vérifiable)
- [V. La carte des vingt catégories du labo](#02-v-la-carte-des-vingt-catégories-du-labo)
- [Exercices](#02-exercices)

<a id="02-i-les-dix-catégories-de-2025"></a>

## I. Les dix catégories de 2025

Une liste de dix titres ne s'apprend pas, elle se consulte. Ce qui se retient est sa
structure : dix codes, un ordre qui a bougé depuis l'édition précédente, et des intitulés dont
le sens n'est garanti que pour un millésime donné. Lire correctement cette liste commence
donc par savoir de quelle édition on parle.

> ℹ️ Millésime cité. Les deux listes de ce chapitre ont été relevées le 10 décembre 2026 à
> leur adresse de publication, <https://owasp.org/Top10/2025/> et
> <https://owasp.org/API-Security/editions/2023/en/0x11-t10/>. L'adresse
> <https://owasp.org/Top10/>, sans année, redirige vers l'édition 2025 : un lien qui
> n'annonce pas de millésime cite donc 2025.

### A. La liste et son ordre

Les dix intitulés, dans l'ordre publié. La troisième colonne est une traduction, pas un titre
officiel : c'est l'intitulé anglais qui fait foi, et c'est lui qu'on retrouve dans un rapport
d'outil ou une fiche de vulnérabilité.

| Code | Intitulé publié | En français |
| --- | --- | --- |
| A01 | Broken Access Control | Contrôle d'accès défaillant |
| A02 | Security Misconfiguration | Configuration de sécurité défaillante |
| A03 | Software Supply Chain Failures | Chaîne d'approvisionnement logicielle |
| A04 | Cryptographic Failures | Défaillances cryptographiques |
| A05 | Injection | Injection |
| A06 | Insecure Design | Conception non sécurisée |
| A07 | Authentication Failures | Authentification défaillante |
| A08 | Software or Data Integrity Failures | Intégrité des logiciels ou des données |
| A09 | Security Logging and Alerting Failures | Journalisation et alerte de sécurité |
| A10 | Mishandling of Exceptional Conditions | Conditions exceptionnelles mal traitées |

L'édition 2025 est la huitième du nom. Deux catégories y apparaissent sous un intitulé neuf :
Software Supply Chain Failures, qui élargit Vulnerable and Outdated Components de 2021, et
Mishandling of Exceptional Conditions, qui n'existait pas. Une fusion s'y opère en même temps :
SSRF (Server Side Request Forgery), catégorie autonome en 2021, rejoint Broken Access Control.

Un code n'est donc pas un identifiant stable. A03 ne désigne pas la même chose en 2021 et en
2025, et A01 a grossi d'un sujet. La table de passage de la section III chiffre ce décalage,
parce qu'il est la première cause d'erreur quand on relit un rapport de 2022 avec la liste de
2025 sous les yeux.

Les dix intitulés disent la famille, pas le défaut. Ce que chacune recouvre tient pourtant en
deux lignes, le mécanisme et la contre-mesure qui le ferme, et ces deux lignes suffisent à
décider si un constat de rapport concerne votre code ou son environnement.

| Code | Le mécanisme | La contre-mesure |
| --- | --- | --- |
| A01 | un objet ou une fonction atteint sans contrôle | condition dans la requête, refus par défaut, 403 ou 404 |
| A02 | un réglage par défaut resté ouvert | adresses fermées hors démonstration, test d'absence |
| A03 | une dépendance directe, transitive ou non figée | fichier de verrouillage, empreintes, inventaire rejoué |
| A04 | une donnée sensible en clair, ou mal protégée | TLS, hachage lent et salé, mode authentifié, clé hors du dépôt |
| A05 | une valeur de l'appelant devenue de la syntaxe | requête paramétrée, liste fermée, chemin résolu |
| A06 | une règle métier qui n'a jamais été écrite | modèle de menace, scénario d'abus, seuil assumé |
| A07 | une réponse qui distingue les cas, aucune limite | 401 unique, hachage lent, compteur par compte |
| A08 | un artefact reçu, tenu pour valide sans vérification | empreinte, signature, schéma d'entrée borné |
| A09 | l'incident ne laisse pas de ligne, ou rien ne se déclenche | quatre événements, seuil avec fenêtre, destinataire nommé |
| A10 | une capture trop large, ou une trace rendue au client | enveloppe stable, X-Request-ID, cause gardée côté serveur |

Ce tableau donne le geste, pas la démonstration. Les chapitres 03 à 10 reprennent chaque famille
une à une, avec le code, le test qui échoue avant et le journal qui laisse une trace.

### B. Ce que le classement mesure

Le rang n'est pas une note de gravité. L'édition 2025 se décrit comme guidée par les données
sans s'y soumettre : les catégories sont classées sur les données contribuées par des
testeurs, et deux d'entre elles peuvent être promues ou signalées par une enquête auprès de
la communauté.

Les données portent sur la prévalence, pas sur la fréquence : pour chaque année, le nombre
d'applications testées et le nombre d'applications où au moins une faiblesse de la catégorie
a été trouvée. Qu'une application porte quatre occurrences ou quatre mille ne compte pas dans
le calcul. Les données de cette édition couvrent 589 faiblesses élémentaires, plafonnées à
quarante par catégorie.

Un exemple montre pourquoi la notion de gravité ne tient pas. A04 Cryptographic Failures
apparaît dans 3,80 pour cent des applications testées, soit davantage que A01, et se classe
pourtant quatrième. A03 Software Supply Chain Failures a le moins d'occurrences dans les
données et prend la troisième place, parce qu'elle a été massivement citée par l'enquête et
que ses vulnérabilités publiées portent en moyenne les scores d'exploitabilité et d'impact les
plus élevés.

Le rang mesure donc une position dans un indice composite : prévalence observée,
exploitabilité et impact moyens des vulnérabilités publiées, et rattrapage par enquête pour
les risques que l'outillage ne sait pas encore tester. Il ne dit pas par quoi commencer chez
vous. Ce qui le dit est la carte de la section V, faite sur votre code et non sur la
population des applications du monde.

> 💡 Une catégorie sous-représentée n'est pas une catégorie rare. A09 Security Logging and
> Alerting Failures est structurellement absente des données de test, faute d'outil qui la
> mesure, et se maintient au classement par la seule enquête. Une liste bâtie sur des données
> dit aussi ce que l'outillage ne regarde pas.

<a id="02-ii-les-dix-catégories-api-de-2023"></a>

## II. Les dix catégories API de 2023

Une API n'expose, la plupart du temps, ni page, ni formulaire, ni session de navigateur : elle
publie des identifiants dans des chemins, des propriétés dans des corps de réponse et des
fonctions que personne ne voit. C'est ce que la seconde liste sépare et que la première
mélange. Comprendre pourquoi elles coexistent évite de choisir entre deux documents qui ne
traitent pas la même question.

### A. Un second référentiel, et pourquoi

L'OWASP API Security Top 10 est un projet distinct, dont l'édition 2023 est la deuxième après
celle de 2019. Sa documentation dit une chose simple : aucun de ces projets ne remplace un
autre, et qui travaille sur une application servie par une API gagne à lire les deux listes.

La raison est dans le découpage. La liste web classe des familles de faiblesses ; la liste API
classe des niveaux d'autorisation, trois exactement. L'objet est la ressource désignée par un
identifiant, et la question est de savoir si l'appelant a le droit de la lire. La propriété est
un champ de cette ressource, et la question est de savoir si l'appelant a le droit de le voir
ou de l'écrire. La fonction est l'opération elle-même, et la question est de savoir si le rôle
de l'appelant l'autorise.

Sur une page web, ces trois questions sont tenues ensemble par l'interface : un écran montre
un objet à un utilisateur identifié, avec les champs que l'écran a décidé de montrer, et sur
une opération que le menu a décidé d'afficher. Sur une API, les trois se séparent, parce que
rien n'empêche d'appeler une route qu'aucun écran n'expose.

### B. La liste et son ordre

| Code | Intitulé publié | En français |
| --- | --- | --- |
| API1 | Broken Object Level Authorization | Autorisation au niveau de l'objet |
| API2 | Broken Authentication | Authentification défaillante |
| API3 | Broken Object Property Level Authorization | Autorisation au niveau des propriétés de l'objet |
| API4 | Unrestricted Resource Consumption | Consommation de ressources non bornée |
| API5 | Broken Function Level Authorization | Autorisation au niveau de la fonction |
| API6 | Unrestricted Access to Sensitive Business Flows | Accès non borné aux flux métier sensibles |
| API7 | Server Side Request Forgery | Falsification de requête côté serveur |
| API8 | Security Misconfiguration | Configuration de sécurité défaillante |
| API9 | Improper Inventory Management | Gestion d'inventaire défaillante |
| API10 | Unsafe Consumption of APIs | Consommation non sûre d'API tierces |

L'ordre publié ne se lit pas comme une priorité de traitement. Les codes, eux, servent de
repères et se citent tels quels dans un compte rendu de test, à côté du nom de la route
concernée.

Cette liste a aussi changé de sens entre ses deux éditions, et le piège est du même ordre que
celui de la section I. API7 désignait Security Misconfiguration en 2019 et désigne SSRF en
2023 ; le sujet de la configuration, lui, est passé à API8, qui portait Injection en 2019.
API3 fusionne deux catégories de 2019, Excessive Data Exposure et Mass Assignment, en gardant
leur cause commune. API10 abandonne la journalisation, qui quitte la liste et reste couverte
côté web par A09.

<a id="02-iii-correspondances-et-différences"></a>

## III. Correspondances et différences

Les deux listes ne se traduisent pas l'une dans l'autre. Trois appariements tiennent, une
catégorie web n'a plus de répondant API, quatre catégories API n'ont aucun répondant web, et
un dernier cas a changé de camp en 2025. Cette section est celle qui se relit le plus tard,
quand un rapport mélange les codes de trois millésimes.

### A. Les familles qui se recouvrent

Trois appariements tiennent, et le quatrième constat est une absence, tout aussi instructive.

- A01 Broken Access Control et API1, API3, API5, puis API7 depuis 2025 : une seule case côté
  web, quatre côté API. La lecture web nomme la famille sans dire où le contrôle manque ; la
  lecture API distingue l'objet, la propriété, la fonction, et le cas du serveur qui va
  chercher une adresse, donc quatre correctifs différents.
- A02 Security Misconfiguration et API8 : même mot, même contenu, la configuration exposée.
  C'est l'appariement le plus directement traduisible des trois.
- A07 Authentication Failures et API2 : même sujet, la vérification de l'identité. La version
  API ajoute le jeton au mot de passe, la version web reste sur la connexion.
- A05 Injection : aucun répondant API. La liste API de 2019 en avait un, API8, et l'édition
  2023 l'a retiré. Une injection reste possible sur une API ; elle n'est plus nommée dans la
  liste qui prétend la couvrir.

Le coût de ces appariements est toujours le même : une case web regroupe ce qu'une case API
sépare, et la version web perd la précision qui rend un correctif actionnable. Inversement, la
version API présuppose un vocabulaire d'autorisation que la version web n'enseigne pas.

SSRF, enfin, a changé de camp : elle n'a plus de case propre depuis 2025, puisqu'elle rejoint
A01. API7 trouve donc un répondant web dans A01, alors qu'il répondait à A10 en 2021, et A10 a
changé de sujet au même moment.

### B. Ce que l'API ajoute

Quatre catégories API n'ont aucun répondant web, et ce sont elles qui justifient la seconde
liste.

API4 Unrestricted Resource Consumption : une page web coûte à peu près ce que son gabarit
coûte, alors qu'une API accepte une taille de page en paramètre et que rien ne borne le nombre
de pages demandées.

API6 Unrestricted Access to Sensitive Business Flows : un formulaire a un humain devant lui,
une API est faite pour être appelée par une machine. Le volume qui serait absurde à la main
est l'usage normal d'un client automatisé.

API9 Improper Inventory Management : une API expose davantage de routes qu'un site, plusieurs
versions en parallèle, et des environnements de test oubliés. La liste web n'a pas d'endroit
où loger l'inventaire.

API10 Unsafe Consumption of APIs : la liste web raisonne sur le code qu'on écrit, alors qu'une
réponse tierce est une entrée comme une autre, et qu'elle est souvent traitée avec moins de
méfiance qu'un corps de requête.

Fin de section, la table de passage sur les seuls codes qui ont changé de sens entre 2021 et
2025.

| Code | Sens en 2021 | Sens en 2025 |
| --- | --- | --- |
| A02 | Cryptographic Failures | Security Misconfiguration |
| A03 | Injection | Software Supply Chain Failures |
| A04 | Insecure Design | Cryptographic Failures |
| A05 | Security Misconfiguration | Injection |
| A06 | Vulnerable and Outdated Components | Insecure Design |
| A10 | Server Side Request Forgery (SSRF) | Mishandling of Exceptional Conditions |

A01 est le seul code qui garde son sujet. Trois autres changent d'intitulé sans changer de
fond : A07, qui était Identification and Authentication Failures ; A08, dont le and devient
or ; A09, où Monitoring devient Alerting pour insister sur l'alerte et non sur la seule
collecte.

> ⚠️ Un code ne se cite jamais sans son édition. Une note de 2022 qui écrit A03 parle
> d'injection ; la même note relue avec la liste 2025 parle de chaîne d'approvisionnement, et
> le lecteur qui ne vérifie pas corrige le mauvais défaut. La même prudence vaut pour API7 et
> API8 entre 2019 et 2023.

![Deux listes de dix cases, six traits entre les familles qui se recouvrent, et les quatre cases API sans répondant web isolées en bas : ce que chaque référentiel couvre, et ce qu'il laisse de côté.](assets/owasp-deux-referentiels.svg)

<a id="02-iv-de-la-catégorie-à-une-propriété-vérifiable"></a>

## IV. De la catégorie à une propriété vérifiable

Un intitulé ne se teste pas. Ce qui se teste est une phrase sur une route précise et un cas
précis, une phrase qui peut être fausse. Ce passage est le geste que les six ateliers
répètent, et c'est lui qui distingue un audit d'une lecture de liste.

### A. Un critère qui peut échouer

Une propriété vérifiable nomme trois choses : la route concernée, l'état de l'entrée, et ce
qu'on observe en sortie. La formulation tient en une phrase, et cette phrase doit pouvoir être
contredite par une seule requête.

Prenons la consultation d'une réservation. Une formulation qui ne vaut rien : l'application
est protégée contre les accès non autorisés. Aucun cas ne peut la contredire, aucune correction
ne peut la clore. Une formulation qui vaut : GET /reservations/{id} rend 404 à un appelant qui
n'est pas le demandeur de la réservation. Le cas passant est l'appelant propriétaire, qui
obtient 200 et ses propres champs ; le cas refusé est un second compte, qui obtient 404.

Le troisième terme de la phrase est souvent une absence, et une absence se vérifie aussi. Le
corps rendu par GET /salles/{id}/reservations ne contient pas le champ demandeur pour un
appelant qui n'est pas le demandeur de la ligne : c'est une propriété, elle a un cas passant
et un cas refusé, et elle se contrôle sur la clé du dictionnaire.

Le contrat d'erreur du labo offre un point d'observation commode. Une seule
enveloppe {code, message} répond à tous les refus, avec les codes salle_indisponible,
capacite_depassee et annulation_tardive pour les règles métier. Une propriété peut donc
affirmer le code rendu, et pas seulement le statut, ce qui la rend stable quand les messages
se reformulent.

### B. Ce qu'un scan automatique ne peut pas vérifier

Un outil trouve seul une partie des vingt catégories, et il faut savoir laquelle avant de lui
confier un dossier. Il voit les en-têtes absents ou permissifs, une dépendance connue comme
vulnérable, une documentation interactive restée ouverte, une politique d'origine trop large,
et des motifs grossiers dans le code comme une requête assemblée par interpolation.

Il ne voit pas l'absence d'un contrôle sur un objet. Distinguer une 404 d'une 200 fautive
suppose deux comptes, une ressource appartenant à l'un, et un modèle de qui peut voir quoi ;
un scanner peut le faire quand on le lui configure, et il ne l'invente jamais. Il ne voit pas
davantage qu'un champ de trop sort dans un corps de réponse correct, ni qu'une règle métier
manque, ni qu'un refus n'a laissé aucune trace dans le journal.

La conséquence est une répartition du travail, pas un classement des outils. Ce qu'un outil
trouve se corrige une fois et se surveille en continu, dans le pipeline. Ce qu'il ne trouve
pas se prouve par un test écrit à la main, sur deux comptes, et ce test devient la preuve que
le correctif tient.

<a id="02-v-la-carte-des-vingt-catégories-du-labo"></a>

## V. La carte des vingt catégories du labo

Vingt catégories, six familles, deux journées : personne ne corrige les vingt. La carte
ci-dessous dit, pour chaque catégorie, sa contrepartie dans l'autre liste et l'endroit où elle
se travaille. C'est le livrable de la séquence, et il se remplit sur votre code.

### A. Les six familles travaillées

Deux traitements possibles. En atelier, le défaut est reproduit sur le labo, corrigé, puis
prouvé par un test qui échouait avant. En repère, la catégorie est lue et située, sans
correction : elle demande une décision de conception, un inventaire ou un mécanisme qui
n'appartient pas à ce module.

| Code | Intitulé | Contrepartie | Traitement |
| --- | --- | --- | --- |
| A01 | Contrôle d'accès défaillant | API1, API3, API5, API7 | Atelier, chapitre 03 |
| API1 | Autorisation au niveau de l'objet | A01 | Atelier, chapitre 03 |
| API3 | Autorisation au niveau des propriétés | A01 | Atelier, chapitre 03 |
| API5 | Autorisation au niveau de la fonction | A01 | Atelier, chapitre 03 |
| A05 | Injection | sans objet en 2025 | Atelier, chapitre 04 |
| A06 | Conception non sécurisée | API6 | Repère, chapitre 05 |
| API6 | Accès non borné aux flux métier | A06 | Repère, chapitre 05 |
| A07 | Authentification défaillante | API2 | Atelier, chapitre 06 |
| API2 | Authentification défaillante | A07 | Atelier, chapitre 06 |
| A02 | Configuration de sécurité défaillante | API8 | Atelier, chapitre 07 |
| API8 | Configuration de sécurité défaillante | A02 | Atelier, chapitre 07 |
| A03 | Chaîne d'approvisionnement logicielle | sans objet | Atelier, chapitre 07 |
| A08 | Intégrité des logiciels ou des données | sans objet | Atelier, chapitre 07 |
| A04 | Défaillances cryptographiques | sans objet | Repère, chapitre 08 |
| API4 | Consommation de ressources non bornée | sans objet | Atelier, chapitre 09 |
| API7 | Falsification de requête côté serveur | A01 depuis 2025 | Atelier, chapitre 09 |
| API9 | Gestion d'inventaire défaillante | sans objet | Repère, chapitre 09 |
| API10 | Consommation non sûre d'API tierces | sans objet | Repère, chapitre 09 |
| A09 | Journalisation et alerte de sécurité | sans objet | Atelier, chapitre 10 |
| A10 | Conditions exceptionnelles mal traitées | sans objet | Atelier, chapitre 10 |

Six chapitres portent un atelier, et ils couvrent quinze catégories. Les cinq autres restent
des repères, et le tableau les nomme aussi clairement que les autres : une catégorie non
corrigée n'est pas une catégorie ignorée.

La colonne des contreparties se lit dans les deux sens. A01 renvoie à quatre codes API, et
chacun de ces quatre renvoie à A01 : la case web est plus large que chacune des cases API
qu'elle recouvre, jamais l'inverse.

### B. Les cinq repères et leur renvoi

A04 Défaillances cryptographiques se travaille au chapitre 08, en classification d'usages.
Choisir un algorithme, un mode ou une bibliothèque est une décision qui se prend avec un
spécialiste ; ce qui s'apprend ici est de reconnaître un mauvais usage à la lecture.

A06 Conception non sécurisée et API6 Accès non borné aux flux métier se lisent au chapitre 05.
Les deux portent sur une exigence absente plutôt que sur un code fautif, et aucun correctif
local ne les ferme : il faut une règle métier, un seuil, et quelqu'un pour l'assumer.

API9 Gestion d'inventaire et API10 Consommation non sûre d'API tierces se situent au
chapitre 09. API9 demande un état des versions et des hôtes exposés, API10 une validation des
réponses qui viennent d'ailleurs. Aucune des deux ne se voit sur une route du labo, et c'est
précisément la leçon : la moitié des vingt catégories ne porte pas sur une route.

<a id="02-exercices"></a>

## Exercices

### Exercice 3 - Remplir la carte

Le labo expose six routes : GET /salles, POST /salles, POST /reservations,
GET /reservations/{id}, DELETE /reservations/{id} et GET /salles/{id}/reservations. Deux
éléments s'y ajouteront dans les chapitres qui les traitent : une route de connexion et un
filtre de recherche sur le nom d'une salle.

1. reprenez le tableau de la section V et ajoutez-y deux colonnes, route concernée et
   propriété visée ;
2. remplissez les vingt lignes, en écrivant sans objet dans la colonne route quand la
   catégorie ne se voit sur aucune ;
3. pour les catégories qui se vérifient sur plusieurs routes, nommez celle où le défaut se voit
   le plus clairement, et dites pourquoi ;
4. comptez les lignes qui ne nomment aucune route précise, et dites ce que ce nombre apprend
   sur l'usage d'un Top 10.

<details>
<summary>Corrigé - Exercice 3</summary>

**1 et 2. La carte remplie.**

| Code | Route concernée | Propriété visée |
| --- | --- | --- |
| A01 | GET /reservations/{id} | Un appelant n'obtient que les réservations dont il est le demandeur |
| API1 | GET /reservations/{id} | L'identifiant demandé appartient à l'appelant, sinon 404 |
| API3 | GET /salles/{id}/reservations | Le corps ne porte que les champs utiles à l'appelant |
| API5 | GET /salles/{id}/reservations | La route est refusée en 403 hors du rôle autorisé |
| A05 | GET /salles avec un filtre de nom | Un nom contenant une apostrophe rend le même résultat que sans |
| A06 | POST /reservations | Un demandeur ne dépasse pas le nombre de réservations actives fixé par la règle |
| API6 | POST /reservations | Un même appelant ne crée pas un nombre non borné de réservations en une minute |
| A07 | POST de connexion | Deux échecs de nature différente rendent la même réponse |
| API2 | POST de connexion | Un compte inconnu et un mot de passe faux produisent le même code et le même corps |
| A02 | toutes les réponses | Aucune réponse ne contient de trace d'exécution ni la liste des routes |
| API8 | toutes les réponses | La documentation interactive n'est pas exposée |
| A03 | sans objet | Aucune dépendance installée n'est connue comme vulnérable |
| A08 | sans objet | L'artefact déployé correspond à l'empreinte publiée |
| A04 | sans objet | Aucun secret n'est stocké en clair dans le dépôt |
| API4 | GET /salles/{id}/reservations | La réponse est bornée et une demande de taille excessive est refusée |
| API7 | sans objet | Aucune adresse fournie par un client n'atteint un hôte hors liste |
| API9 | sans objet | Aucune version antérieure de l'API ne répond encore |
| API10 | sans objet | Une réponse tierce est validée avant d'être utilisée |
| A09 | toutes les routes | Un refus produit une ligne de journal avec l'identifiant de l'appelant |
| A10 | toutes les routes | Une erreur interne rend l'enveloppe {code, message} sans trace |

**3. La route où le défaut se voit le mieux.** Pour les quatre catégories d'accès, c'est
GET /reservations/{id} : une seule requête, un identifiant qui n'appartient pas à l'appelant,
et le défaut se lit dans le statut comme dans le corps. La liste des réservations d'une salle
est en revanche la seule route qui révèle API5, parce qu'un refus de fonction ne s'observe que
là où la fonction devrait être refusée. Pour les quatre catégories transversales, la route la
plus parlante est celle qui refuse ou qui échoue le plus tôt : GET /reservations/{id} pour A09,
puisqu'un refus doit y laisser une trace, et POST /reservations pour A10, puisqu'une règle
métier y lève une erreur.

**4. Le compte.** Dix lignes sur vingt ne nomment aucune route précise : six n'en désignent
aucune, et quatre se vérifient sur toutes les réponses. Ce sont celles qui portent sur le
projet, sur l'exploitation, ou sur un mécanisme absent du socle. Un Top 10 se lit donc à deux
niveaux, route par route pour la moitié qui touche le code, et vue d'ensemble pour l'autre
moitié. Confondre les deux mène à chercher une route pour chaque catégorie, puis à déclarer la
liste inapplicable.

</details>

### Exercice 4 - Croiser quatre catégories sur un cas

Le labo porte un défaut unique de consultation, et il s'énonce en une phrase : le contrôle
d'accès de la lecture repose sur le jeton seul. Un appelant authentifié consulte la réservation
de n'importe quel identifiant, et la liste des réservations de n'importe quelle salle, avec le
modèle de sortie pour seul format de réponse.

1. dites, en une phrase par catégorie, ce que chacune nomme dans ce défaut unique ;
2. dites quel correctif chacune appelle, sans écrire de code ;
3. après avoir corrigé le contrôle d'objet, quelles catégories restent ouvertes ?
4. écrivez la propriété vérifiable de la correction attendue sur les deux routes.

<details>
<summary>Corrigé - Exercice 4</summary>

**1. Ce que chaque lecture nomme.**

- A01 nomme la famille, et rien de plus : un contrôle d'accès manque. C'est exact et
  inactionnable, parce que la phrase ne dit ni sur quoi ni à quel niveau.
- API1 nomme le niveau de l'objet : l'identifiant du chemin n'est pas confronté au demandeur
  de la réservation.
- API3 nomme le niveau de la propriété : le corps rendu est le modèle complet, alors qu'une
  liste de salle n'a besoin que du début, de la fin et de l'identifiant de la salle.
- API5 nomme le niveau de la fonction : la liste d'une salle est ouverte à tout porteur de
  jeton, alors qu'elle devrait être refusée hors du rôle qui gère cette salle.

**2. Le correctif de chacune.** API1 demande de filtrer la requête sur le propriétaire, et de
répondre 404 quand l'identifiant demandé n'est pas celui de l'appelant. API3 demande un modèle
de réponse qui énumère les champs publics, un par route, au lieu du modèle de la table. API5
demande une autorisation de fonction, refusée par défaut, vérifiée avant d'atteindre le corps
de la route. A01 ne demande rien : une famille n'est pas un correctif, et c'est la raison pour
laquelle les trois autres existent.

**3. Ce qui reste ouvert.** Corriger API1 ferme l'accès à l'objet d'autrui, et laisse API3 et
API5 ouvertes : la liste d'une salle expose toujours les réservations de tous ses occupants
avec le nom de chacun, et reste appelable par n'importe quel jeton. Corriger API3 dans le même
mouvement laisse encore API5. L'ordre utile est donc la fonction, puis l'objet, puis la
propriété, du plus large au plus fin.

**4. Les deux propriétés.**

- GET /reservations/{id}, appelée par un compte qui n'est pas le demandeur de la réservation
  d'identifiant 41, rend 404 avec le code d'erreur prévu ; appelée par le demandeur, elle rend
  200 et ses propres champs.
- GET /salles/{id}/reservations, appelée par un compte sans le rôle de gestion, rend 403 ;
  appelée par un compte qui a le rôle, elle rend une liste dont chaque élément ne porte que
  l'identifiant de la salle, le début et la fin.

Les deux phrases peuvent être fausses, et c'est ce qui en fait des propriétés. Aucune des
quatre catégories ne s'écrit ainsi : elles nomment une famille de défauts, la propriété nomme
le cas qui la contredit.

</details>

---

[← Chapitre précédent](01-owasp-et-impact.md) · [Sommaire](Readme.md) · [Chapitre suivant →](03-controle-acces.md)
