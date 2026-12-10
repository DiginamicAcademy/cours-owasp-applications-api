[← Chapitre précédent](05-conception-et-flux-metier.md) · [Sommaire](Readme.md) · [Chapitre suivant →](07-configuration-supply-chain-integrite.md)

# 06 - Authentification défaillante

## Objectifs

Le chapitre précédent a montré qu'une exigence absente produit une faille que le code ne peut pas révéler, puisqu'il est conforme à ce qu'on lui a demandé. Celui-ci traite le cas voisin où l'exigence existe mais où le mécanisme qui l'applique est faux : prouver qui parle, garder la preuve de cette preuve, et refuser ce qui ne la mérite pas.

À l'issue de ce chapitre, vous serez capable de :

- situer A07 et API2, et distinguer authentification, session et jeton ;
- reconnaître une réponse de connexion qui énumère les comptes, y compris par son temps de réponse ;
- remplacer un stockage en clair par une empreinte salée et lente, produite par une bibliothèque éprouvée ;
- borner les tentatives en choisissant la clé de comptage, et dire ce qu'une borne ne protège pas ;
- repérer une validation de jeton qui annule la signature, sans la corriger par un contournement.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. Ce que recouvre la catégorie](#06-i-ce-que-recouvre-la-catégorie)
- [II. Les messages qui parlent trop](#06-ii-les-messages-qui-parlent-trop)
- [III. Stocker un mot de passe](#06-iii-stocker-un-mot-de-passe)
- [IV. Borner les tentatives](#06-iv-borner-les-tentatives)
- [V. Valider un jeton sans se tromper](#06-v-valider-un-jeton-sans-se-tromper)
- [Exercices](#06-exercices)

<a id="06-i-ce-que-recouvre-la-catégorie"></a>

## I. Ce que recouvre la catégorie

L'intitulé recouvre trois mécanismes que le langage courant confond, et cette confusion a un coût pratique : elle fait chercher le défaut au mauvais endroit, puis corriger un mécanisme en laissant les deux autres intacts.

### A. Authentifier, maintenir une session, présenter un jeton

Authentifier, c'est répondre une fois à la question "qui parle", au moment de la connexion. Maintenir une session, c'est répondre à la même question aux appels suivants en gardant l'état quelque part. Présenter un jeton, c'est y répondre sans état serveur, la preuve étant portée par le client et vérifiable par sa seule signature. Trois mécanismes, trois lieux où la preuve vit, et trois façons de la perdre.

| Mécanisme | Ce qu'il établit | Où vit la preuve | Ce qui l'annule |
| --- | --- | --- | --- |
| Authentification | qui parle, à l'instant de la connexion | nulle part, c'est un événement | rien, elle est déjà passée |
| Session | qui parle, pour les appels suivants | côté serveur, une ligne ou un cache | expiration, déconnexion, redémarrage |
| Jeton signé | qui parle, pour les appels suivants | côté client, dans un contenu signé | expiration, révocation explicite |

L'application de labo part d'un état antérieur aux trois. Le champ `demandeur` d'une réservation est une chaîne libre : `POST /reservations` accepte n'importe quel nom, et rien ne relie ce nom à quelqu'un qui se serait connecté. Ce n'est pas un défaut de code, c'est l'absence du mécanisme, et c'est pour cela que l'atelier l'ajoute.

L'ajout tient en deux objets : une table `compte`, et une route `POST /connexion` qui rend un jeton. Les six routes du socle et leurs contrats ne changent pas ; c'est le contenu de `demandeur` qui change de nature, puisqu'il cesse d'être une valeur fournie par l'appelant pour devenir une valeur déduite du jeton.

### B. Trois défauts, une même famille

Le référentiel nomme la catégorie A07 *Authentication Failures* dans l'édition 2025, et API2 *Broken Authentication* dans l'édition 2023 des risques propres aux API (Application Programming Interface). Un commentaire de code ou une fiche recopiée d'une édition antérieure dit *Broken Authentication* pour A07 : c'était le nom de 2021, et le citer aujourd'hui, c'est nommer une catégorie qui n'existe plus sous cette forme.

Les défauts de cette famille se reconnaissent à ce qu'ils partagent : aucun ne se corrige dans l'interface, tous se corrigent sur le serveur, et chacun se prouve par une requête ou un test.

| Défaut | Ce qu'il livre | Où il se corrige ici |
| --- | --- | --- |
| La réponse distingue les cas | la liste des comptes existants | section II |
| Le mot de passe est stocké en clair | tous les mots de passe, d'un coup | section III |
| Rien ne borne les tentatives | un essai illimité par seconde | section IV |
| Le jeton est accepté sans être vérifié | l'identité de n'importe qui | section V |

> ⚠️ Les comptes du labo ne sont pas des comptes. Les mots de passe du jeu de test sont fictifs, écrits dans le code de départ pour être remplacés, et jamais réutilisables ailleurs ; l'application se lie à `127.0.0.1` et refuse une adresse non locale au démarrage. Un mot de passe de démonstration qui ressemble à un vrai est un incident qui attend son heure.

<a id="06-ii-les-messages-qui-parlent-trop"></a>

## II. Les messages qui parlent trop

Une route de connexion rend un verdict binaire. Tout ce qu'elle ajoute à ce verdict, code de statut, texte, en-tête, durée, est une information offerte à qui essaie des comptes, et n'est utile à personne qui se connecte légitimement.

### A. Un message et un code uniformes

La version de départ distingue trois cas, parce que trois cas existent dans le code et qu'il paraît naturel de les dire. Chaque distinction est une réponse à une question que l'appelant n'a pas à poser.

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

`Refus` est l'exception par laquelle le socle rend son enveloppe unique d'erreur : une exception qui porte un statut, un code et un message, et un gestionnaire qui la traduit en `{code, message}`. Les trois codes métier de la réservation, `salle_indisponible`, `capacite_depassee` et `annulation_tardive`, passent déjà par là, et un refus de connexion n'a aucune raison d'emprunter un autre chemin.

```python
class Refus(Exception):
    def __init__(self, statut: int, code: str, message: str) -> None:
        self.statut = statut
        self.code = code
        self.message = message


@app.exception_handler(Refus)
def refus_rendu(_: Request, refus: Refus) -> JSONResponse:
    return JSONResponse(
        status_code=refus.statut,
        content={"code": refus.code, "message": refus.message},
    )
```

Le défaut de la route de connexion ne vient donc pas de la forme de la réponse, qui est correcte, mais de son contenu.

| Cas envoyé | Statut | Code rendu | Ce que l'appelant apprend |
| --- | --- | --- | --- |
| compte inconnu | 404 | `compte_inconnu` | ce courriel n'a pas de compte |
| mot de passe faux | 401 | `mot_de_passe_incorrect` | ce courriel a un compte |
| compte désactivé | 403 | `compte_desactive` | ce courriel a un compte, et son état |

La deuxième ligne suffit : quatre requêtes suffisent à qui veut la liste des comptes, sans lire une ligne de code et sans forcer un mot de passe. La version corrigée ne distingue plus rien.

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

Le champ s'appelle déjà `empreinte` dans le socle, alors qu'il contient encore le mot de passe
en clair : la section III rendra ce nom vrai, et c'est elle qui dit ce que l'écart coûte.

Trois précautions accompagnent ce code, et aucune ne suffit seule. Le statut et le corps
doivent être identiques, ce qui est le cas ici ; la longueur du corps doit l'être aussi, donc le
texte ne doit pas varier avec le cas ; et le refus d'un compte désactivé doit être journalisé
côté serveur, parce que la trace est destinée à l'exploitant et non à l'appelant.

La même fuite existe sur la route d'inscription, sous une forme qu'on oublie. Une réponse qui annonce que le courriel est déjà pris transforme le formulaire en annuaire ; la réponse durable est un message de confirmation envoyé à l'adresse, dont le contenu ne dépend pas de l'existence du compte.

### B. Le canal auxiliaire du temps de réponse

Un message uniforme ne ferme pas la question, parce que le travail effectué n'est pas le même selon le cas. Un compte absent rend sa réponse dès la requête terminée, en une fraction de milliseconde. Un compte présent passe par la vérification d'une empreinte lente, dont la durée est précisément ce qu'on lui demande d'être. L'écart se mesure depuis l'extérieur, requête après requête, sans jamais voir le code.

Le correctif ne consiste pas à accélérer le cas lent, ce qui annulerait le hachage, mais à ralentir le cas rapide : quand aucun compte ne correspond, la vérification s'exécute tout de même, contre une empreinte fixe de même coût.

```python
EMPREINTE_FACTICE = bcrypt.hashpw(b"mot de passe de demonstration", bcrypt.gensalt(rounds=12))


def verifier_compte(compte: Compte | None, mot_de_passe: str) -> bool:
    """Vérifie dans le même temps qu'un compte existe ou non."""
    if compte is None:
        bcrypt.checkpw(mot_de_passe.encode(), EMPREINTE_FACTICE)
        return False
    return bcrypt.checkpw(mot_de_passe.encode(), compte.empreinte.encode())
```

Ce que ce correctif ne fait pas, il vaut mieux le dire que le laisser croire. Le temps observé depuis un client reste bruité par le réseau, donc la mesure demande des séries et une moyenne ; et le compteur de tentatives de la section IV introduit à son tour un écart, puisqu'un compte bloqué répond sans exécuter de hachage. La réponse uniforme doit donc couvrir aussi le cas bloqué, et c'est le journal qui garde la raison du refus.

<a id="06-iii-stocker-un-mot-de-passe"></a>

## III. Stocker un mot de passe

Un mot de passe ne se stocke pas : on n'en garde qu'une empreinte dont on ne revient pas. Tout le reste, le sel, le coût, la migration des comptes existants, découle de cette phrase et n'a pas d'autre justification.

### A. Lent, salé, paramétré

Le modèle de départ range le mot de passe dans une colonne de texte et le compare à l'identique. C'est le défaut le plus simple à décrire et le plus coûteux à découvrir, parce que la fuite n'est pas une faille d'accès : elle est instantanée le jour où la base sort.

```python
class Compte(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    courriel: str = Field(index=True, unique=True)
    mot_de_passe: str
    actif: bool = True
```

Une empreinte, elle, ne se relit pas. Elle s'obtient par une fonction à sens unique, appliquée à la valeur et à un sel tiré au hasard pour chaque compte, répétée assez de fois pour coûter cher à qui veut essayer des candidats.

| Ce que le sel apporte | Ce que le coût apporte | Ce que ni l'un ni l'autre ne répare |
| --- | --- | --- |
| deux comptes de même mot de passe donnent deux empreintes différentes | chaque essai coûte du temps, donc une campagne coûte une fortune | une fuite déjà survenue reste une fuite |
| une table précalculée devient inutilisable | la vitesse d'un attaquant devient un budget | un mot de passe faible reste deviné, seulement plus tard |

La valeur rangée porte les trois informations en un seul texte, et c'est ce qui rend la vérification possible sans rien d'autre.

```text
$2b$12$KIXQJ4Y9pWc0nS3j7Zx8QeY1r2Lm5Nv6Bd4Tf0Gh3Jk8Wp1Cq2Rs
  |  |  |                                             |
  |  |  +- sel, puis empreinte, encodés ensemble         |
  |  +---- coût, 12 itérations                          |
  +------- variante de l'algorithme                      |
```

Deux conséquences pratiques. Le sel n'est pas un secret : il est dans la valeur rangée, lisible par qui lit la base, et c'est son unicité qui le rend utile et non sa confidentialité. Et le coût n'est pas un réglage esthétique : c'est lui qui décide combien d'essais par seconde un attaquant muni de la base peut se payer.

![Inscription et vérification côte à côte, avec le sel, le coût et la valeur rangée, et la case barrée de ce qui n'est jamais stocké : ce qu'on garde et ce qu'on recalcule à chaque connexion.](assets/mot-de-passe-hachage.svg)

### B. Une bibliothèque, pas une recette

Composer son propre schéma est le réflexe qui coûte le plus cher, parce qu'il produit du code qui a l'air correct et qui l'est jusqu'au premier dump. L'exemple le plus fréquent tient en une ligne.

```python
def empreindre_maison(mot_de_passe: str, sel: str) -> str:
    return hashlib.sha256((sel + mot_de_passe).encode()).hexdigest()
```

Ce code a un sel, il a une fonction à sens unique, et il est faux pour une raison qui ne se voit pas : SHA-256 est conçue pour être rapide, et une carte graphique en calcule des milliards par seconde. Une seule itération ne protège donc de rien, et la corriger demande de réinventer le paramétrage qu'une bibliothèque éprouvée expose déjà.

```python
import bcrypt


def empreindre(mot_de_passe: str) -> str:
    return bcrypt.hashpw(mot_de_passe.encode(), bcrypt.gensalt(rounds=12)).decode()


def verifier(mot_de_passe: str, empreinte: str) -> bool:
    return bcrypt.checkpw(mot_de_passe.encode(), empreinte.encode())
```

> 💡 Le coût se règle, il ne se copie pas. Douze itérations est un point de départ raisonnable sur un poste de développement ; la valeur se choisit en mesurant une vérification sur la machine de production et en visant une durée perceptible mais supportable pour un utilisateur légitime. Recopier le chiffre d'un article sans mesurer, c'est choisir un coût pour un matériel qui n'est pas le sien.

Deux points de vigilance accompagnent la bibliothèque. D'abord, bcrypt n'emploie que les 72 premiers octets du mot de passe ; au-delà, deux valeurs différentes peuvent produire la même empreinte, et les versions récentes refusent la valeur trop longue au lieu de la tronquer en silence : le comportement de la version retenue se vérifie une fois, en écrivant un test. Ensuite, `checkpw` compare en temps constant, ce qu'une égalité de chaînes ne garantit pas.

Reste le cas des comptes déjà en base. On ne peut pas calculer l'empreinte d'un mot de passe qu'on n'a jamais reçu, et une migration en masse est donc impossible pour les comptes dont le mot de passe n'est pas connu. La seule migration qui marche se fait à la connexion : on vérifie l'ancienne valeur, et si elle est juste, on réécrit la ligne avec une empreinte.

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

Pour les comptes dont le mot de passe en clair n'existe plus nulle part, aucune migration n'est possible : la réinitialisation est la seule sortie, et c'est une décision qui se prend avec le responsable du service, pas dans le code.

<a id="06-iv-borner-les-tentatives"></a>

## IV. Borner les tentatives

Une limitation ne rend pas un mot de passe plus fort : elle rend une campagne plus chère. Ce qu'elle borne et ce qu'elle laisse passer se décide au moment où l'on choisit la clé de comptage, et ce choix a des effets secondaires qu'on découvre en production.

### A. Compter par quoi

Un compteur a besoin d'une clé, et trois clés sont possibles. Chacune ferme une porte et en ouvre une autre.

| Clé de comptage | Ce qu'elle arrête | Ce qu'elle laisse passer | Son coût collatéral |
| --- | --- | --- | --- |
| le compte | l'acharnement sur un compte précis | la pulvérisation, un essai par compte | un tiers peut verrouiller le compte d'autrui |
| l'adresse d'origine | une source unique et insistante | la rotation d'adresses, un parc distribué | une salle entière partage une adresse publique |
| le couple compte et adresse | le cas le plus courant | la pulvérisation distribuée | un compteur par couple, donc beaucoup de lignes |
| le jeton ou la session | l'abus d'une session volée | la connexion elle-même, qui n'a pas de jeton | ne concerne pas la route de connexion |

Le socle n'a ni Redis ni second service (D-02), donc le compteur vit dans la mémoire du processus. C'est une limitation réelle et un choix assumé, dont il faut écrire les limites plutôt que les taire.

```python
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

Trois limites, qu'un commentaire de code ne dispense pas d'écrire dans la documentation du service. Le dictionnaire meurt au redémarrage, donc un attaquant patient obtient un nouveau quota à chaque déploiement. Il ne vaut que pour un processus, donc quatre instances valent quatre fois le plafond. Et il n'expire pas les clés inutilisées, ce qui en fait une fuite de mémoire lente sur un service public.

Le stockage partagé, un cache ou une table dédiée, est la suite logique ; il n'est pas installé ici, et c'est une phrase à dire au commanditaire plutôt qu'un correctif à improviser le dernier jour.

### B. Ce qu'une limitation ne protège pas

Quatre situations passent à travers, et chacune a déjà produit un incident célèbre.

Le mot de passe réutilisé ailleurs est le premier cas : l'attaquant ne devine rien, il rejoue des couples courriel et mot de passe venus d'un autre service, une fois par compte. Aucune borne par compte ne voit passer cette campagne, puisqu'elle ne se répète jamais sur le même compte, et seule la détection de la réutilisation, donc un mot de passe unique par service et une vérification contre une liste de valeurs compromises, la ralentit.

Le second cas est la fuite par une autre route. Un message d'erreur détaillé, une route de réinitialisation qui répond trop, un journal qui conserve la valeur reçue : la connexion peut être parfaitement bornée pendant que le reste de l'application raconte la même chose sans plafond.

Le troisième cas est le déni de service par verrouillage : celui qui verrouille le compte d'un tiers n'a pas besoin de le pénétrer, il lui suffit de l'empêcher d'entrer. C'est l'argument qui fait préférer une fenêtre glissante à un verrouillage définitif, et une réponse uniforme plutôt qu'un message qui annonce le blocage.

Le quatrième cas est le compteur lui-même. Il est une donnée d'état, écrite par un appelant non authentifié, sans borne de taille : c'est une cible, pas seulement un garde-fou.

<a id="06-v-valider-un-jeton-sans-se-tromper"></a>

## V. Valider un jeton sans se tromper

Un jeton signé n'est vérifié que si la vérification impose l'algorithme, la clé et les champs attendus. Une bibliothèque de jetons n'impose rien d'elle-même : elle applique ce qu'on lui passe, et la plupart de ses options dangereuses existent pour rendre service.

### A. Algorithme accepté, signature non vérifiée

Le premier défaut est le plus direct : la charge est lue sans que la signature soit contrôlée. Le code fonctionne, les tests passent, et n'importe qui fabrique un jeton valide pour n'importe quel compte.

```python
charge = jwt.decode(jeton, options={"verify_signature": False}, algorithms=["HS256"])
```

Le deuxième défaut est plus discret, parce qu'il paraît prudent : le code lit l'algorithme dans l'en-tête du jeton et le passe à la vérification, ce qui revient à demander au client avec quelle clé il souhaite être cru.

```python
entete = jwt.get_unverified_header(jeton)
charge = jwt.decode(jeton, CLE, algorithms=[entete["alg"]])
```

Un en-tête qui annonce `none` désigne alors l'absence de signature, et un en-tête qui annonce un algorithme symétrique fait vérifier une signature calculée avec la clé publique, qui est publique. Le troisième défaut est le même, écrit autrement : une clé publique rangée dans une variable nommée secrète.

La version correcte fixe les trois éléments et refuse tout le reste.

```python
charge = jwt.decode(
    jeton,
    CLE,
    algorithms=["HS256"],
    options={"require": ["exp", "sub"]},
)
```

> ⚠️ Un jeton est une donnée de l'appelant. Rien de ce qu'il contient n'est vrai avant la vérification de la signature, et rien de ce qu'il contient n'autorise un accès après : un jeton dit qui parle, jamais ce que l'appelant a le droit de faire. Confondre les deux est le défaut d'une autre famille, et il commence exactement ici.

L'application de labo signe en HMAC (Hash-based Message Authentication Code) avec une clé lue dans l'environnement, jamais écrite dans le dépôt, et n'emploie pas de paire de clés asymétrique : il n'y a ni fournisseur d'identité ni serveur d'autorisation dans ce parcours.

### B. Expiration, révocation, renouvellement

Une durée courte est la seule protection qui reste quand la révocation n'existe pas. Un jeton volé reste valable jusqu'à son expiration, et une durée de quinze minutes transforme une prise en quelques minutes d'accès au lieu d'une prise définitive.

Cette protection a une condition technique qu'on croit acquise et qui ne l'est pas : la date d'expiration n'est contrôlée que si la revendication existe et si la vérification la contrôle. L'option `require` ci-dessus rend le jeton sans `exp` invalide, ce qui vaut mieux que de compter sur la discipline de qui émet.

La révocation, elle, demande un état, puisque la signature reste valable par construction. Le moyen le moins coûteux tient dans un entier rangé avec le compte, incrémenté quand on veut invalider tous ses jetons, et recopié dans la charge à l'émission.

```python
charge = jwt.decode(jeton, CLE, algorithms=["HS256"], options={"require": ["exp", "sub", "ver"]})
compte = session.get(Compte, int(charge["sub"]))
if compte is None or charge["ver"] != compte.version:
    raise Refus(401, "jeton_invalide", "Jeton invalide.")
```

La branche traite deux situations dans la même condition : un compte absent et une version
révoquée. Le code rendu doit donc rester muet sur la cause, comme celui de la connexion : un
code qui annoncerait la révocation signalerait au passage que le jeton était valide, et se
tromperait sur le compte absent. Le journal, lui, sait laquelle des deux branches a servi.

Ce contrôle coûte une lecture par appel, et c'est précisément le compromis que le jeton sans état promettait d'éviter. Il n'y a pas de correction gratuite : soit on relit l'état à chaque appel, soit on accepte que la révocation prenne effet à l'expiration.

Le renouvellement complète l'ensemble : un jeton de rafraîchissement, longue durée et révocable, s'échange contre un jeton d'accès de courte durée. Le jeton de rafraîchissement est alors le vrai secret du système, il se range avec le soin d'un mot de passe, et c'est lui qu'on révoque.

<a id="06-exercices"></a>

## Exercices

### Exercice 10 - Du clair au hachage

La table `compte` du labo range le mot de passe en clair dans une colonne déjà nommée
`empreinte`, de type texte, et la vérification compare deux chaînes. Le nom promet une empreinte,
le contenu est la valeur elle-même. Le jeu de test sème trois comptes, dont les mots de passe
sont écrits en clair dans le fichier de départ.

1. réécrivez les deux fonctions d'enregistrement et de vérification pour que le contenu de la
   colonne `empreinte` tienne la promesse de son nom ;
2. écrivez la migration du jeu de trois comptes, qui n'a que des valeurs en clair à sa disposition ;
3. ajoutez un quatrième compte dont le mot de passe en clair n'a jamais été conservé, et dites ce que la migration peut faire pour lui ;
4. écrivez le test qui prouve que la vérification accepte le bon mot de passe et refuse le mauvais, sur le compte migré.

<details>
<summary>Corrigé - Exercice 10</summary>

**1. Le modèle et les deux fonctions.** Un nom ne protège rien. `empreinte` annonce une valeur
dont on ne revient pas, et la colonne a longtemps contenu le mot de passe lui-même : le nom
donnait la garantie que le code n'assurait pas, ce qui est plus trompeur qu'une colonne
honnêtement nommée. Le correctif porte donc sur les deux fonctions, et le modèle ne change que
par ce qu'elles y rangent.

```python
import bcrypt
from sqlmodel import Field, SQLModel


class Compte(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    courriel: str = Field(index=True, unique=True)
    empreinte: str
    actif: bool = True


def empreindre(mot_de_passe: str) -> str:
    return bcrypt.hashpw(mot_de_passe.encode(), bcrypt.gensalt(rounds=12)).decode()


def verifier(mot_de_passe: str, empreinte: str) -> bool:
    return bcrypt.checkpw(mot_de_passe.encode(), empreinte.encode())
```

**2. La migration du jeu de test.** Les trois comptes sont connus en clair au moment du semis, donc la conversion peut se faire en une passe, et c'est le seul cas où elle le peut.

```python
def semer_comptes(session: SessionDep) -> None:
    for courriel, mot_de_passe in COMPTES_DE_TEST:
        session.add(Compte(courriel=courriel, empreinte=empreindre(mot_de_passe)))
    session.commit()
```

Une précaution qui vaut d'être écrite : cette fonction refuse de s'exécuter si la table contient déjà des lignes, faute de quoi un second passage réécrirait les empreintes avec de nouveaux sels et rendrait les comptes inutilisables sans qu'aucun message ne l'annonce.

**3. Le quatrième compte.** Aucune migration n'est possible. On ne calcule pas l'empreinte d'une valeur qu'on n'a jamais reçue, et la seule sortie est une réinitialisation : un jeton à usage unique envoyé à l'adresse du compte, qui permet de choisir un nouveau mot de passe. C'est une décision de service, pas une ligne de migration, et elle se documente comme telle.

**4. Le test.** Il porte sur le compte migré, pas sur une valeur de passage, et il vérifie les deux verdicts dans deux tests séparés.

```python
def test_mot_de_passe_juste_accepte(session, compte_migre):
    assert verifier(MOT_DE_PASSE_DE_TEST, compte_migre.empreinte) is True


def test_mot_de_passe_faux_refuse(session, compte_migre):
    assert verifier("mauvais mot de passe", compte_migre.empreinte) is False


def test_mot_de_passe_absent_de_la_base(session, compte_migre):
    assert MOT_DE_PASSE_DE_TEST not in compte_migre.empreinte
```

Le troisième test est celui qui prouve la migration : une empreinte bcrypt ne contient pas la valeur d'origine, et l'assertion échouerait sur la colonne d'avant le correctif.

</details>

### Exercice 11 - Une réponse qui ne dit rien

La route de connexion du labo rend trois réponses distinctes : `404` avec le code `compte_inconnu`, `401` avec `mot_de_passe_incorrect`, `403` avec `compte_desactive`.

1. réécrivez la route pour que les trois cas produisent la même réponse, au statut, au code et au texte près ;
2. montrez-le par deux requêtes, celle d'un compte inconnu et celle d'un mot de passe faux, en donnant les deux corps obtenus ;
3. dites ce qui reste différent entre les deux cas, où cela se voit, et pourquoi cela ne doit pas se voir dans la réponse ;
4. dites ce qui arrive au message d'une route d'inscription qui annonce qu'un courriel est déjà pris, et par quoi on le remplace.

<details>
<summary>Corrigé - Exercice 11</summary>

**1. La route uniforme.** Une seule fabrique de refus, employée trois fois : c'est la seule forme qui garantit que les trois textes resteront identiques quand quelqu'un en modifiera un.

```python
def identifiants_invalides() -> Refus:
    return Refus(401, "identifiants_invalides", "Identifiants invalides.")


@app.post("/connexion")
def connexion(identifiants: Identifiants, session: SessionDep) -> dict[str, str]:
    compte = session.exec(
        select(Compte).where(Compte.courriel == identifiants.courriel)
    ).first()
    if compte is None:
        journaliser("connexion_refusee", courriel=identifiants.courriel, motif="inconnu")
        raise identifiants_invalides()
    if not verifier(identifiants.mot_de_passe, compte.empreinte):
        journaliser("connexion_refusee", courriel=identifiants.courriel, motif="mot_de_passe")
        raise identifiants_invalides()
    if not compte.actif:
        journaliser("connexion_refusee", courriel=identifiants.courriel, motif="desactive")
        raise identifiants_invalides()
    return {"jeton": creer_jeton(compte)}
```

**2. Les deux requêtes.** Elles rendent le même statut et le même corps, au caractère près.

```text
POST /connexion  {"courriel": "inconnu@exemple.test", "mot_de_passe": "x"}
401  {"code": "identifiants_invalides", "message": "Identifiants invalides."}

POST /connexion  {"courriel": "salle@exemple.test", "mot_de_passe": "faux"}
401  {"code": "identifiants_invalides", "message": "Identifiants invalides."}
```

**3. Ce qui reste différent.** Le journal du serveur distingue les deux motifs, et c'est voulu : l'exploitant a besoin de savoir qu'une campagne vise des comptes existants, et cette information ne coûte rien tant qu'elle reste côté serveur. Ce qui reste aussi différent, à l'état brut, est la durée de la réponse, puisque le premier cas ne vérifie aucune empreinte : c'est l'objet de la section II.B, et une empreinte factice vérifiée dans le cas absent ferme l'écart.

**4. La route d'inscription.** Elle pose la même question sous un autre nom, et une réponse qui annonce que le courriel est déjà pris rend la route d'inscription plus commode que la connexion pour énumérer les comptes. On la remplace par une réponse qui ne dépend pas de l'existence du compte, et par un message envoyé à l'adresse indiquée : s'il y a un compte, le message propose la connexion ou la réinitialisation ; s'il n'y en a pas, il propose l'inscription. Le contenu est identique à la lecture, et seule la boîte du destinataire sait la vérité.

</details>

---

[← Chapitre précédent](05-conception-et-flux-metier.md) · [Sommaire](Readme.md) · [Chapitre suivant →](07-configuration-supply-chain-integrite.md)
