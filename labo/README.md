[← Retour au TP-04](../11-TP-04-api-vulnerable.md) · [Sommaire](../Readme.md)

# Labo du TP-04 : six fautes à ouvrir, six correctifs à écrire

> **Ne pas déployer.** L'application que ce labo rend fautive est volontairement
> vulnérable. Elle ne contient aucun compte réel, aucune donnée personnelle et
> aucun secret exploitable, et elle ne s'expose sur aucun réseau.

## I. Ce que contient ce dossier

| Fichier | Famille | Ce que la faute fait |
| --- | --- | --- |
| `fautes/01-bola.patch` | A01, API1 : autorisation au niveau de l'objet | La lecture et la suppression d'une réservation ne vérifient plus son propriétaire |
| `fautes/02-proprietes.patch` | A01, API3 : autorisation au niveau des propriétés | Le schéma de sortie disparaît de deux lectures, et le jeton interne sort dans la réponse |
| `fautes/03-injection.patch` | A05 : injection | Le filtre de la liste des salles assemble sa requête en f-string |
| `fautes/04-mots-de-passe.patch` | A07, API2 : authentification | Le mot de passe est rangé et comparé en clair, sans bcrypt |
| `fautes/05-configuration.patch` | A02, API8 : configuration | Le message d'erreur interne rend la pile d'appels au client |
| `fautes/06-journal.patch` | A09 : journalisation | Le journal accepte le nom porté par la réservation dans ses champs autorisés |
| `tests/test_labo_tp04.py` | les six | Six tests, un par famille, qui nomment l'attente et ce qu'ils ont observé |
| `verifier.sh` | les six | Rejoue les six tests et nomme la famille qui échoue |

Un correctif au sens de ce labo n'est pas un fichier à appliquer : c'est
l'annulation d'un patch. `git apply` ouvre la faute, `git apply -R` la referme.
Il n'y a donc pas de second jeu de patches à maintenir.

## II. Poser le point de départ

Le labo ne vit pas dans le dépôt de cours : il se pose à la racine d'un clone du
socle du parcours, au tag `tp-04`.

```
git clone https://github.com/DiginamicAcademy/socle-api-reservations.git socle
cd socle
git checkout tp-04
cp -r /chemin/vers/le/labo ./labo
```

Le clone porte `app/`, `tests/`, `pyproject.toml` et le `labo/` que vous venez de
copier. Le tag `tp-04` est l'état attendu à la sortie du TP-04 : deux ressources,
six routes, une authentification par jeton, deux rôles, une enveloppe de refus
`{code, message}` et trois codes métier, `salle_indisponible`,
`capacite_depassee`, `annulation_tardive`.

`git checkout tp-04` n'est pas facultatif : sur `main`, le socle a continué
d'avancer, et les patches sont des diffs à contexte, écrits pour ce tag.

## III. Ouvrir une faute, la refermer

Depuis la racine du clone :

```
git apply --check labo/fautes/01-bola.patch
git apply labo/fautes/01-bola.patch
```

`--check` ne modifie rien : il dit seulement si le patch s'applique. Un patch qui
ne s'applique pas signale que vous n'êtes pas sur le tag `tp-04`, et `git apply`
n'écrit alors rien du tout. C'est le premier réflexe avant d'ouvrir une faute.

Les six, d'un coup :

```
git apply labo/fautes/01-bola.patch labo/fautes/02-proprietes.patch \
          labo/fautes/03-injection.patch labo/fautes/04-mots-de-passe.patch \
          labo/fautes/05-configuration.patch labo/fautes/06-journal.patch
```

L'ordre n'a pas d'importance : les six diffs touchent des hunks disjoints et
s'appliquent aussi bien ensemble qu'un par un. La vérification a été faite dans
les deux sens.

Pour refermer une faute : `git apply -R labo/fautes/06-journal.patch`. Pour
rendre le dépôt à son état d'origine d'un seul geste :

```
git checkout -- app
```

Cette dernière commande jette tout ce qui n'est pas commité sous `app/`, y
compris votre propre travail en cours. Elle sert à repartir du socle, pas à
nettoyer une correction à moitié écrite.

## IV. Vérifier, et lire la sortie

```
./labo/verifier.sh
```

Le script rejoue `labo/tests/test_labo_tp04.py` avec `pytest` : il ne modifie
rien dans le dépôt, et se relance autant de fois que nécessaire. Quand les
dépendances ne sont pas dans l'environnement Python courant, le dossier qui les
contient se déclare :

```
LABO_DEPS=/chemin/vers/deps ./labo/verifier.sh
```

| Code de sortie | Signification |
| --- | --- |
| 0 | Les six tests passent : les six fautes sont refermées |
| 1 | Au moins un test échoue, et la ligne `FAILED` nomme la famille |
| 2 | `app/` est introuvable : le labo n'a pas été copié dans un clone du socle |

Chaque test porte le nom de sa famille et un message qui dit ce qu'il a observé,
par exemple `lire l'objet d'autrui rend 200 au lieu de 404`. Ce message est la
seule sortie à lire pour savoir par où reprendre.

## V. Le contrat attendu par les patchs et par les tests

Les patchs sont des diffs à contexte : ils s'appliquent sur le tag `tp-04`, à la
ligne près. Les tests, eux, importent cinq points d'entrée.

| Point d'entrée | Ce que le test en attend |
| --- | --- |
| `app.main:app` | L'application FastAPI, avec ses routes déjà montées |
| `app.repositories.session:get_session` | La dépendance de session, que le test remplace par sa propre base SQLite en mémoire |
| `app.securite:Appelant` et `app.securite:creer_jeton` | De quoi fabriquer les jetons des trois comptes du jeu semé |
| `app.services.comptes:creer_compte` et `verifier_mot_de_passe` | De quoi écrire un compte et relire ce qui a été rangé dans `empreinte` |
| `app.models.reservation:Reservation` | La table, avec ses deux champs internes, `nom_sur_place` et `jeton_annulation` |

Le jeu semé est construit par les tests eux-mêmes : trois salles, trois comptes
et deux réservations. Aucune donnée réelle, aucun identifiant qui vaille
ailleurs. Les noms portés par les réservations sont des exemples, choisis pour
qu'un nom reconnaissable se retrouve dans une ligne de journal si la faute 06
est ouverte.

## VI. Ce que la vérification ne dit pas

Un test vert ne prouve pas que le correctif est le bon. Il prouve qu'un
comportement observé a changé. Une route qui refuse tout, une réponse vide, un
journal muet font passer un test pour de mauvaises raisons. La preuve attendue au
rendu, requête et réponse, extrait de journal, est celle qui distingue les deux
cas : le script précède la relecture, il ne la remplace pas.

Le labo ne mesure pas non plus ce que le correctif laisse ouvert. Cette limite se
nomme dans le rapport de preuves, famille par famille.

Enfin, `labo/` ne se rend pas : il porte les fautes d'origine, et le laisser dans
un dépôt rendrait la relecture impossible. Le rendu contient le code corrigé, les
tests ajoutés et le rapport de preuves décrit au TP.
