[← Retour au TP-04](../11-TP-04-api-vulnerable.md) · [Sommaire](../Readme.md)

# Labo du TP-04 : six fautes à ouvrir, six correctifs à écrire

> **Ne pas déployer.** L'application que ce labo rend fautive est volontairement
> vulnérable. Son point d'entrée se lie à `127.0.0.1` et refuse au démarrage
> toute adresse de liaison qui ne serait pas locale. Elle ne contient aucun
> compte réel, aucune donnée personnelle et aucun secret exploitable. Elle ne
> s'expose sur aucun réseau, ni celui de la salle, ni celui d'un hébergeur, ni
> celui d'une machine de travail partagée.

## I. Ce que contient ce dossier

| Fichier | Famille | Ce que la faute fait |
| --- | --- | --- |
| `fautes/01-bola.patch` | A01, API1 : autorisation au niveau de l'objet | La lecture et la suppression d'une réservation ne vérifient plus son propriétaire |
| `fautes/02-proprietes.patch` | A01, API3 : autorisation au niveau des propriétés | Le schéma de sortie disparaît de deux lectures, et le jeton interne sort dans la réponse |
| `fautes/03-injection.patch` | A05 : injection | Le filtre de la liste des salles assemble sa requête en f-string |
| `fautes/04-mots-de-passe.patch` | A07, API2 : authentification | Le mot de passe est rangé et comparé en clair, sans bcrypt |
| `fautes/05-configuration.patch` | A02, API8 : configuration | Le message d'erreur interne rend la pile d'appels au client |
| `fautes/06-journal.patch` | A09 : journalisation | Le journal accepte le corps de la requête et y recopie le nom porté par la réservation |
| `verifier.sh` | les six | Joue six tests, un par famille, et nomme celle qui échoue |

Un correctif au sens de ce labo n'est pas un fichier à appliquer : c'est
l'annulation d'un patch. `git apply` ouvre la faute, `git apply -R` la referme.
Il n'y a donc pas de second jeu de patches à maintenir, et l'avant et l'après
sont le même code, au diff près.

## II. Ce que le labo est

Un point de départ reproductible. Le socle du parcours, repris au tag `tp-03`,
décrit une API de réservation de salles à deux ressources : `salle` et
`reservation`, six routes sans préfixe, une enveloppe d'erreur unique
`{code, message}` et trois codes métier, `salle_indisponible`,
`capacite_depassee`, `annulation_tardive`.

Les six fautes sont des dégradations réelles de ce socle, écrites comme un
développeur pressé les écrirait : le contrôle d'accès retiré d'une dépendance,
le schéma de sortie oublié sur un décorateur, une chaîne de format au milieu
d'un `text()`, un `import bcrypt` qui disparaît, `traceback.format_exc()` dans
le message, un champ ajouté à la liste des champs autorisés du journal.

La valeur du labo n'est pas dans la laideur du code. Chaque faute est plausible,
courte, et tient en une ou deux lignes de diff.

## III. Ce que le labo n'est pas

Ce n'est pas une seconde application à maintenir. Les six fautes vivent en
patchs, pas en branche : rien à resynchroniser quand le socle évolue, sinon le
contexte des diffs.

Ce n'est pas une couverture de l'OWASP Top 10. Six familles sur vingt
catégories, c'est le périmètre décidé. À la sortie du module, vous savez
reconnaître et corriger six choses, et vous savez nommer les quatorze autres
que vous ne savez pas encore traiter. La carte remplie au chapitre 02 sert
exactement à cela.

Ce n'est pas un banc d'essai de sécurité. Aucun analyseur statique, aucun scan
de dépendances, aucune campagne d'intrusion ne tourne ici. Les six tests
regardent un comportement, pas une qualité de code.

## IV. Poser le point de départ

Depuis la racine du dépôt applicatif, c'est-à-dire le dossier qui contient
`app/` et `labo/` :

```
git apply --check labo/fautes/01-bola.patch
git apply labo/fautes/01-bola.patch
```

`--check` ne modifie rien : il dit seulement si le patch s'applique. Un patch
qui ne s'applique pas signale que le fichier visé a changé depuis le tag
`tp-03`, et `git apply` n'écrit alors rien du tout. C'est le premier réflexe
avant d'ouvrir une faute.

Les six, d'un coup, dans l'ordre des familles :

```
git apply labo/fautes/01-bola.patch labo/fautes/02-proprietes.patch \
          labo/fautes/03-injection.patch labo/fautes/04-mots-de-passe.patch \
          labo/fautes/05-configuration.patch labo/fautes/06-journal.patch
```

L'ordre n'a pas d'importance : les six diffs touchent des hunks disjoints et
s'appliquent aussi bien ensemble qu'un par un. La vérification a été faite dans
les deux sens.

## V. Revenir en arrière

```
git apply -R labo/fautes/06-journal.patch
```

`-R` annule. Pour rendre le dépôt à son état d'origine d'un seul geste :

```
git checkout -- app
```

Cette dernière commande jette tout ce qui n'est pas commité sous `app/`, y
compris votre propre travail en cours. Elle sert à repartir du socle, pas à
nettoyer une correction à moitié écrite.

## VI. Vérifier, et lire la sortie

```
./labo/verifier.sh
```

Le script écrit ses six tests dans un dossier temporaire et les rejoue avec
`pytest` : il ne modifie rien dans le dépôt, et se relance autant de fois que
nécessaire. Quand les dépendances du projet ne sont pas dans l'environnement
Python courant, le dossier qui les contient se déclare :

```
LABO_DEPS=/chemin/vers/deps ./labo/verifier.sh
```

| Code de sortie | Signification |
| --- | --- |
| 0 | Les six tests passent : les six fautes sont refermées |
| 1 | Au moins un test échoue, et la ligne `FAILED` nomme la famille |
| 2 | `app/` est introuvable : le script n'a pas été lancé depuis la racine du dépôt |

Chaque test porte le nom de sa famille et un message qui dit ce qu'il a
observé, par exemple `lire l'objet d'autrui rend 200 au lieu de 404`. Ce
message est la seule sortie à lire pour savoir par où reprendre.

## VII. Le contrat attendu par les patchs et par les tests

Les patchs sont des diffs à contexte : ils s'appliquent sur le socle du tag
`tp-03`, à la ligne près. Les tests, eux, importent quatre points d'entrée.
Les voici, pour que la panne se diagnostique en une lecture plutôt qu'en dix.

| Point d'entrée | Ce que le test en attend |
| --- | --- |
| `app.main:app` | L'application FastAPI, avec ses six routes déjà montées |
| `app.repositories.session:get_session` | La dépendance de session, que le test remplace par sa propre base SQLite en mémoire |
| `app.securite:Appelant` et `app.securite:creer_jeton` | De quoi fabriquer les jetons des trois comptes du jeu semé |
| `app.services.comptes:creer_compte` et `verifier_mot_de_passe` | De quoi écrire un compte et relire ce qui a été rangé dans `empreinte` |

Le jeu semé est construit par les tests eux-mêmes : trois salles, trois comptes
et deux réservations. Aucune donnée réelle, aucun identifiant qui vaille
ailleurs. Les noms portés par les réservations sont des exemples, choisis pour
qu'un nom reconnaissable se retrouve dans une ligne de journal si la faute 06
est ouverte.

## VIII. Ce que la vérification ne dit pas

Un test vert ne prouve pas que le correctif est le bon. Il prouve qu'un
comportement observé a changé. Une route qui refuse tout, une réponse vide, un
journal muet font passer un test pour de mauvaises raisons. La preuve attendue
au rendu, requête et réponse, extrait de journal, est celle qui distingue les
deux cas : le script précède la relecture, il ne la remplace pas.

Le labo ne mesure pas non plus ce que le correctif laisse ouvert. Cette limite
se nomme dans le rapport de preuves, famille par famille.

Enfin, `labo/` ne se rend pas : il porte les fautes d'origine, et le laisser
dans un dépôt rendrait la relecture impossible. Le rendu contient le code
corrigé, les tests ajoutés et le rapport de preuves décrit au TP.
