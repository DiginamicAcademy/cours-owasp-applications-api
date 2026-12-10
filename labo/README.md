[← Retour au TP-04](11-TP-04-api-vulnerable.md) · [Sommaire](Readme.md)

# Labo du TP-04

Ce dossier ouvre six défauts dans le socle applicatif, un par famille, et fournit
le script qui vérifie qu'ils sont refermés. Il sert au formateur pour poser le
point de départ, et à l'apprenant pour savoir où il en est sans relire son propre
code.

> ⚠️ Application volontairement vulnérable. Le socle du labo se lie à `127.0.0.1`
> et ne contient aucune donnée réelle. Ne le publiez sur aucun réseau.

## Ce que contient le dossier

| Fichier | Rôle |
| --- | --- |
| `fautes/01-bola.patch` | Contrôle d'accès au niveau objet : la propriété de l'objet n'est plus vérifiée |
| `fautes/02-proprietes.patch` | Propriétés renvoyées sans filtre : un champ interne sort dans la réponse |
| `fautes/03-injection.patch` | Une valeur d'entrée ferme la chaîne et change la requête |
| `fautes/04-mots-de-passe.patch` | Mot de passe rangé et comparé en clair |
| `fautes/05-configuration.patch` | Documentation ouverte et réponse sans maximum |
| `fautes/06-journal.patch` | Le journal accepte un champ libre et recopie le corps de la requête |
| `verifier.sh` | Six tests, un par famille, plus le rapport de sortie |

Les six correctifs d'origine sont ceux du socle corrigé. Chaque patch écrit en
sens inverse : l'appliquer **ouvre** la faute, il ne la ferme pas.

## Poser le point de départ

Depuis la racine du dépôt applicatif, c'est-à-dire le dossier qui contient `app/` :

```
for p in labo/fautes/*.patch; do git apply "$p"; done
```

Puis lancer la vérification. Elle doit échouer et nommer les six familles :

```
./labo/verifier.sh
```

Si les dépendances du projet ne sont pas dans l'environnement Python courant,
déclarer le dossier qui les contient :

```
LABO_DEPS=/chemin/vers/deps ./labo/verifier.sh
```

## Pendant le travail

Le script s'exécute autant de fois que nécessaire. Il ne modifie rien : il copie
le dépôt dans un dossier temporaire, y écrit ses six tests et les rejoue. Sa
sortie nomme chaque famille encore ouverte.

| Code de sortie | Signification |
| --- | --- |
| 0 | Les six tests passent, les six défauts sont refermés |
| 1 | Au moins un test échoue, le nom de la famille est affiché |
| 2 | L'arborescence `app/` est introuvable : le script n'a pas été lancé au bon endroit |

## Ce que le script ne dit pas

Il vérifie qu'un comportement a changé, pas que le correctif est le bon. Un test
peut passer pour une mauvaise raison : une route qui refuse tout, une réponse
vide, un journal muet. La preuve attendue au rendu, requête et réponse, extrait
de journal, est celle qui distingue les deux cas. Le script ne remplace pas la
relecture, il la précède.

Il ne couvre pas non plus la septième famille : ce que le correctif laisse
ouvert. Cette limite se nomme dans le rapport de preuves, famille par famille.

## Rendre son travail

Le dossier `labo/` n'est pas à rendre. Il porte les fautes d'origine : le laisser
dans le dépôt rendrait la relecture impossible. Le rendu contient le code corrigé,
les tests ajoutés et le rapport de preuves décrit au TP.
