[← Chapitre précédent](02-lire-les-top-10.md) · [Sommaire](Readme.md) · [Chapitre suivant →](04-injections.md)

# 03 - Contrôle d'accès défaillant

## Objectifs

Le chapitre précédent a établi les deux listes et la carte qui situe les vingt catégories sur
l'application de labo ; une famille de défauts reste à travailler. La première est aussi la
plus fréquente et la plus discrète : elle ne casse rien, elle laisse passer. Une route qui
répond à un jeton valide paraît correcte, et c'est exactement là que le contrôle manque.

À l'issue de ce chapitre, vous serez capable de :

- distinguer l'authentification de l'autorisation sur une même route ;
- lire l'objet d'un autre utilisateur, puis déplacer le contrôle côté serveur ;
- refuser par défaut une fonction que le rôle n'autorise pas ;
- maîtriser ce qu'une réponse expose, champ par champ ;
- écrire le test qui échoue avant le correctif et passe après.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. Deux questions, deux mécanismes](#03-i-deux-questions-deux-mécanismes)
- [II. La fonction sans droit](#03-ii-la-fonction-sans-droit)
- [III. L'objet d'un autre](#03-iii-l-objet-d-un-autre)
- [IV. Ce qui sort et ce qui entre](#03-iv-ce-qui-sort-et-ce-qui-entre)
- [V. Corriger et prouver](#03-v-corriger-et-prouver)
- [Exercices](#03-exercices)

<a id="03-i-deux-questions-deux-mécanismes"></a>

## I. Deux questions, deux mécanismes

Chaque appel de l'API (Application Programming Interface) de réservation pose deux questions,
et l'ordre compte : qui parle, puis ce que cette personne a le droit de faire. Les traiter
comme une seule produit la moitié de ces défauts : un jeton valide semble suffire.

### A. Authentifier n'autorise rien

Un jeton valide répond à une seule question : qui appelle. Il ne dit rien de ce que
l'appelant a le droit de faire, ni sur quel objet. Trois questions distinctes se cachent
derrière ce qu'on appelle souvent, en bloc, la sécurité d'une route.

| Question | Ce qui y répond | Refus attendu |
| --- | --- | --- |
| Qui parle ? | authentification | 401 |
| Cet appelant peut-il exécuter cette fonction ? | autorisation fonctionnelle | 403 |
| Cet appelant peut-il toucher cet objet précis ? | autorisation objet | 403 ou 404 |

L'application de labo sépare proprement la première question des deux autres. Une dépendance
lit le jeton et rend une identité ; c'est tout ce qu'elle prétend faire.

```python
# app/securite.py
class Appelant(BaseModel):
    """Identité portée par le jeton, et rien de plus."""
    identifiant: str  # "anna", "bilal", "chen"
    role: str         # "apprenant" ou "gestionnaire"


def refus(statut: int, code: str, message: str) -> HTTPException:
    """Refus au format de l'enveloppe unique du socle, {code, message}."""
    return HTTPException(status_code=statut, detail={"code": code, "message": message})


def utilisateur_courant(jeton: str = Depends(lire_jeton)) -> Appelant:
    """Établit qui appelle, ou refuse en 401 quand le jeton manque ou ne vaut rien."""
    return decoder(jeton)
```

Le défaut ne loge pas dans cette dépendance, qui fait son travail. Il loge dans la route qui
la reçoit et n'en lit rien.

```python
# app/routes/reservations.py
@router.get("/reservations/{reservation_id}", response_model=ReservationLue)
def lire_reservation(
    reservation_id: int,
    session: Session = Depends(get_session),
    appelant: Appelant = Depends(utilisateur_courant),
) -> Reservation:
    reservation = session.get(Reservation, reservation_id)
    if reservation is None:
        raise refus(404, "introuvable", "Réservation inconnue.")
    return reservation
```

Sans jeton, cette route rend 401 : l'authentification fonctionne. Avec le jeton d'anna, elle
rend la réservation demandée, quel qu'en soit le demandeur. Le paramètre `appelant` est
déclaré, injecté, et jamais lu. Un argument de dépendance qu'aucune ligne n'utilise est le
symptôme le plus lisible d'un contrôle manquant ; Ruff le signale comme argument inutilisé.

![Quatre contrôles successifs sur une même requête, le refus que chacun oppose et ce que son absence laisse passer : un jeton valide n'ouvre pas les trois portes suivantes.](assets/controle-acces-quatre-portes.svg)

### B. Le contrôle déplacé dans l'interface

Une application qui masque un bouton croit souvent avoir fermé une route. Ce qui est masqué,
c'est l'affichage : l'adresse reste, la route reste, et n'importe quel client HTTP (HyperText
Transfer Protocol) peut l'appeler. Le jeu semé du labo le montre sans effort : trois comptes,
six réservations, deux par compte, et l'identifiant 4 appartient à bilal.

```http
GET /reservations/4
Authorization: Bearer <jeton d'anna>

200 OK
{
  "id": 4,
  "salle_id": 2,
  "debut": "2027-01-20T14:00:00",
  "fin": "2027-01-20T16:00:00",
  "demandeur": "bilal",
  "effectif": 8
}
```

L'appelant a présenté un jeton valide, la route a vérifié ce jeton, puis elle a rendu l'objet
d'un autre. Rien dans cet échange ne dépend de l'identité : le filtre de la liste, dans
l'interface, ne protège que la liste.

| Où le contrôle est placé | Ce qu'il garantit |
| --- | --- |
| Un bouton ou un menu masqué | Rien : l'adresse reste appelable avec un autre client |
| Le filtre de la liste dans l'interface | Rien sur la route de détail, qui prend un identifiant |
| La documentation qui ne cite pas la route | Rien : une route absente du document répond quand même |
| Une dépendance de la route, côté serveur | Le seul endroit qui s'applique à tous les appelants |

Le client ne peut rien garantir, et ce n'est pas une question de qualité de code : le code du
client est livré, lisible et modifiable, et rien n'oblige personne à l'employer. Un contrôle
que le serveur n'exécute pas au moment de l'appel n'existe pas.

<a id="03-ii-la-fonction-sans-droit"></a>

## II. La fonction sans droit

Une route d'administration se reconnaît à ce qu'elle change pour tout le monde : créer une
salle en est une, annuler la réservation d'autrui aussi. Le défaut survient quand la fonction
est atteignable par un compte ordinaire, alors que le jeton de ce compte porte déjà le rôle
qui devrait l'en empêcher.

### A. A01 et API5 : rôle déclaré, rôle vérifié

Deux référentiels publics nomment ce défaut : A01:2025 - Broken Access Control, dans le
Top 10:2025 de l'OWASP (Open Worldwide Application Security Project,
<https://owasp.org/Top10/2025/>), et API5:2023 - Broken Function Level Authorization, dans
l'API Security Top 10 2023 (<https://owasp.org/API-Security/editions/2023/en/0x11-t10/>).
Le premier couvre la famille entière, le second la seule fonction appelée.

Sur le labo, `POST /salles` crée une salle, et c'est une fonction de gestion. Le jeton d'anna
porte `"role": "apprenant"`, aucune route ne lit ce champ, et l'appel aboutit : la création
rend 201 et la salle existe pour tout le monde.

Un rôle porté par un jeton est une déclaration d'identité, pas une permission : il faut le
confronter à une règle, sur le serveur, à chaque appel. Une dépendance le fait une fois pour
toutes les routes qui l'emploient.

```python
# app/securite.py
def exige_role(*roles: str):
    """Rend une dépendance qui refuse tout appelant hors des rôles nommés."""
    def controle(appelant: Appelant = Depends(utilisateur_courant)) -> Appelant:
        if appelant.role not in roles:
            raise refus(403, "acces_refuse", "Rôle insuffisant.")
        return appelant
    return controle


@router.post(
    "/salles",
    status_code=201,
    response_model=SalleLue,
    dependencies=[Depends(exige_role("gestionnaire"))],
)
def creer_salle(corps: SalleCreation, session: Session = Depends(get_session)) -> Salle:
    ...
```

Le corps d'un refus suit l'enveloppe unique du socle. Les trois codes métier,
`salle_indisponible`, `capacite_depassee` et `annulation_tardive`, décrivent des règles de
gestion et ne couvrent pas un refus d'autorisation : un tel refus porte son propre code, et ce
choix se documente.

### B. Refuser par défaut

Une liste d'interdictions laisse passer tout ce qu'elle n'a pas prévu, et une route ajoutée
six mois plus tard n'est dans aucune liste. La règle inverse est la seule qui tienne : une
route est fermée tant que quelqu'un n'a pas écrit qu'elle est ouverte. Reste à rendre cette
règle exécutable plutôt que déclarative.

Deux dispositifs se complètent. Le premier place l'exigence sur le routeur, si bien qu'une
route ajoutée à ce routeur hérite du contrôle sans que son auteur y pense. Le second est un
test qui échoue dès qu'une route d'écriture apparaît sans que personne ne l'ait déclarée.

```python
# tests/test_acces.py
ECRITURES_DECLAREES = {
    ("POST", "/salles"),
    ("POST", "/reservations"),
    ("DELETE", "/reservations/{reservation_id}"),
}


def test_toute_route_decriture_est_declaree():
    """Une route d'écriture ajoutée sans relecture fait échouer ce test."""
    constatees = {
        (methode, route.path)
        for route in app.routes
        for methode in getattr(route, "methods", set()) or set()
        if methode in {"POST", "PUT", "PATCH", "DELETE"}
    }
    assert constatees == ECRITURES_DECLAREES
```

Le test ne prouve pas qu'une route est bien protégée ; il prouve qu'aucune n'a été ajoutée en
silence. C'est ce que l'oeil humain rate de façon fiable. Le refus par défaut ne se décrète
pas, il s'obtient par un dispositif qui échoue quand on l'oublie.

<a id="03-iii-l-objet-d-un-autre"></a>

## III. L'objet d'un autre

Ici, la fonction est autorisée : l'appelant a bien le droit d'appeler cette route. Ce qui
change, c'est l'identifiant de l'objet dans le chemin, et la ressource suit. Le contrôle porte
alors sur la ligne précise que la requête va lire ou modifier.

### A. API1 : vérifier le propriétaire, pas l'existence

API1:2023 - Broken Object Level Authorization désigne exactement ce défaut : la route vérifie
que l'objet existe, et non que l'appelant y a droit. Le correctif tient en une condition, et il
doit laisser une trace au moment où il refuse.

```python
# app/securite.py
def charger_reservation(
    session: Session, reservation_id: int, appelant: Appelant, route: str
) -> Reservation | None:
    """Rend la réservation si l'appelant peut la voir, sinon None et une ligne de journal."""
    reservation = session.get(Reservation, reservation_id)
    if reservation is None:
        return None
    if reservation.demandeur != appelant.identifiant and appelant.role != "gestionnaire":
        journaliser_refus(
            "acces_refuse",
            code="proprietaire_different",
            route=route,
            cible=f"reservation:{reservation_id}",
            acteur=appelant.identifiant,
        )
        return None
    return reservation
```

Le refus est unique, et il ne dit rien à l'appelant : côté client, l'objet d'autrui et l'objet
inexistant rendent la même réponse vide, une réservation qu'on n'a pas le droit de voir
n'existant pas pour qui la demande. La distinction ne survit donc que dans le journal, à
condition de l'y écrire quand le code la connaît encore : le motif `proprietaire_different` dit
que l'objet existe et que son propriétaire n'est pas l'appelant, là où le code rendu au client
reste `introuvable`. Le gestionnaire échappe à la comparaison : sa lecture ne produit aucune
ligne de journal, faute d'écart à signaler.

> ⚠️ Un identifiant opaque ne corrige rien. Remplacer l'entier par une chaîne longue rend
> l'énumération plus lente, pas l'accès impossible : l'adresse circule dans les journaux, dans
> les liens partagés et dans les réponses. Le défaut est l'absence de condition, pas la forme
> de l'identifiant.

La route d'agenda, `GET /salles/{salle_id}/reservations`, ne pose pas la même question : elle
n'a pas de propriétaire à vérifier, l'occupation d'une salle étant publique dans
l'application. Ce n'est pas un contrôle d'objet qui lui manque, mais un schéma de sortie.

### B. Le choix entre 403 et 404

Un refus d'autorisation n'a pas de code unique imposé par le protocole, et c'est ce qui rend
le choix nécessaire. Trois codes se confondent facilement.

| Code | Signification | Quand il s'emploie |
| --- | --- | --- |
| 401 | Aucune identité valable n'a été présentée | Jeton absent, expiré ou invalide |
| 403 | L'identité est connue, le droit manque | Fonction réservée à un rôle |
| 404 | La ressource n'existe pas pour cet appelant | Objet d'autrui, ou identifiant inconnu |

La convention retenue sur le labo est la plus stricte : 403 pour une fonction interdite, 404
pour un objet d'autrui. Le raisonnement est simple. Une fonction interdite est publique dans la
documentation, et masquer son existence n'apprend rien à personne ; un objet d'autrui, lui, n'a
aucune raison d'être signalé comme existant, et un 403 confirmerait que l'identifiant essayé
correspond à une vraie réservation.

Ce qui est faux n'est pas le choix, c'est l'incohérence. Une route qui rend 403 sur un objet et
404 sur un autre rétablit par sa seule variété l'information qu'elle voulait taire. La décision
se prend une fois, s'écrit dans la documentation du dépôt, et les tests la fixent.

<a id="03-iv-ce-qui-sort-et-ce-qui-entre"></a>

## IV. Ce qui sort et ce qui entre

Les deux défauts de cette section sont symétriques, et tous deux portent sur les propriétés
d'un objet plutôt que sur son accès. L'un laisse sortir un champ que l'appelant n'a pas à
connaître ; l'autre laisse entrer un champ que le serveur écrit lui-même.

### A. API3 : le schéma de sortie comme contrôle

API3:2023 - Broken Object Property Level Authorization se corrige en nommant les champs, et la
classe qui les nomme est le contrôle. Sur le labo, deux lectures coexistent : l'agenda d'une
salle, ouvert à tout compte, et la réservation d'un demandeur, vue par son propriétaire ou par
un gestionnaire.

```python
# app/schemas.py
class PlageOccupee(BaseModel):
    """Ce qu'un compte quelconque peut savoir d'une réservation."""
    model_config = ConfigDict(from_attributes=True)

    debut: datetime
    fin: datetime
    effectif: int


class ReservationLue(PlageOccupee):
    """Ce que le demandeur et le gestionnaire voient en plus."""
    id: int
    salle_id: int
    demandeur: str
```

La route d'agenda déclare `response_model=list[PlageOccupee]`, la route de détail déclare
`ReservationLue`. Un appelant sans droit sur la ligne n'obtient jamais `demandeur`, et il n'y a
rien à retirer après coup dans le code de la route.

Sans `response_model`, FastAPI sérialise l'objet tel qu'il est, donc toutes ses colonnes, y
compris celles qu'on ajoutera au modèle la semaine prochaine. Un dictionnaire construit à la
main fige une liste de champs au jour où il a été écrit, et la table grandit sans lui.
`model_dump()` sur le modèle de table revient à ne rien déclarer du tout.

### B. L'écriture de masse

Le défaut symétrique consiste à prendre le modèle de table comme schéma d'entrée. Le client
choisit alors les colonnes qu'il remplit, et parmi elles celles qui devraient venir de
l'identité de l'appelant.

```python
# app/schemas.py
class ReservationCreation(BaseModel):
    """Ce que le client a le droit de fournir, et rien d'autre."""
    model_config = ConfigDict(extra="forbid")

    salle_id: int
    debut: datetime
    fin: datetime
    effectif: int
```

Avec ce schéma, `demandeur` n'est pas dans le corps de la requête, et la route l'écrit depuis
le jeton : `demandeur=appelant.identifiant`. Avec le modèle de table en entrée, un appelant
crée une réservation au nom d'un autre, et le jeu de données ne dit plus qui a fait quoi.

L'option `extra="forbid"` n'est pas le correctif : elle transforme en refus explicite un champ
inconnu que Pydantic ignorerait sinon, ce qui vaut mieux qu'un champ ignoré en silence. Le
correctif est que le champ n'appartienne pas au schéma. Deux schémas pour une même table ne
sont pas une duplication : ce sont deux contrats, l'un pour ce qui entre, l'autre pour ce qui
sort.

<a id="03-v-corriger-et-prouver"></a>

## V. Corriger et prouver

Un correctif d'autorisation recopié à cinq endroits est un correctif qui manquera au sixième.
Cette section ramène le contrôle à un seul endroit, puis écrit la preuve qui le tient.

### A. Une dépendance d'autorisation unique

La dépendance porte les deux contrôles à la fois : le rôle, puis la propriété de la ligne. Les
routes qui touchent une réservation la déclarent, et n'ont plus à y penser.

```python
# app/securite.py
def reservation_de_l_appelant(
    request: Request,
    reservation_id: int,
    session: Session = Depends(get_session),
    appelant: Appelant = Depends(utilisateur_courant),
) -> Reservation:
    """Rend la réservation, ou refuse selon la convention du projet."""
    route = f"{request.method} {request.url.path}"
    reservation = charger_reservation(session, reservation_id, appelant, route)
    if reservation is None:
        raise refus(404, "introuvable", "Réservation inconnue.")
    return reservation
```

Les deux routes qui manipulent une réservation deviennent courtes, et surtout identiques dans
leur façon de refuser.

```python
@router.get("/reservations/{reservation_id}", response_model=ReservationLue)
def lire_reservation(
    reservation: Reservation = Depends(reservation_de_l_appelant),
) -> Reservation:
    return reservation


@router.delete("/reservations/{reservation_id}", status_code=204)
def annuler_reservation(
    reservation: Reservation = Depends(reservation_de_l_appelant),
    session: Session = Depends(get_session),
) -> None:
    if reservation.debut - datetime.now() < DELAI_ANNULE:
        raise refus(409, "annulation_tardive", "Trop tard pour annuler.")
    session.delete(reservation)
    session.commit()
```

L'annulation porte deux règles de nature différente, et les séparer rend le code relisible. Le
droit d'agir sur la ligne est dans la dépendance, et vaut pour toutes les routes. Le délai
au-delà duquel l'annulation est refusée est une règle de gestion, propre à cette route, avec
son code métier. Une règle de gestion remontée dans la dépendance serait inutilisable ailleurs ;
un contrôle d'accès descendu dans le service serait oublié par la route suivante.

### B. Le test qui échoue avant

Trois attentes suffisent à couvrir la famille : sans jeton, sur l'objet d'un autre, sur une
fonction interdite. Les trois s'écrivent avant le correctif.

```python
# tests/test_acces.py
def test_sans_jeton_la_lecture_rend_401(client, reservation_de_bilal):
    assert client.get(f"/reservations/{reservation_de_bilal.id}").status_code == 401


def test_la_reservation_d_un_autre_rend_404(client, jeton_anna, reservation_de_bilal):
    reponse = client.get(
        f"/reservations/{reservation_de_bilal.id}", headers=jeton_anna
    )
    assert reponse.status_code == 404


def test_creer_une_salle_rend_403_pour_un_apprenant(client, jeton_anna):
    reponse = client.post(
        "/salles", json={"nom": "Atelier bois", "capacite": 12}, headers=jeton_anna
    )
    assert reponse.status_code == 403
```

Le premier lancement, sur l'application non corrigée, rend deux échecs et un succès : le test
du 401 passe déjà, puisque la dépendance d'authentification existe. Les deux autres échouent,
et le rapport affiche `assert 200 == 404` puis `assert 201 == 403` : la valeur obtenue, puis la
valeur attendue, sans qu'on ait eu à ouvrir le service. Après le correctif, la campagne rend
`3 passed`.

Le test qui passe avant le correctif n'est pas la preuve, et c'est le piège de cette section :
il documente un comportement déjà correct. La preuve est celle qu'on a vue rouge, puis verte.
Un test d'autorisation nomme d'ailleurs le refus, non la règle interne, sans quoi son intitulé
périme au premier remaniement.

<a id="03-exercices"></a>

## Exercices

### Exercice 5 - Placer le contrôle au bon endroit

Trois routes du labo sont reprises ci-dessous, avec le contrôle qu'elles appliquent
aujourd'hui.

1. `GET /salles/{salle_id}/reservations` rend l'agenda complet, `demandeur` compris, à tout
   appelant qui présente un jeton valide.
2. `DELETE /reservations/{reservation_id}` vérifie que l'appelant est gestionnaire, puis
   supprime la ligne.
3. `POST /reservations` accepte le champ `demandeur` quand le corps le contient, et le remplace
   par l'identité de l'appelant sinon.

1. Pour chacune, dites quel contrôle manque, sur quoi il porte (fonction, objet, propriété) et
   ce que le défaut laisse passer.
2. Dites laquelle des trois n'est pas un contrôle déplacé mais une règle absente, et pourquoi
   le client ne peut pas la porter.
3. Pour la première, nommez les champs que l'agenda doit exposer et celui qu'il ne doit pas
   exposer.

<details>
<summary>Corrigé - Exercice 5</summary>

**1. Ce qui manque, et ce que cela laisse passer.**

| Route | Contrôle manquant | Ce qui passe |
| --- | --- | --- |
| `GET /salles/{salle_id}/reservations` | propriété des champs, pas d'accès | Le nom de qui a réservé quoi, pour tous les comptes |
| `DELETE /reservations/{reservation_id}` | propriété de l'objet, et le cas du demandeur | Un gestionnaire peut tout annuler, un demandeur ne peut rien annuler |
| `POST /reservations` | règle d'écriture sur le champ `demandeur` | Une réservation au nom d'un autre |

La deuxième ligne mérite un mot : le contrôle existe, mais il est à la fois trop strict et
trop large. Trop strict, parce qu'un demandeur n'a plus le droit d'annuler sa propre
réservation ; trop large, parce que rien ne distingue l'annulation d'une ligne de gestion de
l'annulation d'une ligne quelconque. Une règle correcte nomme les deux cas.

**2. La règle absente.** C'est la troisième route. Il ne s'agit pas d'un contrôle mal placé
mais d'une écriture qui accepte une valeur venue du client pour un champ que le serveur
connaît déjà. Déplacer cette règle dans l'interface ne la corrige pas : le client peut être
remplacé, et le corps de la requête arrive de toute façon au serveur. La seule écriture juste
est `demandeur=appelant.identifiant`, et le champ sort du schéma d'entrée.

**3. Les champs de l'agenda.** `debut`, `fin` et `effectif` suffisent : ils disent quand la
salle est prise et pour combien de personnes, ce qui est l'information utile à un compte qui
cherche une salle. `demandeur` doit rester dehors, avec `id` et `salle_id`, qui n'apprennent
rien à un lecteur d'agenda. Le modèle `PlageOccupee` de la section IV porte ces trois champs.

</details>

### Exercice 6 - Écrire la dépendance de propriété

Le projet doit choisir un code pour l'objet d'autrui, et le tenir partout. La dépendance de la
section V rend 404 ; on demande ici la variante qui rend 403, pour comparer les deux.

1. Écrivez la variante 403 de la dépendance, en ne changeant que ce qui doit changer.
2. Donnez le code rendu par chacune des deux variantes dans les quatre situations suivantes :
   un gestionnaire appelle, le demandeur appelle, un autre apprenant appelle, l'identifiant
   n'existe pas.
3. Écrivez le test qui fixe le code choisi, et dites ce qu'il devient si le choix change.
4. Dites pourquoi le code rendu ne doit pas dépendre de l'identifiant appelé.

<details>
<summary>Corrigé - Exercice 6</summary>

**1. La variante 403.** La recherche ne filtre plus sur le demandeur, elle le compare après
chargement.

```python
# app/securite.py
def reservation_de_l_appelant_403(
    reservation_id: int,
    session: Session = Depends(get_session),
    appelant: Appelant = Depends(utilisateur_courant),
) -> Reservation:
    """Variante qui distingue l'objet d'autrui de l'objet inexistant."""
    reservation = session.get(Reservation, reservation_id)
    if reservation is None:
        raise refus(404, "introuvable", "Réservation inconnue.")
    if reservation.demandeur != appelant.identifiant and appelant.role != "gestionnaire":
        raise refus(403, "acces_refuse", "Réservation d'un autre compte.")
    return reservation
```

**2. Les quatre situations.**

| Situation | Variante 404 | Variante 403 |
| --- | --- | --- |
| Le gestionnaire appelle | 200 | 200 |
| Le demandeur appelle | 200 | 200 |
| Un autre apprenant appelle | 404 | 403 |
| L'identifiant n'existe pas | 404 | 404 |

La dernière ligne montre le prix de la variante 403 : ses deux dernières lignes diffèrent, donc
un appelant qui obtient 403 apprend que l'objet existe, et peut énumérer les identifiants
valides sans jamais lire une seule réservation.

**3. Le test.** C'est celui de la section V.B, à l'attente près : `assert reponse.status_code
== 403` dans la variante 403, et le nom du test suit le code choisi. Il ne dit pas que 404 est
meilleur : il dit que le projet a tranché, et il rend l'écart visible dès qu'une route s'en
écarte.

**4. Pourquoi le code ne dépend pas de l'identifiant.** Parce qu'un code variable devient une
information : si le 403 n'arrive que sur certains identifiants, la série des identifiants
répondants se reconstitue par observation, sans aucune lecture autorisée. Le code de refus doit
être le même pour tous les objets auxquels l'appelant n'a pas droit.

</details>

---

[← Chapitre précédent](02-lire-les-top-10.md) · [Sommaire](Readme.md) · [Chapitre suivant →](04-injections.md)
