[← Chapitre précédent](08-cryptographie.md) · [Sommaire](Readme.md) · [Chapitre suivant →](10-journalisation-exceptions.md)

# 09 - Consommation de ressources, SSRF, inventaire et API tierces

## Objectifs

Le chapitre précédent a rangé les usages cryptographiques et montré qu'une clé mal tenue annule une protection réputée acquise. Une API (Application Programming Interface) peut pourtant être défaillante sans qu'aucun secret ne fuie et sans qu'aucun droit ne soit franchi : elle consomme, à la demande du client, plus de temps, de mémoire ou de réseau que le service ne peut en donner.

À l'issue de ce chapitre, vous serez capable de :

- expliquer pourquoi une réponse non bornée est une vulnérabilité, et non un réglage de confort ;
- borner une route de liste par une pagination maximale et par un débit, puis constater les deux refus ;
- reconnaître une adresse fournie par le client qui fait sortir l'application de son périmètre ;
- écrire une liste d'autorisation qui contrôle le schéma, l'hôte, le port et la redirection ;
- situer un inventaire de versions exposées et la confiance accordée à une API tierce.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. La ressource non bornée](#09-i-la-ressource-non-bornée)
- [II. Pagination, débit et refus](#09-ii-pagination-débit-et-refus)
- [III. SSRF](#09-iii-ssrf)
- [IV. Isolation, inventaire, API tierces](#09-iv-isolation-inventaire-api-tierces)
- [Exercices](#09-exercices)

<a id="09-i-la-ressource-non-bornée"></a>

## I. La ressource non bornée

Une requête coûte, et ce coût est décidé par celui qui l'envoie tant que le serveur n'a rien posé. La question de la section n'est donc pas de savoir si le service tient la charge, mais de savoir qui choisit le volume d'un échange.

### A. Taille, temps, nombre, coût externe

La fiche API4:2023 du référentiel OWASP (Open Worldwide Application Security Project), <https://owasp.org/API-Security/editions/2023/en/0x11-t10/>, énumère huit limites dont l'absence ou le mauvais réglage rend une API vulnérable : délai d'exécution, mémoire allouable, nombre de descripteurs de fichiers, nombre de processus, taille de fichier accepté, nombre d'opérations dans une requête, nombre d'enregistrements par page, plafond de dépense chez un fournisseur. Ces huit réglages se ramènent à quatre axes, et ce sont eux qu'on interroge devant une route.

| Axe | Ce qui n'est pas borné | Ce que cela coûte |
| --- | --- | --- |
| taille | corps accepté, objets rendus, fichier déposé | mémoire et bande passante, pour une seule requête |
| temps | durée d'une requête, attente d'un appel sortant | un processus immobilisé pendant qu'il attend |
| nombre | requêtes d'un client, opérations d'une même requête | saturation de la file, puis refus pour tous |
| coût externe | appels à un service facturé à l'unité | une facture, sans aucune panne visible |

Les trois premiers axes se voient dans les mesures du serveur. Le quatrième, non : un service qui relaie des envois de messages ou des vérifications à un fournisseur peut rester parfaitement disponible et coûter, en une nuit, ce qu'il coûte en un an. Le plafond de dépense se règle chez le fournisseur, pas dans le code, et c'est pourquoi il s'oublie.

Le labo porte la version non bornée de la route de liste. Elle rend toutes les réservations d'une salle, quel qu'en soit le nombre.

```python
# app/routes/reservations.py, version du labo
@app.get("/salles/{salle_id}/reservations")
def lister_par_salle(salle_id: int, session: Session = Depends(get_session)):
    requete = select(Reservation).where(Reservation.salle_id == salle_id)
    return session.exec(requete).all()
```

Le jeu de données compte deux cents réservations pour la salle la plus remplie, et la route tient sans effort. C'est le défaut de raisonnement à corriger ici : la taille d'une réponse n'est pas une propriété de la route, c'est une propriété du jeu de données. La route qui tient aujourd'hui tient parce que la base est petite, et la première salle à trois mille réservations ne prévient pas avant de rendre la main.

### B. Le multiplicateur

Une requête cliente peut en déclencher plusieurs côté serveur : vérifier que la salle existe, compter les réservations qui se chevauchent, interroger un calendrier, écrire une trace. Le rapport entre les deux n'est pas de un pour un, et c'est ce rapport qui décide de la charge réelle.

Le compteur de débit de la section II compte des requêtes entrantes. Placé à l'entrée, il laisse donc passer autant d'appels sortants que la route en émet, et le nombre qu'il surveille n'est pas celui qui coûte. Une route qui émet dix appels par requête, appelée six fois par minute sous une limite de soixante, produit soixante appels sortants par minute que rien n'a mesurés.

> ⚠️ Compter au mauvais endroit. Un compteur posé à l'entrée d'un service compte des intentions ; la ressource se consomme à la sortie. Quand une route agrège plusieurs appels, le compteur utile est celui de l'appel sortant, ou à défaut une limite intérieure au nombre d'appels qu'une requête peut émettre.

<a id="09-ii-pagination-débit-et-refus"></a>

## II. Pagination, débit et refus

Borner une réponse demande deux réglages distincts, souvent confondus sous le mot de limite : combien d'objets partent dans une réponse, et combien de réponses un client peut demander. Le premier protège la mémoire, le second protège le service, et aucun des deux ne remplace l'autre.

### A. Une taille maximale, un curseur

Deux nombres portent le nom de limite et n'ont pas le même rôle. La valeur par défaut est ce que rend une requête qui ne demande rien : elle ne protège de rien, puisque le client qui veut davantage écrit le paramètre. Le maximum est ce qu'aucune requête ne peut dépasser : c'est le seul des deux qui soit un contrôle.

Reste à décider ce qui arrive à une demande au-dessus du maximum. Deux comportements se défendent : rendre le maximum sans rien dire, ou refuser. Le premier passe pour aimable et se paie plus tard, parce que le client reçoit une réponse partielle sans savoir qu'elle l'est, et qu'il la traite comme complète. Le refus coûte une ligne de code et dit la vérité.

```python
# app/routes/reservations.py, version bornée
LIMITE_MAX = 100


@app.get("/salles/{salle_id}/reservations")
def lister_par_salle(
    salle_id: int,
    limit: int = Query(20, ge=1, le=LIMITE_MAX),
    offset: int = Query(0, ge=0),
    session: Session = Depends(get_session),
):
    requete = (
        select(Reservation)
        .where(Reservation.salle_id == salle_id)
        .order_by(Reservation.id)
        .offset(offset)
        .limit(limit)
    )
    return session.exec(requete).all()
```

La borne `le=LIMITE_MAX` est vérifiée avant l'entrée dans la fonction : `limit=500` n'atteint jamais la requête SQL (Structured Query Language). Une pagination par décalage a cependant un défaut qui n'a rien de théorique : une réservation insérée ou supprimée entre deux pages décale tout ce qui suit, et une ligne peut être rendue deux fois ou sautée. Un curseur, qui repart du dernier identifiant reçu, ne glisse pas.

```python
# même route, en curseur : le client renvoie le dernier identifiant reçu
@app.get("/salles/{salle_id}/reservations")
def lister_par_salle(
    salle_id: int,
    depuis: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=LIMITE_MAX),
    session: Session = Depends(get_session),
):
    requete = (
        select(Reservation)
        .where(Reservation.salle_id == salle_id, Reservation.id > depuis)
        .order_by(Reservation.id)
        .limit(limit)
    )
    return session.exec(requete).all()
```

Le curseur exige une clé d'ordre stable, unique et croissante, ce que l'identifiant fournit ici. Sur une date de début, deux réservations peuvent partager la même valeur et le curseur en saute une : l'ordre doit alors porter sur le couple de la date et de l'identifiant.

> 💡 Une limite haute, pas une limite par défaut. Le paramètre qui protège est celui qui refuse, pas celui qui s'applique quand le client se tait. Un service qui ne règle que le défaut a l'apparence d'une pagination et n'en a pas la fonction.

### B. Refuser un dépassement proprement

Un refus se juge sur trois choses : le code de statut, ce que le client peut en faire, et la trace qu'il laisse. Avant cela, il faut choisir sur quoi compter, et ce choix décide des contournements.

| Clé du compteur | Ce qu'elle protège | Comment elle se contourne |
| --- | --- | --- |
| adresse cliente | un poste ou un réseau qui insiste | un parc d'adresses, ou un proxy qui les fait tourner |
| compte authentifié | un utilisateur identifié | plusieurs comptes, ou une route qui n'exige pas de compte |
| route appelée | une opération coûteuse en particulier | l'éparpillement sur les autres routes du service |

Aucune des trois ne suffit seule, et les combiner ne les additionne pas : compter par compte suppose que la route soit authentifiée, compter par adresse suppose que l'adresse soit celle du client et non celle d'un répartiteur de charge placé devant. Ce dernier point se vérifie avant de régler quoi que ce soit : derrière un répartiteur, `request.client.host` rend l'adresse du répartiteur, et tous les clients partagent alors un seul compteur.

Le dépassement de pagination et le dépassement de débit n'ont pas le même auteur et ne rendent pas le même code. Une valeur hors bornes est une faute du client sur sa propre requête : le cadre applicatif la refuse en 422, avant la fonction, avec son propre corps de réponse, sans passer par l'enveloppe maison. Un débit dépassé concerne le service entier : c'est 429, code défini par la RFC (Request For Comments) 6585, accompagné de l'en-tête `Retry-After` défini par la RFC 9110, qui dit au client quand revenir au lieu de l'inviter à réessayer tout de suite.

```python
# app/securite/debit.py, compteur en mémoire, une fenêtre fixe d'une minute
FENETRE = 60
MAX_REQUETES = 60
_compteurs: dict[str, tuple[int, float]] = {}


class RefusDebit(Exception):
    def __init__(self, attente: int) -> None:
        self.attente = attente


def verifier_debit(client: str) -> None:
    """Compte les requêtes d'un client sur une fenêtre fixe, et refuse au-delà."""
    maintenant = time.monotonic()
    compte, debut = _compteurs.get(client, (0, maintenant))
    if maintenant - debut >= FENETRE:
        compte, debut = 0, maintenant
    compte += 1
    _compteurs[client] = (compte, debut)
    if compte > MAX_REQUETES:
        raise RefusDebit(attente=int(FENETRE - (maintenant - debut)) + 1)
```

Le refus remonte par le gestionnaire d'exception du projet, ce qui garde une seule enveloppe d'erreur pour toute l'API : `{"code": "trop_de_requetes", "message": "trop de requêtes sur cette route"}`, avec l'en-tête `Retry-After` posé sur la réponse. Le client sait alors s'il doit attendre et combien de temps, au lieu de boucler.

Ce compteur est en mémoire, et sa limite s'écrit plutôt qu'elle ne se découvre. Il vit dans le processus : deux processus lancés par le serveur tiennent deux compteurs, un redémarrage remet tout à zéro, et une fenêtre fixe laisse passer deux fois la limite à cheval sur deux fenêtres. Un compteur partagé, dans un cache en réseau, corrige les trois points ; il ajoute une dépendance que ce parcours n'installe pas, et cette limite se dit dans la documentation du service.

<a id="09-iii-ssrf"></a>

## III. SSRF

Jusqu'ici le client choisissait un volume. Il peut aussi choisir une destination, quand l'API accepte une adresse et fait la requête à sa place. Le serveur devient alors l'instrument, et le pare-feu ne voit rien passer d'anormal : la requête sort de l'intérieur.

### A. L'URL fournie par le client

Une SSRF (Server Side Request Forgery) se produit quand une API récupère une ressource distante à l'URL (Uniform Resource Locator) fournie par le client, sans la valider : l'application envoie alors une requête vers une destination qu'elle n'avait pas prévue, y compris derrière un pare-feu ou un réseau privé virtuel. La formulation est celle de la fiche API7:2023, et le point qui compte est le dernier : ce n'est pas la requête qui franchit une frontière, c'est le serveur qui parle depuis l'intérieur, où il a le droit de parler.

Deux évolutions rendent ce défaut fréquent. Les fonctionnalités qui prennent une adresse en entrée se sont multipliées : import d'un fichier depuis une adresse, aperçu d'un lien, appel sortant vers une adresse de notification, récupération d'une image de profil. Et les plateformes d'exécution exposent des canaux d'administration en HTTP (HyperText Transfer Protocol) sur des adresses prévisibles, ce qui donne à une requête sortante détournée des cibles toutes trouvées.

Le référentiel distingue la SSRF visible, dont la réponse revient à l'appelant, de la SSRF aveugle, où seul le comportement trahit le résultat : un temps de réponse plus long sur une adresse joignable, une erreur différente sur un service qui existe. La seconde se détecte plus difficilement et se corrige de la même façon.

Dans le labo, la route d'import accepte l'adresse d'un fichier de salles tenu par un partenaire, et rien ne la contrôle.

```python
# app/routes/import.py, version du labo
@app.post("/salles/import")
def importer_salles(source: str, session: Session = Depends(get_session)):
    contenu = httpx.get(source, follow_redirects=True, timeout=5).content
    return charger_csv(contenu, session)
```

Les deux options de cet appel sont deux défauts. `follow_redirects=True` laisse la destination finale être choisie par la réponse, donc par un tiers. Et l'absence de contrôle sur `source` fait de cette route un moyen d'atteindre toute adresse que le serveur sait joindre. La liste web de 2025, <https://owasp.org/Top10/2025/>, ne porte pas de catégorie SSRF : c'est dans le référentiel API que ce risque se lit, à la position API7.

> ⚠️ Le pare-feu ne répond pas à cette question. Il filtre ce qui entre et ce qui sort, et une SSRF est une requête sortante légitime du point de vue du réseau. Le contrôle se pose dans l'application, sur la valeur reçue, avant l'appel.

### B. Ce qu'une liste d'autorisation doit vérifier

Une liste d'autorisation est un ensemble fermé de valeurs acceptées, vérifié avant usage. Ici, quatre contrôles, dans cet ordre, parce que chacun rend le suivant moins utile à contourner.

| Ordre | Contrôle | Ce qu'il refuse | Ce qu'il ne voit pas |
| --- | --- | --- | --- |
| 1 | schéma | un schéma hors `http` et `https`, donc `file` ou tout autre protocole | rien du côté de l'hôte |
| 2 | hôte | une destination absente de la liste | une entrée de liste trop large |
| 3 | port | un port hors de ceux que le service attend | le service qui écoute sur un port attendu |
| 4 | redirection | une réponse qui renvoie vers un hôte hors liste | une redirection en plusieurs étapes |

Le quatrième contrôle est celui qu'on oublie, parce que le premier appel est correct : l'adresse vérifiée répond, et sa réponse désigne une autre destination que personne ne vérifie si le client suit les redirections tout seul. C'est pour cette raison que `follow_redirects` se désactive et que chaque saut repasse par la même fonction, avec un nombre de sauts plafonné.

```python
# app/securite/sortant.py
import socket
from ipaddress import ip_address
from urllib.parse import urlsplit

SCHEMAS = {"http", "https"}
HOTES = {"partenaire.example", "catalogue.example"}
PORTS = {80, 443}
SAUTS_MAX = 3


def resoudre_hote(nom: str) -> str:
    """Rend l'adresse du nom, par la résolution du système."""
    return socket.gethostbyname(nom)


class CibleRefusee(Exception):
    def __init__(self, motif: str) -> None:
        self.motif = motif


def verifier_cible(url: str, resoudre=resoudre_hote) -> str:
    """Quatre contrôles, dans cet ordre, puis la résolution de l'hôte."""
    parties = urlsplit(url)
    if parties.scheme not in SCHEMAS:
        raise CibleRefusee("schema_refuse")
    if parties.hostname not in HOTES:
        raise CibleRefusee("hote_refuse")
    try:
        port = parties.port
    except ValueError:
        raise CibleRefusee("port_refuse") from None
    if port is not None and port not in PORTS:
        raise CibleRefusee("port_refuse")
    adresse = ip_address(resoudre(parties.hostname))
    if adresse.is_private or adresse.is_loopback or adresse.is_link_local:
        raise CibleRefusee("adresse_interne")
    return url
```

Deux détails de cette fonction décident de sa solidité. La lecture de `parties.port` lève une erreur sur un port qui n'est pas un nombre, et une erreur non traitée rend un 500 au lieu d'un refus : le refus se pose donc là aussi. Et la résolution vient après les contrôles textuels, jamais avant, parce que le nom peut désigner une adresse interne alors qu'il ressemble à un nom public. La redirection, quatrième contrôle du tableau, ne tient pas dans cette fonction : elle appartient à la boucle qui appelle, puisque c'est la réponse qui la déclare et que la fonction n'a pas encore de réponse sous la main.

La résolution est passée en paramètre pour une raison de test : elle se remplace, et la fonction s'éprouve alors sans réseau, en posant elle-même la réponse attendue du système. Aucune requête ne sort de la machine, et le cas passant se pose avec une adresse publique. Le choix de cette adresse demande une vérification, parce que la bibliothèque standard tient les plages de documentation, 192.0.2.0/24, 198.51.100.0/24 et 203.0.113.0/24, pour privées : elles ne peuvent pas servir d'exemple d'adresse publique, et un test qui les prend échoue sur une règle juste. Une adresse publique ordinaire fait l'affaire : `8.8.8.8` est acceptée par la fonction ci-dessus, et le test remplace la résolution par une fonction qui la rend, sans aucun accès réseau.

Ce que cette fonction ne règle pas est un intervalle de temps. Entre la résolution, qui valide une adresse, et la connexion, qui en utilise une autre, le nom peut changer d'adresse : c'est le rebinding DNS (Domain Name System). La correction consiste à se connecter à l'adresse validée plutôt qu'au nom, ou à revérifier l'adresse au moment de la connexion. Le contrôle textuel seul ne suffit pas, et le dire vaut mieux que de le taire.

![Quatre contrôles en cascade sur une URL fournie par le client, ce que chacun refuse et les deux sorties possibles : l'appel part vers un hôte de la liste, ou aucun appel ne sort et le refus est journalisé.](assets/ssrf-liste-blanche.svg)

<a id="09-iv-isolation-inventaire-api-tierces"></a>

## IV. Isolation, inventaire, API tierces

Les trois sections précédentes corrigent une route. Celle-ci regarde ce qu'une route ne peut pas corriger : le réseau dans lequel elle tourne, l'ensemble des routes réellement exposées, et la confiance accordée à un service qui n'est pas le sien.

### A. API9 : le réseau isolé et la cible interne interdite

Deux protections se cumulent et ne se remplacent pas. La première est dans le code, c'est la liste d'autorisation de la section III. La seconde est dans le réseau : le mécanisme qui va chercher des ressources distantes s'exécute dans un segment qui n'atteint ni le réseau d'administration, ni les services internes, et son trafic sortant est filtré sur les seules destinations prévues.

L'intérêt du second dispositif apparaît sur une adresse que le premier attrape mal : le service de métadonnées d'une instance d'exécution répond sur une adresse locale au lien, `169.254.169.254`, sans authentification, et rend des informations d'identification à qui l'appelle depuis la machine. Une liste d'autorisation d'hôtes l'écarte, à condition d'être bien une liste fermée et de porter aussi sur l'adresse résolue : un contrôle écrit comme une liste d'interdictions, ou un contrôle qui ne regarde que le nom sans jamais la résolution, laisse passer cette destination dès qu'elle s'écrit en chiffres. Un réseau sortant fermé, lui, fait échouer la connexion avant qu'elle n'aboutisse. Sur le labo, ce contrôle ne se démontre pas : il n'y a pas d'instance. Le contrôle d'adresse, lui, s'éprouve sans réseau, en vérifiant que `169.254.169.254` est bien classée locale au lien.

La seconde moitié de la catégorie n'est pas du code mais un document : l'inventaire. Une API expose plus de points d'entrée qu'un site, et une route oubliée reste une route.

| Ce que l'inventaire porte | Pourquoi il évite un défaut |
| --- | --- |
| les hôtes et les versions réellement déployés | une version ancienne qui répond encore n'est plus maintenue par personne |
| les environnements par version | un environnement de recette joignable depuis l'extérieur expose ses données de test et sa configuration |
| les routes retirées du code mais encore servies | le déploiement a gardé l'ancienne image, et la route vit toujours |
| la documentation réellement publiée | une page d'essai ouverte décrit les routes qu'on croyait cachées |

### B. API10 : ne pas croire une API tierce

Un développement soigneux valide ce que l'utilisateur envoie et fait confiance à ce qu'un partenaire renvoie. La fiche API10:2023 nomme exactement ce déséquilibre : la donnée d'une API tierce est traitée avec des exigences plus faibles que la donnée d'un utilisateur, et l'attaquant attaque alors le service intégré plutôt que la cible directe.

Une réponse tierce est une entrée. Elle se valide comme telle : schéma, types, longueurs, nombre d'éléments, encodage attendu. Un champ texte qui arrive à la place d'un entier, une liste de deux mille entrées là où on en attendait dix, un contenu qui n'est pas le format annoncé, sont trois cas normaux d'une intégration et trois cas d'école d'une validation absente.

Le comportement quand le tiers ne répond plus se décide aussi, et se décide avant. Un délai d'attente court et explicite, un nombre d'essais borné, une dégradation qui rend une réponse honnête plutôt qu'une réponse partielle présentée comme complète. Et la réponse brute du tiers ne se relaie jamais au client : elle nomme des adresses, des versions et parfois des messages internes qui ne regardent personne. Le labo n'appelle aucun service tiers : le partenaire est simulé par un service local, qui rend le même format et permet d'éprouver les délais et les refus sans dépendre de l'extérieur.

> ⚠️ Un tiers n'est pas dans votre périmètre. Sa disponibilité, son format et sa sécurité ne se corrigent pas depuis votre dépôt. Ce qui se corrige, c'est ce que votre service fait de ce qu'il reçoit, et combien de temps il attend.

<a id="09-exercices"></a>

## Exercices

### Exercice 14 - Borner la route de liste

La route de liste du labo rend toutes les réservations d'une salle, et le jeu de données en compte deux cents pour la salle la plus remplie.

```python
@app.get("/salles/{salle_id}/reservations")
def lister_par_salle(salle_id: int, session: Session = Depends(get_session)):
    requete = select(Reservation).where(Reservation.salle_id == salle_id)
    return session.exec(requete).all()
```

1. ajoutez deux paramètres de requête, `limit` et `offset`, avec une valeur par défaut de 20 pour `limit`, une borne basse de 1 et une borne haute de 100 ; dites ce que rend le cadre applicatif pour `limit=500` ;
2. ajoutez sur cette seule route une limitation de 60 requêtes par minute et par client ;
3. donnez les deux refus avec leur code de statut et, pour celui du débit, l'en-tête qui indique quand revenir ;
4. dites ce que ce compteur ne couvre pas, en deux phrases.

<details>
<summary>Corrigé - Exercice 14</summary>

**1. La pagination bornée.** La borne haute passe par la validation du paramètre, et non par un test dans le corps de la fonction : une valeur hors bornes est refusée avant l'exécution, ce qui évite d'écrire deux fois la même règle.

```python
LIMITE_MAX = 100


@app.get("/salles/{salle_id}/reservations")
def lister_par_salle(
    salle_id: int,
    limit: int = Query(20, ge=1, le=LIMITE_MAX),
    offset: int = Query(0, ge=0),
    session: Session = Depends(get_session),
):
    requete = (
        select(Reservation)
        .where(Reservation.salle_id == salle_id)
        .order_by(Reservation.id)
        .offset(offset)
        .limit(limit)
    )
    return session.exec(requete).all()
```

Pour `limit=500`, la requête n'atteint jamais la fonction : le cadre applicatif rend 422 et nomme le paramètre fautif dans son corps de réponse. Ce corps est celui du cadre, pas l'enveloppe maison `{code, message}` ; si le projet veut une seule forme pour tous les refus, il ajoute un gestionnaire qui traduit l'erreur de validation.

**2. Le débit.** Le compteur compte les requêtes entrantes, par adresse cliente, sur une fenêtre d'une minute, et lève une exception que le gestionnaire du projet traduit en réponse.

```python
FENETRE = 60
MAX_REQUETES = 60
_compteurs: dict[str, tuple[int, float]] = {}


def verifier_debit(client: str) -> None:
    """Compte les requêtes d'un client sur une fenêtre fixe, et refuse au-delà."""
    maintenant = time.monotonic()
    compte, debut = _compteurs.get(client, (0, maintenant))
    if maintenant - debut >= FENETRE:
        compte, debut = 0, maintenant
    compte += 1
    _compteurs[client] = (compte, debut)
    if compte > MAX_REQUETES:
        raise RefusDebit(attente=int(FENETRE - (maintenant - debut)) + 1)
```

La dépendance s'accroche à la seule route visée : `Depends(verifier_debit)`, avec `request.client.host` en argument. Un compteur posé sur toute l'API aurait l'air plus sûr et aurait un autre effet, celui de faire payer à une route de lecture le prix d'une route d'écriture.

**3. Les deux refus.**

- `limit=500` rend 422, produit par la validation du paramètre, avant l'entrée dans la fonction.
- la soixante et unième requête dans la minute rend 429, avec l'en-tête `Retry-After` et un corps dans l'enveloppe maison :

```python
@app.exception_handler(RefusDebit)
def refus_debit(requete: Request, refus: RefusDebit) -> JSONResponse:
    return JSONResponse(
        status_code=429,
        content={"code": "trop_de_requetes", "message": "trop de requêtes sur cette route"},
        headers={"Retry-After": str(refus.attente)},
    )
```

Le 429 est défini par la RFC 6585, l'en-tête `Retry-After` par la RFC 9110. Sans cet en-tête, un client correct réessaie immédiatement et consomme le peu de budget qui lui reste.

**4. Ce que le compteur ne couvre pas.** Il vit dans la mémoire du processus : deux processus du serveur tiennent deux compteurs séparés, et un redémarrage remet le compte à zéro. Une fenêtre fixe, de plus, laisse passer jusqu'à deux fois la limite à cheval sur deux fenêtres. Un compteur partagé dans un cache en réseau corrige les deux points, au prix d'une dépendance que ce parcours n'installe pas.

</details>

### Exercice 15 - Une liste d'autorisation qui tient

La route d'import du labo récupère un fichier de salles à l'adresse que le client fournit.

```python
@app.post("/salles/import")
def importer_salles(source: str, session: Session = Depends(get_session)):
    contenu = httpx.get(source, follow_redirects=True, timeout=5).content
    return charger_csv(contenu, session)
```

La liste d'autorisation du service contient deux entrées : `partenaire.example` et `catalogue.example`. Les ports attendus sont 80 et 443.

1. écrivez `verifier_cible(url)` qui refuse, dans cet ordre, un schéma hors de `http` et `https`, un hôte absent de la liste, un port hors des deux attendus, puis une adresse résolue privée, de bouclage ou locale au lien ;
2. montrez comment une redirection est contrôlée, et pourquoi `follow_redirects=True` annule le travail des quatre contrôles ;
3. donnez les trois refus demandés, avec le code de statut et le corps ;
4. dites ce que le contrôle laisse passer entre la résolution et la connexion, et comment on le ferme.

<details>
<summary>Corrigé - Exercice 15</summary>

**1. Les quatre contrôles, puis la résolution.**

```python
import socket
from ipaddress import ip_address
from urllib.parse import urljoin, urlsplit

SCHEMAS = {"http", "https"}
HOTES = {"partenaire.example", "catalogue.example"}
PORTS = {80, 443}
SAUTS_MAX = 3


def resoudre_hote(nom: str) -> str:
    """Rend l'adresse du nom, par la résolution du système."""
    return socket.gethostbyname(nom)


class CibleRefusee(Exception):
    def __init__(self, motif: str) -> None:
        self.motif = motif


def verifier_cible(url: str, resoudre=resoudre_hote) -> str:
    """Quatre contrôles, dans cet ordre, puis la résolution de l'hôte."""
    parties = urlsplit(url)
    if parties.scheme not in SCHEMAS:
        raise CibleRefusee("schema_refuse")
    if parties.hostname not in HOTES:
        raise CibleRefusee("hote_refuse")
    try:
        port = parties.port
    except ValueError:
        raise CibleRefusee("port_refuse") from None
    if port is not None and port not in PORTS:
        raise CibleRefusee("port_refuse")
    adresse = ip_address(resoudre(parties.hostname))
    if adresse.is_private or adresse.is_loopback or adresse.is_link_local:
        raise CibleRefusee("adresse_interne")
    return url
```

L'ordre n'est pas décoratif : le schéma d'abord écarte `file`, que le reste ne filtrerait pas ; l'hôte ensuite évite de résoudre un nom inconnu ; le port avant la résolution évite une connexion sur un service interne qui écoute sur un port inhabituel. `resoudre` est un paramètre, ce qui permet de poser une fausse réponse dans un test, sans réseau.

**2. La redirection.** La réponse se lit sans la suivre, et chaque saut repasse par la même fonction.

```python
import httpx


def recuperer(url: str) -> bytes:
    cible = verifier_cible(url)
    for _ in range(SAUTS_MAX):
        reponse = httpx.get(cible, follow_redirects=False, timeout=5)
        if not reponse.is_redirect:
            return reponse.content
        cible = verifier_cible(urljoin(cible, reponse.headers["location"]))
    raise CibleRefusee("trop_de_sauts")
```

`follow_redirects=True` annule le travail parce que la vérification porte sur l'adresse de départ : la réponse peut désigner une adresse interne, et le client la suit sans que personne ne la relise. Le plafond de sauts évite en plus qu'une chaîne de redirections ne tourne indéfiniment.

**3. Les trois refus.** Ils remontent par un gestionnaire qui garde l'enveloppe unique du service.

- `ftp://partenaire.example/salles.csv` rend 400 avec `{"code": "schema_refuse", "message": "schéma non autorisé"}` ;
- `https://inconnu.example/salles.csv` rend 400 avec `{"code": "hote_refuse", "message": "hôte hors liste"}` ;
- `https://partenaire.example/salles.csv`, dont la résolution posée dans le test rend `169.254.169.254`, rend 400 avec `{"code": "adresse_interne", "message": "adresse interne refusée"}`. Aucune requête n'est émise : la fonction seule est appelée, avec une réponse de résolution fournie par le test.

Le code 400 est un choix : le client a fourni une valeur que le service n'accepte pas, ce n'est ni une erreur du serveur ni un problème d'authentification. Ce qui compte est que les trois refus se distinguent dans le corps et dans la trace, sinon l'exploitant ne saura pas laquelle des quatre règles a servi.

**4. Ce qui reste ouvert.** Entre la résolution, qui valide une adresse, et la connexion, qui en utilise une autre, le nom peut changer : c'est le rebinding DNS, et il rend vrai un contrôle qui l'était au moment du test. Deux façons de le fermer : se connecter à l'adresse validée plutôt qu'au nom, ou revérifier l'adresse au moment de la connexion. Le contrôle textuel seul ne suffit pas, et une liste d'autorisation qui ne vérifie que des noms se contourne avec un nom.

</details>

---

[← Chapitre précédent](08-cryptographie.md) · [Sommaire](Readme.md) · [Chapitre suivant →](10-journalisation-exceptions.md)
