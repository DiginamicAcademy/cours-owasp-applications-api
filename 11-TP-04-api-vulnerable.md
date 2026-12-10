[← Chapitre précédent](10-journalisation-exceptions.md) · [Sommaire](Readme.md) · [Chapitre suivant →](A-Glossaire-et-ressources.md)

# TP-04 - Remettre en sécurité une API vulnérable

> **Nature :** TP formatif, relecture en seconde passe · **Notation :** aucune · **Docker :** facultatif

> ⚠️ Ne pas déployer. L'application de ce TP est volontairement vulnérable. Elle se lie à `127.0.0.1`, refuse une adresse non locale au démarrage et ne contient aucun compte réel. Vous ne la publiez sur aucun réseau, vous ne la placez derrière aucun nom de domaine, et vous ne la branchez sur aucune base qui porte une donnée vivante.

## Objectifs

Le socle tagué `tp-03` est votre interface de programmation applicative (API) de réservation, industrialisée : six routes, une authentification par jeton, une enveloppe de refus unique, des tests et un pipeline. Tout cela dit qu'elle répond juste. Rien ne dit ce qui arrive quand l'appelant ne joue pas le jeu : un identifiant qui n'est pas le sien, un champ interne qui sort, une valeur qui ferme une chaîne, un mot de passe rangé en clair, une pile d'appels rendue au client. Ce TP remet ce socle dans l'état où six de ces défauts sont ouverts, et vous demande de les refermer un par un, avec une preuve par défaut.

À l'issue de ce TP, vous serez capable de :

- reconnaître, devant une requête qui réussit alors qu'elle ne devrait pas, laquelle des six familles est en cause ;
- appliquer un correctif côté serveur, à l'endroit où la décision se prend ;
- écrire le test qui échoue avant le correctif et passe après ;
- produire une preuve par famille, sortie de commande, requête et réponse, extrait de journal ;
- nommer la limite de chaque correctif, c'est-à-dire ce qu'il ne protège pas ;
- rendre un dépôt qu'un relecteur relance et rejoue sans vous demander comment.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. Le contexte](#tp-04-i-le-contexte)
- [II. Le point de départ](#tp-04-ii-le-point-de-départ)
- [III. Les six familles et le rapport de preuves](#tp-04-iii-les-six-familles-et-le-rapport-de-preuves)
- [IV. Le livrable](#tp-04-iv-le-livrable)
- [V. Auto-évaluation](#tp-04-v-auto-évaluation)

<a id="tp-04-i-le-contexte"></a>

## I. Le contexte

Une salle, une réservation : deux ressources suffisent à porter vos tests, votre pipeline et vos journaux, et ce sont les deux que ce TP remet en jeu. Le contrat ne bouge pas d'une ligne. Ce qui change est la question posée au service : non plus "répond-il juste", mais "à qui répond-il, et jusqu'où".

### A. Les deux ressources

Table `salle` :

| Colonne | Type | Contrainte |
| --- | --- | --- |
| `id` | entier | clé primaire, attribuée par la base |
| `nom` | texte | obligatoire, de 1 à 60 caractères |
| `capacite` | entier | obligatoire, de 1 à 500 |

Table `reservation` :

| Colonne | Type | Contrainte |
| --- | --- | --- |
| `id` | entier | clé primaire, attribuée par la base |
| `salle_id` | entier | clé étrangère vers `salle.id`, obligatoire |
| `debut` | horodatage | obligatoire, avec son décalage horaire |
| `fin` | horodatage | obligatoire, strictement postérieure à `debut` |
| `effectif` | entier | obligatoire, supérieur ou égal à 1 |
| `demandeur` | texte | identifiant du compte qui a posé la réservation |
| `nom_sur_place` | texte | nom porté sur la place, saisi par le demandeur |
| `jeton_annulation` | texte | jeton interne d'annulation, qui ne sort jamais du serveur |

Deux colonnes méritent un arrêt, et chacune décide d'une famille de fautes. `demandeur` porte l'identifiant du compte et non un nom libre : c'est cette colonne que le contrôle d'accès compare à l'appelant, et c'est par elle qu'un objet cesse d'appartenir à tout le monde. `jeton_annulation` est un champ de service, utile au serveur et sans intérêt pour un client : tout ce qui le fait sortir d'une réponse est une fuite, et la famille 2 ne parle que de lui.

Une salle porte plusieurs réservations, une réservation appartient à une seule salle. L'unicité du couple `salle_id` et `debut` ne dit rien du recouvrement : deux réservations de la même salle peuvent se chevaucher sans partager leur début, et c'est le service qui refuse ce cas.

### B. Les six routes et les refus

| Méthode | Route | Ce qu'elle fait | Succès | Refus |
| --- | --- | --- | --- | --- |
| `GET` | `/salles` | liste les salles, filtrées sur leur nom | 200 | - |
| `POST` | `/salles` | crée une salle | 201 | 401, 403, 422 |
| `POST` | `/reservations` | réserve une plage dans une salle | 201 | 401, 404, 409, 422 |
| `GET` | `/reservations/{reservation_id}` | lit une réservation | 200 | 401, 404 |
| `DELETE` | `/reservations/{reservation_id}` | annule une réservation | 204 | 401, 404, 409 |
| `GET` | `/salles/{salle_id}/reservations` | liste les réservations d'une salle | 200 | 401, 404 |

Aucune route n'est préfixée. Chaque route demande un jeton, porté dans l'en-tête `Authorization` : sans jeton, la réponse est `401`. Les comptes portent un rôle, `apprenant` ou `gestionnaire`, et une fonction réservée à la gestion se refuse en `403`.

Les refus métier partagent une enveloppe à deux clés, `code` et `message`, et l'absence garde la clé `detail` seule, parce qu'une adresse qui ne mène nulle part n'est pas un refus du domaine. Le socle porte trois codes, `salle_indisponible`, `capacite_depassee` et `annulation_tardive`, et ce TP n'en modifie aucun.

### C. Le cadre du labo

Le labo n'est pas une seconde application : c'est ce socle, plus six fautes. Il vit dans `labo/`, à côté de `app/`, et il ne s'exécute que sur votre poste. Le serveur se lie à `127.0.0.1`, l'adresse de boucle locale, et refuse de démarrer sur une adresse non locale : un serveur qui écoute sur `0.0.0.0` est joignable depuis le réseau, et c'est exactement ce qu'on ne veut pas d'une application fautive.

Le jeu semé ne contient aucun compte réel, et ses mots de passe sont fictifs, écrits dans le fichier de départ pour être remplacés. Les deux comptes d'apprenant et le compte de gestion qui s'y trouvent ne servent qu'à démontrer des refus, et un mot de passe de démonstration qui ressemble à un vrai est un incident qui attend son heure.

Le bandeau de ce sujet se retrouve dans `labo/README.md` et dans le README de votre rendu. La première règle de ce TP n'est pas technique : ce que vous fabriquez ici ne sort pas de la machine, et ne s'approche d'aucune base qui porte une donnée vivante.

<a id="tp-04-ii-le-point-de-départ"></a>

## II. Le point de départ

Le labo se construit à l'envers, et c'est ce qui garantit que la version fautive et la version corrigée sont le même code. Six correctifs ont été écrits, puis appliqués à l'envers les uns après les autres : ce que vous recevez est ce que l'application était avant qu'on la répare.

### A. Six correctifs appliqués à l'envers

Un correctif inversé est un patch qui remet la faute. Il y en a un par famille, dans `labo/fautes/`, et ils s'appliquent dans l'ordre de leur numéro. Le premier porte le nom anglais de sa faute, BOLA (Broken Object Level Authorization), le contrôle d'accès au niveau de l'objet.

Un nom du tableau se développe une fois pour toutes : l'injection SQL (Structured Query Language, le langage d'interrogation des bases de données relationnelles) désigne une entrée qui devient une instruction pour la base.

Les codes `A01` à `A10` sont ceux du Top 10 de l'OWASP (Open Worldwide Application Security Project), millésime 2025, et les codes `API1` à `API10` ceux de son API Security Top 10, millésime 2023. Les deux millésimes comptent : un code ne désigne pas la même chose en 2021 et en 2025.

| Fichier | Famille | Codes | Chapitre |
| --- | --- | --- | --- |
| `01-bola.patch` | contrôle d'accès au niveau de l'objet | API1 | 03 |
| `02-proprietes.patch` | propriétés exposées | API3 | 03 |
| `03-injection.patch` | injection dans la requête de base de données | A05 | 04 |
| `04-mots-de-passe.patch` | stockage des mots de passe | A07 | 06 |
| `05-configuration.patch` | erreur interne rendue au client | A10 | 10 |
| `06-journal.patch` | donnée personnelle au journal | A09 | 10 |

Le nom d'un fichier dit la famille telle que le labo la range ; la description de la partie III.A dit ce que la faute change dans le code, et c'est elle qui compte quand les deux ne se recouvrent pas exactement.

### B. Appliquer, vérifier, revenir

`labo/README.md` dit ce que contient chaque fichier, la commande qui applique les six patchs et le sens des codes de sortie de la vérification. Lisez-le avant d'appliquer : l'ordre compte, et un patch posé de travers laisse un dépôt à moitié fautif, plus difficile à lire qu'un dépôt intact.

Un patch appliqué se défait avec le même outil et l'option inverse, `git apply -R`. C'est le geste qui remet le dépôt dans son état d'origine, et c'est le seul usage qu'on en fait ici.

`labo/verifier.sh` rejoue les six tests attendus, un par famille, et c'est lui qui rend le verdict. Il se lance depuis la racine du dépôt, et si les dépendances ne sont pas dans l'environnement Python courant, le dossier qui les contient se déclare dans `LABO_DEPS` avant la commande.

Votre propre campagne ne remplace pas ce verdict. Elle peut être verte alors qu'une famille reste ouverte, si vous avez testé ce que vous avez corrigé au lieu de ce qui devait l'être.

> ⚠️ Le retour en arrière n'est pas le rendu. Remettre le dépôt dans son état d'avant les six correctifs inversés est le geste du labo, et il ne remplit pas le rapport de preuves, qui demande la faute nommée, la reproduction, le correctif et sa limite. Un rendu qui ne porte que le second état n'a rien à montrer, et un relecteur le voit en une minute.

### C. Les six tests attendus, en échec au départ

Sur un labo intact, les six tests échouent. Recopiez la sortie obtenue chez vous dans `preuves/` avant toute modification : c'est la moitié avant de chaque ligne du rapport, et c'est la seule pièce qu'on ne peut pas reconstituer après coup.

Un échec nomme une famille et une attente, pas une ligne de code. Le chapitre indiqué dans le tableau de la partie II.A dit où se prend la décision à déplacer, et la trace, elle, ne le dit pas.

Une sortie verte obtenue trop tôt se vérifie. La vérification constate qu'un comportement a changé, pas que le correctif est le bon : une route qui refuse toutes les réservations rend bien le `404` attendu, et n'a rien corrigé. C'est le rapport de preuves qui distingue les deux, et c'est pourquoi il demande une requête et sa réponse, pas seulement un verdict.

<a id="tp-04-iii-les-six-familles-et-le-rapport-de-preuves"></a>

## III. Les six familles et le rapport de preuves

Six familles, six correctifs, six preuves. Le contrat de la partie A dit ce qui doit être vrai au rendu ; le rapport de la partie B dit comment vous le montrez, et surtout ce que chaque correctif laisse ouvert.

### A. Le contrat des six correctifs

Six lignes à cocher, une par famille. Ce qui est décrit comme ouvert l'est sur un labo appliqué et non corrigé ; ce qui est décrit comme attendu est ce que le test attendu, puis votre rapport, doivent établir, et l'affirmer ne suffit pas.

- [ ] **Contrôle d'accès au niveau de l'objet** (`01-bola.patch`, API1). Ouvert : la dépendance qui charge une réservation rend l'objet dont l'identifiant est demandé, sans comparer `demandeur` à l'appelant, et n'importe quel compte connecté lit et annule donc la réservation d'un autre. Attendu : les deux routes rendent `404`, et non `403`, parce qu'un `403` confirmerait l'existence de la réservation ; la distinction entre les deux refus ne survit que dans le journal, qui garde la trace du refus.
- [ ] **Propriétés exposées** (`02-proprietes.patch`, API3). Ouvert : les deux routes de lecture ont perdu leur modèle de sortie déclaré, et la réponse suit désormais la table entière, `jeton_annulation` compris. Attendu : aucun champ non déclaré ne sort, ni sur le détail d'une réservation ni sur l'agenda d'une salle, et c'est le schéma de sortie qui le garantit, pas un nettoyage après coup.
- [ ] **Injection dans la requête de base de données** (`03-injection.patch`, A05). Ouvert : le filtre `q` de la liste des salles est assemblé dans une chaîne de format, et une valeur qui ferme la chaîne change la condition au lieu de rester une valeur. Attendu : la condition est liée ; une valeur qui n'est le nom d'aucune salle rend une liste vide, jamais la liste entière.
- [ ] **Stockage des mots de passe** (`04-mots-de-passe.patch`, A07). Ouvert : la colonne `empreinte` contient le mot de passe lui-même, et la vérification compare deux chaînes à l'identique. Attendu : la colonne porte une empreinte `bcrypt`, avec son sel et son coût, le bon mot de passe est accepté, un faux est refusé, et la comparaison passe par `bcrypt.checkpw`.
- [ ] **Erreur interne rendue au client** (`05-configuration.patch`, A10). Ouvert : le gestionnaire d'exception globale joint la pile d'appels au corps de la réponse, ce qui publie les chemins, les modules et la cause d'une panne. Attendu : un `500` porte l'enveloppe du socle, `code` et `message`, et rien de la cause ; la pile reste dans le journal, où elle sert.
- [ ] **Donnée personnelle au journal** (`06-journal.patch`, A09). Ouvert : la liste des champs autorisés au journal accepte `corps`, et le corps de requête arrive dans la trace, nom porté sur la place compris. Attendu : un refus métier journalise la décision, son code, la route, la cible et l'acteur, et jamais le contenu saisi ; la liste des champs autorisés est fermée et le reste.

### B. Le rapport de preuves

Le tableau tient sur une page : six lignes, sept colonnes, et il vit dans `preuves/rapport-de-preuves.md`. Il se lit sans ouvrir votre code, et c'est à cela qu'on reconnaît un rapport.

| Famille | Codes | Reproduction | Correctif | Preuve avant | Preuve après | Limite |
| --- | --- | --- | --- | --- | --- | --- |

Les sept colonnes, et ce que chacune porte :

- **Reproduction** : la requête ou la commande qui montre la faute sur un labo non corrigé, avec ce qu'elle rend. La reproduction décrit un mécanisme, elle ne fournit pas une chaîne d'attaque réutilisable.
- **Correctif** : la décision serveur déplacée ou ajoutée, en une phrase, avec le fichier qui la porte.
- **Preuve avant** et **preuve après** : deux sorties réelles, recopiées depuis votre poste, l'une avant le correctif et l'autre après.
- **Limite** : ce que le correctif ne protège pas, en une phrase, et il y a toujours quelque chose.

> 💡 Ce qu'est une preuve. Une sortie de commande, une requête et sa réponse, un extrait de journal, recopiés tels qu'ils sont sortis. Une sortie attendue écrite à la main n'en est pas une, et un rapport qui en contient une se lit comme un rapport faux, même quand le code est juste.

Deux règles portent sur le contenu du rapport. Aucune preuve ne contient de secret, de jeton, de mot de passe ni de donnée personnelle. Et la sixième famille rend cette règle délicate : sa preuve avant doit montrer le champ `corps` présent dans la ligne de journal, jamais le nom que ce champ portait, sans quoi la preuve devient la fuite qu'elle dénonce.

### C. Les cinq repères

Toutes les catégories ne se corrigent pas ici. Cinq d'entre elles sont lues, situées et laissées ouvertes, et c'est une décision du module, pas un oubli : elles demandent soit une infrastructure que la salle n'a pas, soit une conception qui se décide avant le code.

| Repère | Ce qu'il désigne | Où il se lit | Pourquoi il reste ouvert |
| --- | --- | --- | --- |
| A04 | défaillances cryptographiques | chapitre 08 | le mécanisme complet n'est pas de ce module, et un chiffrement ne s'improvise pas en atelier |
| A06 | conception non sécurisée | chapitre 05 | une exigence absente ne se corrige pas dans une route |
| API6 | accès non restreint à des flux métier sensibles | chapitre 05 | il demande une règle métier que le socle ne porte pas |
| API9 | mauvaise gestion de l'inventaire | chapitre 09 | il demande un inventaire d'environnements, qui vit hors du dépôt |
| API10 | usage non sûr d'API tierces | chapitre 09 | le labo n'appelle aucun service tiers |

Deux chapitres ne posent aucune faute au labo : la configuration exposée et la consommation de ressources. Leurs catégories se situent dans la carte au même titre que les cinq repères, et le labo ne les met pas à l'épreuve : c'est une limite du labo, pas une invitation à les ignorer.

Ces cinq lignes se situent dans la carte que le chapitre 02 fait remplir : la route du labo concernée, la propriété visée, ou la mention sans objet quand il n'y en a pas. Aucun correctif n'est demandé pour elles, et leur absence du rapport de preuves n'est pas un manque.

Facultatif, et sans effet sur la relecture : traiter API6 en proposition d'exigence, sans code, avec son seuil et le comportement attendu au-delà du seuil, et l'ajouter à la carte.

<a id="tp-04-iv-le-livrable"></a>

## IV. Le livrable

Le rendu est votre code corrigé, les tests que vous ajoutez et le rapport de preuves. Vous ne repartez pas d'un projet neuf, vous ne changez pas de contrat, et vous ne modifiez pas `labo/` : ce dossier porte les fautes d'origine, il ne fait pas partie de ce que vous corrigez, et le toucher rend la vérification muette.

### A. Le dépôt corrigé

```text
cours-owasp-applications-api/
├── app/
├── preuves/
├── tests/
│   └── securite/
├── labo/                 à laisser tel quel
├── Readme.md
└── requirements.txt
```

Les chapitres du cours restent à la racine, vous n'y touchez pas. Trois commandes doivent fonctionner sur une copie fraîche de votre dépôt : l'installation des dépendances, la campagne de tests, et `labo/verifier.sh`. Les six tests attendus passent, votre campagne passe, et le serveur démarre sur `127.0.0.1` avec vos six correctifs en place.

Les tests que vous écrivez vous-même vivent dans `tests/securite/`, un fichier par famille corrigée. Ils ne remplacent pas les six tests attendus : ils prouvent que la correction tient, et ils repassent au rouge si quelqu'un la retire.

### B. Le rapport et sa place

`preuves/rapport-de-preuves.md` porte, dans cet ordre : la sortie initiale de `labo/verifier.sh`, le tableau des six lignes rempli, et la carte des cinq repères. Rien d'autre, et surtout pas un journal de vos essais : un rapport se relit, il ne se déroule pas.

La colonne des limites est celle qu'on saute, et c'est celle qui distingue un rendu réfléchi d'un rendu complet. Un correctif dont on ne sait pas dire ce qu'il ne couvre pas est un correctif qu'on croit plus solide qu'il n'est.

### C. Le README du rendu

Il se lit par quelqu'un qui n'était pas là, et il répond à cinq questions : ce qu'est le projet et d'où il part ; comment appliquer les six correctifs inversés et comment revenir à l'état du socle ; comment lancer le serveur, sur quelle adresse, et pourquoi cette adresse est locale ; comment lancer les tests et la vérification du labo ; ce qui est facultatif, et son état chez vous.

Il reprend le bandeau : application volontairement vulnérable, aucune exposition réseau, aucun compte réel.

### D. Comment votre rendu sera relu

| Ce qui est regardé | Ce qui le montre |
| --- | --- |
| Les six familles | chaque ligne du rapport porte une reproduction, un correctif et deux sorties réelles |
| Le côté serveur | aucun correctif ne vit dans un en-tête, une page ou un réglage de client |
| La preuve avant | la sortie d'échec est réellement antérieure au correctif, et elle montre l'échec |
| Les limites | une phrase par famille, et elle nomme un cas que le correctif ne couvre pas |
| Les tests de non-régression | au moins quatre familles en ont un, et il repasse au rouge quand le correctif est retiré |
| Les repères | les cinq lignes sont situées dans la carte, avec la mention sans objet là où elle vaut |
| Le lancement | le dépôt se lance et se teste depuis un clone neuf, sans intervention extérieure |
| Le README | il dit comment appliquer et annuler les correctifs, et il reprend le bandeau |
| Le cadre de sécurité | l'adresse de liaison est locale, le démarrage refuse le reste, aucun compte réel |

<a id="tp-04-v-auto-évaluation"></a>

## V. Auto-évaluation

Avant de rendre, cochez, et nommez la preuve de chaque ligne. Une case cochée sans pièce ne trompe que vous, et un relecteur la voit en une minute.

- [ ] Les six tests de `labo/verifier.sh` passent. Preuve attendue : la sortie complète de la commande, ses six verdicts au vert, recopiée sous la sortie initiale du rapport.
- [ ] Chaque famille a sa ligne remplie, sans case vide. Preuve attendue : le tableau des six lignes, colonnes reproduction, correctif, preuve avant, preuve après et limite.
- [ ] La preuve avant est antérieure au correctif et montre l'échec. Preuve attendue : la requête et la réponse obtenues sur le labo non corrigé, avec le code de statut et le corps.
- [ ] La réservation d'un autre compte est inaccessible. Preuve attendue : la lecture et l'annulation du même identifiant avec un autre jeton, et les deux `404` obtenus.
- [ ] Aucune réponse de lecture ne porte de champ interne. Preuve attendue : le corps d'un détail et d'un agenda, recopiés, sans `jeton_annulation` dans les clés.
- [ ] Le filtre de la liste des salles ne change pas la condition. Preuve attendue : la requête dont le filtre n'est le nom d'aucune salle, et la liste vide obtenue.
- [ ] La colonne `empreinte` ne contient plus de mot de passe. Preuve attendue : la valeur enregistrée pour un compte créé, son préfixe d'empreinte, et les deux vérifications, la bonne et la fausse.
- [ ] Une panne ne publie rien de l'application. Preuve attendue : la réponse d'erreur interne obtenue, ses deux clés, et l'absence de pile et de chemin de fichier.
- [ ] Le journal d'un refus ne porte pas le contenu saisi. Preuve attendue : l'extrait de journal d'un refus métier, qui montre les champs autorisés et le champ du corps absent, sans recopier le nom.
- [ ] Au moins quatre familles ont leur test de non-régression dans `tests/securite/`. Preuve attendue : la sortie de la campagne sur ce dossier, et le rouge obtenu quand vous retirez un correctif.
- [ ] Le rapport nomme une limite par famille. Preuve attendue : six phrases, une par ligne, qui nomment chacune un cas non couvert.
- [ ] Aucune preuve ne contient de secret, de jeton, de mot de passe ni de donnée personnelle. Preuve attendue : la recherche lancée sur `preuves/`, et son résultat vide.
- [ ] Les cinq repères sont situés dans la carte. Preuve attendue : la carte remplie, avec les cinq lignes et la mention sans objet là où elle vaut.
- [ ] Le dépôt se lance et se teste depuis un clone neuf. Preuve attendue : les trois commandes du README et leurs sorties, dans l'ordre.
- [ ] Le serveur refuse une adresse non locale au démarrage. Preuve attendue : la tentative sur `0.0.0.0` et le message de refus obtenu.
- [ ] Mon README dit comment appliquer et annuler les six correctifs, et il reprend le bandeau. Preuve attendue : les deux commandes recopiées telles qu'elles s'exécutent, et le paragraphe du bandeau.

---

[← Chapitre précédent](10-journalisation-exceptions.md) · [Sommaire](Readme.md) · [Chapitre suivant →](A-Glossaire-et-ressources.md)
