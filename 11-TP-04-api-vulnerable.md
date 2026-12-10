[← Chapitre précédent](10-journalisation-exceptions.md) · [Sommaire](Readme.md) · [Chapitre suivant →](A-Glossaire-et-ressources.md)

# TP-04 - Remettre en sécurité une API vulnérable

> **Nature :** TP formatif, relecture en seconde passe · **Notation :** aucune · **Docker :** facultatif

> ⚠️ Ne pas déployer. L'application de ce TP est volontairement vulnérable. Elle se lie à `127.0.0.1`, refuse une adresse non locale au démarrage et ne contient aucun compte réel. Vous ne la publiez sur aucun réseau, vous ne la placez derrière aucun nom de domaine, et vous ne la branchez sur aucune base qui porte une donnée vivante.

## Objectifs

Le socle tagué `tp-03` est votre interface de programmation applicative (API) de réservation, industrialisée : six routes, une enveloppe de refus unique, des tests et un pipeline. Tout cela dit qu'elle répond juste. Rien ne dit ce qui arrive quand l'appelant ne joue pas le jeu : un identifiant qui n'est pas le sien, une valeur qui ferme une chaîne, un mot de passe rangé en clair, une réponse sans maximum. Ce TP remet ce socle dans l'état où six de ces défauts sont ouverts, et vous demande de les refermer un par un, avec une preuve par défaut.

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
| `demandeur` | texte | obligatoire, de 1 à 80 caractères |
| `effectif` | entier | obligatoire, supérieur ou égal à 1 |
| `salle_id` et `debut` | le couple des deux colonnes | unique : deux réservations ne partagent pas la même salle au même début |

Une salle porte plusieurs réservations, une réservation appartient à une seule salle. L'unicité du couple ne dit rien du recouvrement : deux réservations de la même salle peuvent se chevaucher sans partager leur début, et c'est le service qui refuse ce cas, avec le code `salle_indisponible`.

### B. Les six routes du socle

| Méthode | Route | Ce qu'elle fait | Succès | Refus |
| --- | --- | --- | --- | --- |
| `GET` | `/salles` | liste les salles | 200 | - |
| `POST` | `/salles` | crée une salle | 201 | 422 |
| `POST` | `/reservations` | réserve une plage dans une salle | 201 | 404, 409, 422 |
| `GET` | `/reservations/{reservation_id}` | lit une réservation | 200 | 404 |
| `DELETE` | `/reservations/{reservation_id}` | annule une réservation | 204 | 404, 409 |
| `GET` | `/salles/{salle_id}/reservations` | liste les réservations d'une salle | 200 | 404 |

Aucune route n'est préfixée. Les refus métier partagent une enveloppe à deux clés, `code` et `message`, et l'absence garde la clé `detail` seule, parce qu'une adresse qui ne mène nulle part n'est pas un refus du domaine. Les trois codes du socle sont `salle_indisponible`, `capacite_depassee` et `annulation_tardive` ; ce TP n'en modifie aucun, et les refus que les six familles ajoutent portent leur propre nom.

### C. Le cadre du labo

Le labo n'est pas une seconde application : c'est ce socle, plus six fautes. Certaines fautes demandent une route qui n'existe pas au contrat, une connexion pour la famille 3 et un import pour la famille 5, et c'est normal : une faute d'authentification ne se démontre pas sans route de connexion. `labo/README.md` porte l'inventaire des fichiers et des routes du labo, et c'est lui qui fait foi.

Trois dispositions ne se discutent pas, et elles sont déjà posées. Le serveur se lie à `127.0.0.1`, l'adresse de boucle locale, et refuse de démarrer sur une adresse non locale : un serveur qui écoute sur `0.0.0.0` est joignable depuis le réseau, et c'est exactement ce qu'on ne veut pas d'une application fautive. Le jeu semé ne contient aucun compte réel, et ses mots de passe sont fictifs, écrits dans le fichier de départ pour être remplacés. Le bandeau de ce sujet se retrouve dans le README du labo et dans celui de votre rendu.

Le jeu du labo porte trois salles, trois comptes et de quoi rendre visible une réponse non bornée. Il ne vient d'aucune base vivante et ne doit jamais en approcher une : la première règle de ce TP n'est pas technique, elle est de ne pas exposer ce que vous fabriquez.

<a id="tp-04-ii-le-point-de-départ"></a>

## II. Le point de départ

Le labo se construit à l'envers, et c'est ce qui garantit que la version fautive et la version corrigée sont le même code. Six correctifs ont été écrits, puis appliqués à l'envers les uns après les autres : ce que vous recevez est ce que l'application était avant qu'on la répare.

### A. Six correctifs appliqués à l'envers

Un correctif inversé est un patch qui remet la faute. Il y en a un par famille, de `labo/fautes/01-bola.patch` à `labo/fautes/06-journal.patch`, et ils s'appliquent dans l'ordre de leur numéro. Le `01` porte le nom anglais de sa faute, BOLA (Broken Object Level Authorization), le contrôle d'accès au niveau de l'objet.

Deux noms du tableau sont des sigles, et ils se développent une fois pour toutes. Le sigle SSRF (Server-Side Request Forgery) désigne la requête que le serveur émet vers une destination choisie par le client. L'injection SQL (Structured Query Language, le langage d'interrogation des bases de données relationnelles) désigne une entrée qui devient une instruction pour la base.

Les codes `A01` à `A10` sont ceux du Top 10 de l'OWASP (Open Worldwide Application Security Project), millésime 2025, et les codes `API1` à `API10` ceux de son API Security Top 10, millésime 2023. Les deux millésimes comptent : un code ne désigne pas la même chose en 2021 et en 2025.

| Fichier | Famille | Codes | Chapitre |
| --- | --- | --- | --- |
| `01-bola.patch` | contrôle d'accès, objet et fonction | A01, API1, API3, API5 | 03 |
| `02` | injection dans la requête de base de données | A05 | 04 |
| `03` | authentification et stockage des mots de passe | A07, API2 | 06 |
| `04` | configuration exposée et comptes par défaut | A02, API8 | 07 |
| `05` | consommation de ressources et SSRF | API4, API7 | 09 |
| `06-journal.patch` | journalisation et conditions exceptionnelles | A09, A10 | 10 |

Les deux derniers noms de la colonne Fichier sont donnés en entier parce que ce sont les deux bornes de la série ; les quatre du milieu portent leur numéro et leur famille, et `labo/README.md` donne leur nom exact.

### B. Appliquer, vérifier, revenir

`labo/README.md` donne la commande d'application, celle du retour en arrière, et l'état attendu après chaque étape. Lisez-le avant d'appliquer : l'ordre compte, et un patch posé de travers laisse un dépôt à moitié fautif, plus difficile à lire qu'un dépôt intact.

`labo/verifier.sh` rejoue les six tests attendus, un par famille, et c'est lui qui rend le verdict. Votre propre campagne ne le remplace pas : elle peut être verte alors qu'une famille reste ouverte, si vous avez testé ce que vous avez corrigé au lieu de ce qui devait l'être.

> ⚠️ Le retour en arrière n'est pas le rendu. Remettre le dépôt dans son état d'avant les six correctifs inversés est le geste du labo, et il ne remplit pas le rapport de preuves, qui demande la faute nommée, la reproduction, le correctif et sa limite. Un rendu qui ne porte que le second état n'a rien à montrer, et un relecteur le voit en une minute.

### C. Les six tests attendus, en échec au départ

Sur un labo intact, les six tests échouent. Recopiez la sortie obtenue chez vous dans `preuves/` avant toute modification : c'est la moitié avant de chaque ligne du rapport, et c'est la seule pièce qu'on ne peut pas reconstituer après coup.

Un échec nomme une famille, pas une ligne de code. Le chapitre indiqué dans le tableau de la partie II.A dit où se prend la décision à déplacer, et la trace, elle, ne le dit pas.

Une sortie verte obtenue trop tôt se vérifie. Un test qui passait avant votre correctif documente un comportement déjà juste ; il ne prouve rien de votre travail, et le confondre avec une preuve est le piège de tout ce TP.

<a id="tp-04-iii-les-six-familles-et-le-rapport-de-preuves"></a>

## III. Les six familles et le rapport de preuves

Six familles, six correctifs, six preuves. Le contrat de la partie A dit ce qui doit être vrai au rendu ; le rapport de la partie B dit comment vous le montrez, et surtout ce que chaque correctif laisse ouvert.

### A. Le contrat des six correctifs

Six lignes à cocher, une par famille. Ce qui est décrit comme ouvert l'est sur un labo appliqué et non corrigé ; ce qui est décrit comme attendu est ce que le test attendu, puis votre rapport, doivent établir, et l'affirmer ne suffit pas.

- [ ] **Contrôle d'accès** (`01`, A01, API1, API3, API5). Ouvert : un compte connecté lit et annule la réservation d'un autre, la création d'une salle ne regarde pas le rôle de l'appelant, et la réponse d'une réservation recopie tous les champs de la table. Attendu : `401` sans jeton, `404` sur la réservation d'un autre, `403` sur la création d'une salle pour un compte qui n'a pas le rôle de gestion, et un modèle de sortie qui n'énumère que les champs publics.
- [ ] **Injection dans la requête de base de données** (`02`, A05). Ouvert : le filtre de la route de liste assemble sa condition dans une chaîne, et une valeur qui ferme la chaîne rend des lignes que le filtre n'autorisait pas. Attendu : la condition est liée et jamais assemblée, une valeur qui n'est le nom d'aucune salle rend une liste vide, et la liste entière ne réapparaît pas. Retirer le filtre pour revenir au contrat du socle est admis, à condition de l'écrire dans le rapport.
- [ ] **Authentification et stockage des mots de passe** (`03`, A07, API2). Ouvert : la table des comptes range le mot de passe en clair, et la connexion rend trois réponses distinctes, `404` `compte_inconnu`, `401` `mot_de_passe_incorrect` et `403` `compte_desactive`, ce qui apprend à qui veut essayer quels comptes existent. Attendu : la colonne ne contient plus qu'une empreinte `$2b$`, obtenue par `bcrypt` avec un sel tiré par compte et un coût réglé, et un compte inconnu comme un mot de passe faux rendent la même réponse, même code et même message.
- [ ] **Configuration exposée et comptes par défaut** (`04`, A02, API8). Ouvert : la documentation automatique et le document qui la décrit sont servis en toutes circonstances, la politique CORS (Cross-Origin Resource Sharing, l'accès depuis une origine de navigateur) accepte n'importe quelle origine avec toutes les méthodes, et le jeu de démonstration sème un compte dont le mot de passe est écrit dans un fichier du dépôt. Attendu : la documentation ne répond plus hors d'un mode de démonstration, la politique n'admet qu'une liste fermée d'origines, et aucun compte de démonstration ne survit à un démarrage de production.
- [ ] **Consommation de ressources et SSRF** (`05`, API4, API7). Ouvert : la route qui liste les réservations d'une salle rend tout, quel qu'en soit le nombre, rien ne compte les requêtes d'un même client, et la route d'import récupère le fichier à l'adresse que le client fournit. Attendu : un maximum de taille de page que rien ne peut dépasser, un refus `429` au-delà du débit avec l'en-tête qui dit quand réessayer, et un import qui refuse avant tout appel une adresse hors d'une liste fermée ou classée locale au lien.
- [ ] **Journalisation et conditions exceptionnelles** (`06`, A09, A10). Ouvert : un refus d'autorisation ne laisse aucune trace, et une exception non prévue rend sa pile d'appels au client. Attendu : chaque refus laisse une ligne de journal qui porte l'horodatage, l'acteur et un identifiant de corrélation, aucune ligne ne contient de mot de passe, de jeton ni de corps de requête, et une exception rend au client un code et l'identifiant de corrélation, rien de plus.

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

Deux règles portent sur le contenu du rapport. Aucune preuve ne contient de secret, de jeton, de mot de passe ni de donnée personnelle : un mot de passe recopié dans un rapport est une fuite, même dans un dépôt privé, et même si le compte est fictif. Et une preuve se suffit à elle-même : sortie, requête ou trace, sans phrase qui l'annonce à sa place.

### C. Les cinq repères

Toutes les catégories ne se corrigent pas ici. Cinq d'entre elles sont lues, situées et laissées ouvertes, et c'est une décision du module, pas un oubli : elles demandent soit une infrastructure que la salle n'a pas, soit une conception qui se décide avant le code.

| Repère | Ce qu'il désigne | Où il se lit | Pourquoi il reste ouvert |
| --- | --- | --- | --- |
| A04 | défaillances cryptographiques | chapitre 08 | le mécanisme complet n'est pas de ce module, et un chiffrement ne s'improvise pas en atelier |
| A06 | conception non sécurisée | chapitre 05 | une exigence absente ne se corrige pas dans une route |
| API6 | accès non restreint à des flux métier sensibles | chapitre 05 | il demande une règle métier que le socle ne porte pas |
| API9 | mauvaise gestion de l'inventaire | chapitre 09 | il demande un inventaire d'environnements, qui vit hors du dépôt |
| API10 | usage non sûr d'API tierces | chapitre 09 | le labo n'appelle aucun service tiers |

Ces cinq lignes se situent dans la carte que le chapitre 02 fait remplir : la route du labo concernée, la propriété visée, ou la mention sans objet quand il n'y en a pas. Aucun correctif n'est demandé pour elles, et leur absence du rapport de preuves n'est pas un manque.

Facultatif, et sans effet sur la relecture : traiter API6 en proposition d'exigence, sans code, avec son seuil et le comportement attendu au-delà du seuil, et l'ajouter à la carte.

<a id="tp-04-iv-le-livrable"></a>

## IV. Le livrable

Le rendu est votre dépôt du socle, avec les six correctifs inversés appliqués puis corrigés. Vous ne repartez pas d'un projet neuf, vous ne changez pas de contrat, et vous ne supprimez pas le labo : il porte la preuve que votre correctif répond à la faute posée.

### A. Le dépôt corrigé

```text
mon-tp-api/
├── app/
├── labo/
│   ├── fautes/
│   ├── README.md
│   └── verifier.sh
├── preuves/
│   └── rapport-de-preuves.md
├── tests/
│   └── securite/
├── README.md
└── requirements.txt
```

Trois commandes doivent fonctionner depuis un clone neuf : l'installation des dépendances, la campagne de tests, et `labo/verifier.sh`. Les six tests attendus passent, votre campagne passe, et le serveur démarre sur `127.0.0.1` avec vos six correctifs en place.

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
- [ ] Chaque correctif est côté serveur. Preuve attendue : le fichier et la fonction cités dans la colonne Correctif, et aucun correctif qui tienne à un en-tête ou à une page.
- [ ] La famille de la journalisation a sa trace. Preuve attendue : un extrait de journal obtenu en provoquant un refus, avec ses trois champs, et l'absence de mot de passe et de jeton dans la ligne.
- [ ] Au moins quatre familles ont leur test de non-régression dans `tests/securite/`. Preuve attendue : la sortie de la campagne sur ce dossier, et le rouge obtenu quand vous retirez un correctif.
- [ ] Le rapport nomme une limite par famille. Preuve attendue : six phrases, une par ligne, qui nomment chacune un cas non couvert.
- [ ] Aucune preuve ne contient de secret, de jeton, de mot de passe ni de donnée personnelle. Preuve attendue : la recherche lancée sur `preuves/`, et son résultat vide.
- [ ] Les cinq repères sont situés dans la carte. Preuve attendue : la carte remplie, avec les cinq lignes et la mention sans objet là où elle vaut.
- [ ] Le dépôt se lance et se teste depuis un clone neuf. Preuve attendue : les trois commandes du README et leurs sorties, dans l'ordre.
- [ ] Le serveur refuse une adresse non locale au démarrage. Preuve attendue : la tentative sur `0.0.0.0` et le message de refus obtenu.
- [ ] Mon README dit comment appliquer et annuler les six correctifs, et il reprend le bandeau. Preuve attendue : les deux commandes recopiées telles qu'elles s'exécutent, et le paragraphe du bandeau.

---

[← Chapitre précédent](10-journalisation-exceptions.md) · [Sommaire](Readme.md) · [Chapitre suivant →](A-Glossaire-et-ressources.md)
