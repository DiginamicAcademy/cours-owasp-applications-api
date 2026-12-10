[← Chapitre précédent](06-authentification-defaillante.md) · [Sommaire](Readme.md) · [Chapitre suivant →](08-cryptographie.md)

# 07 - Configuration, supply chain et intégrité

## Objectifs

Le chapitre précédent a traité de qui parle : un mot de passe haché, une réponse uniforme, un jeton vérifié. Reste ce que l'application accepte sans l'avoir écrit elle-même, ses réglages, les paquets qu'elle installe et les fichiers qu'elle tient pour bons. L'OWASP (Open Worldwide Application Security Project) place cette matière aux rangs 2 et 3 de son édition 2025, ce qui en fait la famille la plus lourde du parcours après le contrôle d'accès.

À l'issue de ce chapitre, vous serez capable de :

- repérer une configuration dangereuse sans en publier les valeurs ;
- distinguer une dépendance directe, une dépendance transitive et une dépendance figée ;
- inventorier une chaîne de dépendances et l'auditer sur un poste sans réseau ;
- expliquer ce qu'un artefact non vérifié permet, sans en construire l'exploitation ;
- brancher un contrôle de configuration dans le pipeline déjà en place.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. La configuration exposée](#07-i-la-configuration-exposée)
- [II. La chaîne d'approvisionnement](#07-ii-la-chaîne-dapprovisionnement)
- [III. Auditer sans réseau](#07-iii-auditer-sans-réseau)
- [IV. L'intégrité des logiciels et des données](#07-iv-lintégrité-des-logiciels-et-des-données)
- [V. Contrôler la configuration sans l'exposer](#07-v-contrôler-la-configuration-sans-lexposer)
- [Exercices](#07-exercices)

<a id="07-i-la-configuration-exposée"></a>

## I. La configuration exposée

Le code ne décide pas de tout. La même application, livrée avec deux fichiers de réglages différents, n'offre pas la même surface : elle publie ou non sa documentation, accepte ou non n'importe quelle origine, sème ou non un compte de démonstration. A02:2025 et API8:2023 portent le même intitulé, Security Misconfiguration, et l'édition 2025 du Top 10 note que toutes les applications examinées présentaient au moins une faute de cette famille.

### A. Debug, traces, documentation ouverte

Une application FastAPI publie trois adresses que personne n'a déclarées : `/docs`, `/redoc` et `/openapi.json`. La troisième est la plus bavarde des trois. Elle rend la description complète de l'interface, route par route et paramètre par paramètre, y compris celles qu'on croyait oubliées parce qu'aucun client ne les appelle.

```python
# app/main.py, version livrée telle quelle
from fastapi import FastAPI

app = FastAPI(title="API de réservation")
```

Sur cette version, `GET /openapi.json` rend le catalogue des six routes du socle, avec le schéma de chaque corps attendu et de chaque réponse. `/docs` affiche le même contenu sous forme de page, avec un bouton qui appelle les routes pour de vrai. Un auditeur qui cherche la surface d'une API n'a pas besoin de la deviner : elle est là, à jour, en JSON.

Le second défaut est voisin, et souvent livré par le même fichier. Le serveur de développement relancé à chaque écriture garde les traces d'exécution complètes : une exception non gérée rend une page qui nomme le fichier source, le numéro de ligne, la version de chaque bibliothèque présente dans la pile d'appels, et parfois la requête SQL envoyée. A02:2025 range ce cas sous CWE-489, Active Debug Code, et sous CWE-209, message d'erreur porteur d'information sensible.

Les deux se corrigent par un réglage, et non par une ligne retirée à la main.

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

Les trois paramètres valent `None` hors démonstration, et l'adresse rend alors 404 : la route n'existe plus, elle ne renvoie pas un refus poli. En démonstration, le réglage reste ouvert, parce que la documentation sert aussi à travailler. La fonction `creer_app` n'est pas un détail de style : elle rend l'application paramétrable, donc testable, ce dont la section V a besoin.

La classe de réglages, elle, n'est montrée nulle part ailleurs, et c'est pourtant elle qui décide de ce que l'application peut lire.

```python
# app/config.py
from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Reglages(BaseSettings):
    """Les seuls réglages que l'application lit de son environnement."""

    model_config = SettingsConfigDict(env_prefix="APP_")

    expose_docs: bool = False
    origines_admises: list[str] = Field(default_factory=list)
    adresse_interne: str | None = None
    jeu_de_demonstration: bool = False


reglages_du_processus = Reglages()
```

Le préfixe `APP_` n'est pas décoratif : il sépare les variables du service de celles du système, et une variable sans préfixe ne peut pas entrer par accident. Le défaut de chaque champ est la valeur sûre, celle qui vaut en production : la documentation est fermée, aucune origine extérieure n'est admise, aucune adresse interne n'est publiée, et le jeu de démonstration n'est pas chargé. Une démonstration ouvre ce qu'elle a besoin d'ouvrir, en construisant l'objet avec les valeurs qui la concernent.

Reste la trace. Une exception non gérée doit sortir dans l'enveloppe unique du parcours, `{"code": ..., "message": ...}`, et la pile d'appels doit rester du côté serveur, dans le journal. Le client reçoit un code et une phrase, l'exploitant reçoit de quoi corriger.

### B. En-têtes, CORS, comptes par défaut

CORS (Cross-Origin Resource Sharing) est la règle par laquelle un navigateur demande à un serveur quels sites ont le droit de lire ses réponses. Elle existe pour empêcher une page quelconque de lire, à l'insu du visiteur, les données d'un autre domaine. Une API qui la désarme ne protège plus rien dans le navigateur, quel que soit le soin mis au reste.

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

L'étoile sur les origines dit que tout site peut lire les réponses. L'étoile sur les méthodes et les en-têtes élargit encore : la surface offerte n'est plus le contrat, elle est l'ensemble de ce que le serveur sait faire. La policy correcte est une liste fermée, écrite dans la configuration, et jamais `*` hors démonstration.

```python
# app/main.py, origines et méthodes déclarées
app.add_middleware(
    CORSMiddleware,
    allow_origins=reglages.origines_admises,
    allow_methods=["GET", "POST", "DELETE"],
    allow_headers=["Content-Type"],
)
```

Les en-têtes de réponse sont la troisième moitié de ce réglage, et la plus oubliée. A02:2025 reproche au serveur de ne pas envoyer ses directives de sécurité, ou de les envoyer avec des valeurs qui ne protègent rien. La page API8 en donne un exemple qui se passe de commentaire : une réponse qui ne porte pas `Cache-Control` sur une conversation privée finit dans le cache du navigateur, donc lisible dans les fichiers de la machine par qui y accède ensuite.

```python
# app/main.py, deux directives qui ne coûtent rien
from fastapi import Request, Response


@app.middleware("http")
async def entetes_de_securite(requete: Request, suite) -> Response:
    reponse = await suite(requete)
    reponse.headers["X-Content-Type-Options"] = "nosniff"
    reponse.headers["Cache-Control"] = "no-store"
    return reponse
```

`no-store` sur une API qui rend des réservations n'est pas une perte : rien de ce qu'elle rend ne mérite d'être conservé par un intermédiaire, et une réservation annulée ne doit pas survivre dans un cache.

Le troisième défaut de cette famille ne se voit pas dans le code de l'application : il vient du jeu de données. Le labo sème des comptes et des réservations pour que la salle puisse travailler sans créer de données à la main. Déployé tel quel, le compte de démonstration survit, avec son mot de passe écrit dans le dépôt. A02:2025 le nomme explicitement : les comptes par défaut et leurs mots de passe restés actifs et inchangés.

> ⚠️ Une valeur de configuration ne se cite pas. Ni dans un test, ni dans un journal, ni dans un support de cours, fût-elle fictive : un extrait de fichier d'environnement recopié quelque part finit par être copié ailleurs, puis déployé. Ce chapitre nomme les réglages, jamais leurs valeurs.

<a id="07-ii-la-chaîne-dapprovisionnement"></a>

## II. La chaîne d'approvisionnement

Une API de six routes et trois dépendances déclarées installe, en réalité, une quarantaine de paquets. Chacun est du code que personne dans l'équipe n'a écrit, lu, ni choisi. A03:2025, Software Supply Chain Failures, s'occupe de ce fait : la moitié des répondants de l'enquête communautaire l'ont classée première, et sa portée dépasse maintenant les seuls composants vulnérables connus. En 2013, la même préoccupation s'appelait A9, Using Components with Known Vulnerabilities, et ne regardait que les versions fautives.

### A. Directe, transitive, figée

Une dépendance directe est celle qu'on écrit dans le fichier du projet. Une dépendance transitive est celle qu'une autre tire derrière elle : elle n'a été choisie par personne, et c'est précisément ce qui la rend facile à oublier. Une dépendance figée est une dépendance dont la version ne peut plus changer sans une écriture explicite.

| Ce qu'on regarde | Qui la choisit | Ce qu'une mise à jour déplace |
| --- | --- | --- |
| directe | l'équipe, nommément | une ligne déclarée dans le projet |
| transitive | une dépendance, jamais l'équipe | l'arbre entier, sans trace au contrat |
| figée | le fichier de verrouillage | rien tant que le verrou n'est pas régénéré |

La première question à poser à un projet n'est donc pas quelles bibliothèques il utilise, mais ce qui empêche deux installations d'aboutir au même contenu.

```toml
# pyproject.toml, bornes flottantes
[project]
dependencies = [
    "fastapi>=0.115",
    "sqlmodel>=0.0.22",
    "pytest>=8",
]
```

Avec ces bornes, deux postes installés à trois semaines d'intervalle ne posent pas les mêmes versions, et rien dans le dépôt ne dit laquelle des deux a servi. La correction ne consiste pas à écrire des versions exactes dans ce fichier : cela ne figerait que les dépendances directes, et l'arbre continuerait de bouger par en dessous. La correction est un fichier de verrouillage, régénéré à la demande et versionné avec le code.

```text
# requirements.txt, une entrée par paquet de l'arbre résolu
fastapi==0.115.6
    # via -r requirements.in
pydantic==2.10.3
    # via fastapi, sqlmodel
starlette==0.41.3
    # via fastapi
```

Le commentaire `# via` est la ligne la plus utile du fichier : il nomme celui qui tire chaque paquet, donc il sépare une dépendance choisie d'une dépendance subie. Le jour où une bibliothèque abandonnée apparaît dans cette colonne, on sait qui la traîne, et si on peut s'en passer.

Une dernière nuance change l'ordre des travaux. A03:2025 ne vise pas seulement les versions fautives : elle nomme CWE-1104, usage d'un composant tiers non maintenu, et CWE-1329, dépendance à un composant qui ne peut plus être mis à jour. Un paquet dont le dépôt n'a pas bougé depuis deux ans est un risque même sans avis ouvert, parce que le correctif du mois prochain n'existera pas. Aucun audit ne le verra : on ne publie pas d'avis pour un composant que plus personne ne corrige. Ce constat se fait à la lecture de l'inventaire, pas à l'exécution d'un outil.

Un verrou se relit en différence, et c'est là qu'il rend service. Un changement de version dans ce fichier apparaît comme une modification d'une ligne, relue dans la demande de fusion au même titre que le code : on voit qu'un paquet a bougé, lequel, et par qui il est tiré. Sans verrou, la même mise à jour arrive sans diff, à l'installation, sur une machine quelconque.

L'histoire récente de cette catégorie tient en deux dates. En 2019, la compromission de SolarWinds a touché environ dix-huit mille organisations par une mise à jour signée et légitime au moment où elle a été distribuée. En 2025, un ver de la chaîne npm a publié des versions malveillantes de paquets populaires, y a glissé un script qui s'exécute à l'installation, et s'est servi des jetons trouvés sur les machines des développeurs pour se propager, jusqu'à plus de cinq cents versions de paquets. Dans les deux cas, le défaut n'est pas dans le code de l'application : il entre par ce qu'elle installe.

![Le trajet d'une dépendance de la source au poste, les trois points où l'on peut vérifier quelque chose et ce qu'aucun des trois ne vérifie : un verrou dit ce qu'on installe, pas si c'est sûr.](assets/supply-chain-chaine.svg)

### B. Inventorier et surveiller

Un inventaire de composants est une liste datée de ce que l'application embarque : nom, version, empreinte, dépendance qui l'a tiré, date du relevé. A03:2025 en fait le premier geste de sa démarche de prévention, sous le nom de SBOM (Software Bill of Materials), et demande de le produire de façon centralisée plutôt que par projet.

`pip-audit` produit cet inventaire et l'audit dans le même passage. Ses formats de sortie incluent le JSON et le CycloneDX, ce dernier étant le format d'échange attendu par la plupart des outils d'inventaire.

```bash
python -m pip_audit -r requirements.txt -f cyclonedx-json -o sbom.json
```

Un inventaire n'a de valeur que s'il est rejoué : une liste de composants datée d'il y a six mois décrit une application qui n'existe plus. La veille se fait sur les trois bases publiques que la catégorie nomme, CVE (Common Vulnerabilities and Exposures), NVD (National Vulnerability Database) et OSV (Open Source Vulnerabilities), toutes consultables sans compte à créer. L'outil interroge à la place d'une personne ; la personne décide de l'ordre des mises à jour.

Un inventaire n'est pas un audit, et la confusion coûte cher. Le SBOM dit ce que le logiciel contient, il ne dit pas si ce contenu est dangereux : c'est le rapprochement avec une base d'avis qui le dit. Un inventaire publié sans rapprochement rassure sans rien garantir, ce qui est un état plus dangereux que l'absence d'inventaire, parce qu'il donne la contenance de la preuve.

Le bon moment pour le produire est la construction, pas la veille d'un rendez-vous. Un fichier `sbom.json` publié avec l'artefact décrit exactement ce qui a été construit ce jour-là, et il reste consultable quand la machine de construction a disparu. Produit à la demande, il décrit une installation, jamais un livrable.

<a id="07-iii-auditer-sans-réseau"></a>

## III. Auditer sans réseau

Un poste de travail n'a pas toujours d'accès à l'extérieur, et un poste d'intégration continue n'a pas toujours le droit de sortir. Le contrôle doit donc tenir dans deux situations : avec les services d'avis, et sans eux. La différence n'est pas une commodité, c'est une limite qu'il faut savoir nommer devant un commanditaire.

### A. Lire un fichier de verrouillage

Un fichier de verrouillage répond à quatre questions sans aucun outil, à la lecture seule. Combien de paquets l'arbre contient, laquelle de ces entrées est directe, quelle version exacte chaque paquet porte, et laquelle n'a pas d'empreinte.

```text
# requirements.txt, version exacte et empreinte
fastapi==0.115.6 --hash=sha256:...
pydantic==2.10.3 --hash=sha256:...
```

Les points de suspension remplacent ici une empreinte de soixante-quatre caractères hexadécimaux, que le fichier réel porte en entier. Leur présence n'est pas décorative : dès qu'une installation demande `--require-hashes`, pip refuse tout paquet dont la ligne n'en porte pas, ce qui transforme un fichier complet en garde-fou.

```bash
python -m pip install --require-hashes -r requirements.txt
```

Une entrée sans empreinte est donc une entrée à traiter, pas une entrée à ignorer. C'est le seul contrôle de cette section qui ne demande ni réseau, ni outil supplémentaire, ni droit particulier.

Sa limite compte autant que sa liste. Un fichier de verrouillage ne dit rien de la sûreté d'une version : un verrou parfaitement lisible peut figer un paquet vulnérable, et c'est l'objet de la section suivante. Il ne dit rien non plus de la maintenabilité : une version figée depuis deux ans est stable, ce qui n'est pas la même chose que rassurante.

### B. Une base d'avis locale, un rapport lisible

`pip-audit` interroge un service d'avis : l'API JSON de PyPI par défaut, ou OSV sur demande. Sur un poste isolé, cet appel échoue, et il échoue proprement : sans réponse du service, l'outil ne peut pas conclure qu'un paquet est sain. Un audit hors ligne ne remplace donc pas un audit connecté, il le prolonge.

```bash
python -m pip_audit -r requirements.txt
python -m pip_audit -r requirements.txt -s osv -f json -o audit.json
```

Les codes de sortie sont documentés et tiennent en deux lignes : `0` quand aucun avis connu ne touche l'arbre, `1` dès qu'un avis existe. C'est ce qui rend l'outil utilisable comme contrôle dans une chaîne d'intégration, et pas seulement comme rapport à lire.

Deux options méritent d'être connues avant de le brancher quelque part. `--no-deps` lui interdit de résoudre les dépendances, à condition que chaque ligne du fichier porte une version exacte : c'est la seule façon de garantir que l'audit porte sur l'arbre installé, et non sur un arbre recalculé au moment du contrôle. `--cache-dir`, lui, désigne un cache HTTP et non une base d'avis : il évite de redemander deux fois la même réponse, il ne permet pas d'en obtenir une première sans réseau. La distinction paraît technique, elle décide pourtant de ce qu'on peut promettre à un commanditaire dont la salle est fermée.

Deux formes de base locale rendent le contrôle possible sans réseau. La première est un export JSON produit sur un poste connecté, versionné à côté du code, et relu hors ligne. La seconde est un tableau tenu à la main pour les paquets que le projet utilise vraiment, dans lequel on écrit la version corrigée et non seulement le numéro d'avis.

```json
[
  {"paquet": "exemple-paquet", "affectees": "<2.0.1", "corrigee": "2.0.1"}
]
```

Le nom de paquet ci-dessus est fictif, et c'est volontaire : une base d'avis locale ne vaut que par sa date. Elle ne sait rien des avis publiés après sa dernière mise à jour, elle ne couvre que les paquets qu'on y a inscrits, et elle ne dira jamais qu'un paquet absent est sûr. Ce qu'elle trouve, elle le trouve sans réseau, ce qui est exactement le besoin d'une salle fermée.

La lecture d'un rapport est une compétence à part. Un audit de quarante lignes ne se compte pas, il se lit par colonne : le paquet, les versions touchées, la version corrigée. La troisième colonne décide de l'ordre des travaux, et la deuxième dit si le projet est concerné. Une ligne dont la version corrigée est déjà installée est un faux positif de lecture, pas une alerte.

<a id="07-iv-lintégrité-des-logiciels-et-des-données"></a>

## IV. L'intégrité des logiciels et des données

A08:2025, Software or Data Integrity Failures, reste huitième du classement et son nom s'est précisé : le "or" remplace le "and" de l'édition précédente. Son périmètre est plus bas que celui d'A03 : il ne s'agit plus de la chaîne entière, mais du moment où un artefact ou une donnée est reçu et tenu pour valide sans avoir été vérifié.

### A. Un artefact sans empreinte

Une empreinte, ou somme de contrôle, est le résultat d'une fonction de hachage appliquée au contenu d'un fichier. Elle change au moindre octet modifié, et deux fichiers différents ne la partagent pas.

```bash
sha256sum api-reservation-1.4.0.tar.gz
```

La valeur obtenue se compare à celle que l'éditeur publie à côté du fichier, sur sa page de publication. Deux empreintes différentes désignent deux contenus différents : le fichier téléchargé n'est pas celui qui a été publié. C'est ce qui arrête un miroir qui sert une autre version, un transfert tronqué, ou un fichier remplacé après publication.

Ce qu'une empreinte ne fait pas mérite d'être dit avant qu'on s'y fie. Elle ne dit rien de l'auteur du fichier, et elle ne protège pas contre celui qui contrôle à la fois le fichier et l'empreinte publiée. Elle répond à une seule question : ce contenu est-il celui qu'on m'a annoncé.

Dans le parcours, deux gestes créent le défaut. Installer une dépendance depuis une adresse sans empreinte, et l'installer depuis un dépôt Git qui suit une branche plutôt qu'un commit. Le second est le plus discret : la commande réussit tous les jours, et un jour elle installe autre chose.

Une empreinte couvre un fichier, donc un contenu, et elle ne dit rien de la façon dont ce contenu sera installé. Une roue Python et son archive source portent la même version et deux empreintes différentes : c'est le fichier réellement téléchargé qu'il faut comparer, pas la ligne de version du projet. C'est aussi pourquoi un fichier de verrouillage sérieux accepte plusieurs empreintes pour un même paquet, une par fichier publié.

### B. Ce qu'une signature prouve

Une signature ajoute la question que l'empreinte laisse ouverte : qui a produit ce contenu. Elle est produite avec une clé privée que seul l'éditeur détient, et se vérifie avec la clé publique correspondante. Une signature valide prouve l'origine et l'intégrité. Elle ne prouve jamais l'innocuité.

L'exemple de SolarWinds est exactement celui-là : la mise à jour livrée était signée par son éditeur, correctement, et elle contenait néanmoins une porte dérobée. La signature a tenu sa promesse, l'éditeur avait été compromis en amont. Confondre les deux garanties conduit à faire confiance à un fournisseur sur parole, ce qui est précisément le défaut de conception que A08 décrit.

| Verrou | Question à laquelle il répond | Ce qu'il laisse ouvert |
| --- | --- | --- |
| fichier de verrouillage | quelle version exacte | le contenu de cette version |
| empreinte | quels octets exactement | qui les a produits |
| signature | qui a produit et publié | si le contenu est sain |

Les données relèvent du même raisonnement, sur un autre objet. Une donnée reçue d'un client et tenue pour valide sans contrôle est le second versant de la catégorie : A08 nomme CWE-502, désérialisation de données non fiables, et CWE-915, modification non maîtrisée des attributs d'un objet. Le socle du parcours n'y échappe pas par nature, il y échappe tant qu'un modèle Pydantic borne ce qui entre. Le défaut apparaît le jour où un champ libre est stocké tel quel, puis relu par `eval`, par `pickle` ou par un chargeur YAML permissif.

> 💡 Promouvoir un artefact plutôt que le reconstruire. Un binaire construit une fois, vérifié une fois, puis promu d'un environnement à l'autre reste le même objet. Reconstruit à chaque étape, il change à chaque étape, et la vérification faite en recette ne dit plus rien de ce qui tourne en production.

<a id="07-v-contrôler-la-configuration-sans-lexposer"></a>

## V. Contrôler la configuration sans l'exposer

Un réglage corrigé à la main revient au premier déploiement. Ce qui tient dans le temps est un contrôle exécutable, écrit à côté des autres tests, et branché là où son échec arrête quelque chose. Reste une contrainte propre à ce sujet : le contrôle doit constater l'absence d'un réglage sans recopier sa valeur.

### A. Un test qui affirme une absence

Un test de configuration s'écrit comme les autres, à une différence près : son assertion porte sur ce qui ne doit pas être joignable. Les tests des sections précédentes affirmaient une réponse, ceux-ci affirment une absence de réponse.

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

Le test nomme une attente vérifiable et ne contient aucune valeur de configuration : il dit qu'une adresse ne répond pas, il ne dit pas ce que le serveur a comme réglages. C'est cette forme qui se relit dans un an sans rien divulguer.

```python
def test_erreur_suit_lenveloppe_du_contrat():
    client = TestClient(creer_app(PRODUCTION))
    reponse = client.get("/reservations/999999")
    assert reponse.status_code == 404
    assert set(reponse.json()) == {"code", "message"}
```

La seconde assertion est celle qui attrape la trace rendue au client. Elle compare l'ensemble des clés du corps, et non une chaîne qu'il faudrait tenir à jour : le jour où un champ de débogage est ajouté à la réponse d'erreur, l'ensemble change et le test tombe.

Une absence a toujours un nom quelque part, et ce nom est le seul point de fuite possible d'un tel fichier. La règle tenable est de l'écrire une fois, dans un module dédié aux interdits du projet, et de le laisser à cet endroit. Un test qui recopie trois fois le même compte de démonstration finit par en oublier un ; un test qui importe une constante unique ne le peut pas.

Une règle de plus, propre aux tests de configuration : ils ne lisent jamais l'environnement. Un test qui prend la valeur d'un réglage dans le système devient vrai sur le poste où il a été écrit, faux ailleurs, et finit par être désactivé. Les réglages passent par un objet construit dans le test, comme `PRODUCTION` ci-dessus, et l'application les reçoit en paramètre.

La valeur interdite, quand il y en a une, se dérive du réglage au lieu d'être recopiée. Un test qui écrit une adresse interne en dur la publie dans le dépôt ; un test qui la construit dans le réglage dont il se sert n'en dit rien de plus que le nécessaire.

```python
def test_valeur_interne_absente_des_reponses():
    reglages = Reglages(expose_docs=False, adresse_interne="http://10.0.0.12:8000")
    client = TestClient(creer_app(reglages))
    assert reglages.adresse_interne not in client.get("/salles").text
```

L'assertion porte sur une absence de chaîne dans le corps de la réponse, et la valeur n'existe qu'à un seul endroit du fichier, celui où elle sert aussi à construire l'application. Une assertion de ce genre attrape ce qu'un schéma de sortie laisse passer : un champ oublié qui recopie un réglage d'infrastructure dans une réponse.

### B. Où le brancher dans le pipeline

Le pipeline qui vérifie, construit et publie est déjà en place. Un seul ajout suffit, placé avant la construction, pour que rien de fautif ne parte.

```yaml
      - name: Contrôles de configuration et d'intégrité
        run: |
          python -m pytest tests/test_configuration.py -q
          python -m pip_audit -r requirements.txt
```

L'étape casse la chaîne sur un code de sortie non nul. Un test rouge arrête le travail, et `pip-audit` rend `1` dès qu'un avis connu touche une dépendance, ce qui suffit à faire échouer l'étape. Le contrôle est donc identique à celui qu'on lance à la main, et il n'a fallu ni service supplémentaire, ni compte, ni réglage du dépôt.

Ce que ce branchement ne fait pas mérite d'être écrit. Il ne corrige rien : il constate. Il ne remplace pas un audit de sécurité, il empêche une régression connue de revenir. Et il ne protège que ce qu'il regarde : une route ajoutée demain derrière la même condition de documentation est couverte, un réglage oublié dans un autre fichier ne l'est pas.

Un audit qui ne peut pas sortir ne bloque pas la chaîne à sa place. Quand le poste d'intégration n'a pas d'accès aux services d'avis, l'étape garde le contrôle de configuration et laisse l'audit à un relevé planifié, dont la date figure dans le rapport. Un contrôle qui échoue à chaque exécution pour une raison d'infrastructure est un contrôle qu'on finit par désactiver, et c'est ainsi qu'une porte se perd.

> 💡 Un avis ignoré se date et se justifie. `--ignore-vuln` accepte un identifiant d'avis, et l'usage utile est une ligne d'ignorance accompagnée de la date et de la raison, relue à chaque revue. Sans cette date, l'ignorance devient permanente et l'audit se contente de la reproduire.

<a id="07-exercices"></a>

## Exercices

### Exercice 12 - Trois défauts de configuration, un contrôle

Le labo démarre avec trois réglages dangereux. La documentation et le schéma OpenAPI sont servis en toutes circonstances. La politique CORS accepte n'importe quelle origine, avec toutes les méthodes et tous les en-têtes. Le jeu de démonstration sème un compte dont le mot de passe est écrit dans un fichier du dépôt, et rien ne l'empêche de tourner en production.

1. pour chacun des trois, dites ce qu'il ouvre à quelqu'un qui n'a que le réseau, en une phrase ;
2. corrigez les trois sans supprimer le jeu de démonstration, qui sert en salle ;
3. écrivez le fichier de tests qui échoue si l'un des trois revient, en montrant pour chacun un cas rouge puis le cas vert.

<details>
<summary>Corrigé - Exercice 12</summary>

**1. Ce que chacun ouvre.**

| Réglage | Ce qu'il ouvre |
| --- | --- |
| documentation servie | la liste exhaustive des routes et des schémas, donc la surface réelle, sans énumération |
| origine, méthode et en-tête en étoile | la lecture des réponses par n'importe quelle page, dans le navigateur d'un visiteur |
| compte de démonstration semé | un accès authentifié connu d'avance, qui survit à chaque déploiement |

**2. Les trois corrections.** La documentation passe par le réglage, comme en section I.A, et les trois adresses valent `None` hors démonstration.

```python
def creer_app(reglages: Reglages) -> FastAPI:
    return FastAPI(
        title="API de réservation",
        docs_url="/docs" if reglages.expose_docs else None,
        redoc_url="/redoc" if reglages.expose_docs else None,
        openapi_url="/openapi.json" if reglages.expose_docs else None,
    )
```

La politique CORS reçoit une liste fermée, et les méthodes se limitent à celles du contrat : `GET`, `POST`, `DELETE`.

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=reglages.origines_admises,
    allow_methods=["GET", "POST", "DELETE"],
    allow_headers=["Content-Type"],
)
```

Le jeu de démonstration ne disparaît pas : il se garde lui-même, et refuse de s'exécuter quand le réglage ne l'autorise pas.

```python
# labo/seed.py
def semer(reglages: Reglages) -> None:
    """Sème les données de salle, et refuse tout autre contexte."""
    if not reglages.jeu_de_demonstration:
        raise RuntimeError("jeu de démonstration refusé hors démonstration")
    ...
```

**3. Le fichier de tests.** Trois tests, un par défaut, chacun capable d'échouer seul.

```python
# tests/test_configuration.py
import pytest
from fastapi.testclient import TestClient

from app.config import Reglages
from app.main import creer_app
from labo.seed import semer

PRODUCTION = Reglages(expose_docs=False, origines_admises=["https://app.exemple.test"])


def test_documentation_absente_hors_demonstration():
    client = TestClient(creer_app(PRODUCTION))
    assert client.get("/docs").status_code == 404


def test_origine_inconnue_non_acceptee():
    client = TestClient(creer_app(PRODUCTION))
    reponse = client.options(
        "/salles",
        headers={
            "Origin": "https://ailleurs.test",
            "Access-Control-Request-Method": "GET",
        },
    )
    assert reponse.headers.get("access-control-allow-origin") != "https://ailleurs.test"


def test_jeu_de_demonstration_refuse_hors_demonstration():
    with pytest.raises(RuntimeError):
        semer(Reglages(jeu_de_demonstration=False))
```

Le premier se voit rouge en laissant `docs_url` à sa valeur par défaut : l'adresse rend 200 et non 404. Le deuxième se voit rouge en remettant `allow_origins=["*"]` : l'origine inconnue revient dans l'en-tête de réponse. Le troisième se voit rouge en retirant la garde de `semer`, qui sème alors sans condition.

Le troisième contrôle porte sur la fonction, non sur son résultat, et c'est un choix. Vérifier qu'une base de production ne contient aucun compte de démonstration demande de construire l'état de départ, donc de semer pour constater l'absence ; vérifier que la fonction refuse ne demande rien. Le contrôle est plus court, plus stable, et il tombe exactement le jour où quelqu'un retire la garde.

</details>

---

[← Chapitre précédent](06-authentification-defaillante.md) · [Sommaire](Readme.md) · [Chapitre suivant →](08-cryptographie.md)
