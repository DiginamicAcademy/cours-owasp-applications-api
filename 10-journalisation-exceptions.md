[← Chapitre précédent](09-risques-api.md) · [Sommaire](Readme.md) · [Chapitre suivant →](11-TP-04-api-vulnerable.md)

# 10 - Journalisation, alerting et conditions exceptionnelles

## Objectifs

Les cinq familles corrigées jusqu'ici ont un point commun : on sait les reproduire à la demande, et on ne sait pas dire si quelqu'un les a tentées sur l'API (Application Programming Interface) en fonctionnement. Un correctif qui tient ne dit rien de ce qui se passe la nuit, ni de ce qu'on retrouvera après un incident.

À l'issue de ce chapitre, vous serez capable de :

- choisir les événements de sécurité qui méritent une ligne de journal ;
- écrire une entrée utile sans mot de passe, jeton ni donnée personnelle ;
- distinguer une erreur gérée d'une condition exceptionnelle mal traitée ;
- produire un message client qui n'apprenne rien à un attaquant ;
- provoquer l'événement et constater la trace.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

> ℹ️ Versions. Les sorties de ce chapitre ont été obtenues avec Python 3.13.5 et la bibliothèque standard seule, sans le framework installé : la ligne de journal vient de la fonction de journalisation exécutée hors de l'application, et non d'un service en marche. Le texte d'un message de journal dépend de la version qui l'écrit, et peut changer d'une version à l'autre.

## Sommaire

- [I. Journaliser pour décider](#10-i-journaliser-pour-décider)
- [II. Ce qui entre dans une entrée](#10-ii-ce-qui-entre-dans-une-entrée)
- [III. La condition exceptionnelle mal traitée](#10-iii-la-condition-exceptionnelle-mal-traitée)
- [IV. Échouer proprement](#10-iv-échouer-proprement)
- [V. Vérifier qu'une alerte se déclenche](#10-v-vérifier-quune-alerte-se-déclenche)
- [Exercices](#10-exercices)

<a id="10-i-journaliser-pour-décider"></a>

## I. Journaliser pour décider

Deux catégories se rejoignent dans ce chapitre, et elles ne parlent pas de la même chose. La neuvième de l'OWASP (Open Worldwide Application Security Project) Top 10, Security Logging and Alerting Failures, juge la trace : ce qu'on écrit, et ce qu'on en fait. La dixième, Mishandling of Exceptional Conditions, juge le comportement du code quand ce qui arrive n'était pas prévu, et ce comportement décide souvent de ce qui restera dans la trace. Un journal sans lecteur est une archive ; une exception avalée est un trou dans cette archive.

### A. Les événements qui méritent une ligne

Une ligne d'accès dit ce que l'API a répondu. Un événement de sécurité dit ce que quelqu'un a tenté. La différence n'est pas cosmétique : la première se compte par milliers à l'heure, la seconde doit rester assez rare pour qu'on la lise. Quatre événements suffisent à couvrir ce que le parcours a construit.

| Événement | Statut rendu | Ce qu'il établit | Niveau | Seuil d'alerte |
| --- | --- | --- | --- | --- |
| Échec d'authentification | 401 | un appelant présente des identifiants refusés | `WARNING` | 20 sur un même compte en 10 minutes |
| Refus d'autorisation | 403, ou 404 si le refus est masqué | un compte authentifié demande ce qu'il n'a pas le droit d'obtenir | `WARNING` | 5 sur un même compte en 10 minutes |
| Entrée rejetée | 400, 422 | une valeur ne respecte pas le contrat de la route | `INFO` | 50 sur une même route en 5 minutes |
| Erreur interne | 500 | le code a rencontré ce qu'il n'avait pas prévu | `ERROR` | 1, avec un destinataire nommé |

Le destinataire se nomme par ligne, et pas une fois pour toutes : les deux refus vont à
l'astreinte de sécurité, qui sait relire une série d'appels ; l'erreur interne va à l'équipe qui
exploite le service, puisque la cause est chez nous ; et le volume d'entrées rejetées va à celle
qui maintient les clients, puisque la cause est chez eux. Sans ce partage, le seuil de cinquante
entrées rejetées reste une intention : personne ne reçoit le message, donc personne ne le clôt.

La deuxième ligne paie une décision prise pour le contrôle d'accès. Le refus de servir l'objet d'un autre rend un 404 plutôt qu'un 403, pour ne pas confirmer l'existence de la réservation. Ce choix est bon côté client, et il rend l'incident invisible côté serveur : dans la réponse, une réservation absente et une réservation qui appartient à quelqu'un d'autre sont désormais identiques. Le journal est le seul endroit où la distinction survit, donc c'est à lui de la porter.

Le niveau n'est pas décoratif : il décide de ce qu'un filtre laisse passer en production. Une entrée rejetée écrite en `WARNING` noierait les refus d'autorisation sous les fautes de frappe d'un client, et l'alerte de la sous-section suivante ne verrait plus rien. Le niveau se choisit donc avec la même question que le seuil : qu'est-ce qui doit encore être visible quand on ne lit que les avertissements.

Tout le reste n'a pas besoin d'une ligne nommée. Un GET réussi, une route inconnue, un champ manquant sont déjà dans la ligne d'accès ; les nommer une seconde fois remplit le fichier sans ajouter de question à laquelle il répond.

Le troisième événement demande une précaution de lecture. Une entrée rejetée n'est pas la preuve d'une tentative : c'est une valeur qui ne respecte pas le contrat, ce qui arrive aussi à un client mal écrit. Une chaîne d'injection qui franchit la validation et casse plus loin ne produit pas de 422, mais un 500, et se retrouve donc dans la quatrième ligne. Les deux se lisent ensemble, jamais séparément.

### B. Un événement sans alerte n'existe pas

Le second mot de cette catégorie est alerting, et c'est celui qu'on oublie. Une ligne que personne ne lit est un stockage. Trois éléments font d'une ligne une alerte : un motif qui se reconnaît sans réflexion, un seuil avec une fenêtre, et un destinataire nommé qui sait quoi faire quand il reçoit le message.

Le seuil se pose sur un rythme, jamais sur une unité. Un échec d'authentification isolé est un doigt qui glisse ; vingt sur le même compte en dix minutes est une tentative. Alerter sur le premier cas produit une centaine de messages par jour, et le cent-unième, celui qui compte, se supprime avec les autres. C'est le coût réel d'une alerte mal réglée : elle ne rate pas seulement un signalement, elle abîme la crédibilité de tous les suivants.

L'alerte de sécurité ne remplace pas celle du service, et l'inverse est vrai aussi. L'une répond à "le service fonctionne-t-il", l'autre à "quelqu'un essaie-t-il". La première se déclenche sur une latence ou un taux d'erreur, la seconde sur une forme d'appel. Un pic de refus d'autorisation ne dégrade aucune métrique : le service répond vite, et bien. C'est précisément pour cela qu'il faut le compter à part.

Le destinataire nommé suppose une procédure, pas une adresse. Une alerte qui arrive dans une boîte partagée sans consigne produit une question, pas une action : qui la regarde, ce qu'il fait, et où il note que c'est clos. Une alerte sans clôture revient chaque semaine, puis chaque jour, et finit par être filtrée comme le reste.

Le message, lui, tient en quatre éléments : l'événement et son motif, le compte visé, le nombre atteint dans la fenêtre, et la route. Ce qui s'est ajouté en cinquième est presque toujours la valeur essayée, et c'est exactement ce qu'il faut laisser dehors.

> ⚠️ Une alerte sort du périmètre. Elle part par messagerie ou par courriel, chez des gens qui n'ont pas accès à la base. Ce qui y figure est publié : un compte, un nombre, une route, jamais la valeur refusée, jamais le jeton présenté.

<a id="10-ii-ce-qui-entre-dans-une-entrée"></a>

## II. Ce qui entre dans une entrée

Le format de la ligne est déjà décidé ailleurs dans le parcours : une ligne par événement, des champs nommés, un formateur unique. Ce n'est pas le sujet ici. Ce qui change pour un événement de sécurité tient en trois champs qu'on interrogera vraiment, et en une valeur qu'il ne faut jamais écrire.

### A. Horodatage, acteur, identifiant de corrélation

| Champ | Contenu | Ce qu'il permet | Ce qui casse sans lui |
| --- | --- | --- | --- |
| `horodatage` | date et heure avec son décalage, exprimées en UTC (Coordinated Universal Time) | ordonner deux lignes, joindre le journal de l'application et celui du mandataire | deux machines qui datent différemment rendent toute corrélation fausse |
| `acteur` | identifiant technique `u_7`, ou `anonyme` | attribuer une série d'appels à un compte sans nommer une personne | on ne peut pas répondre à "combien de comptes sont visés" |
| `request_id` | identifiant tiré à l'entrée de la requête, puis propagé | relier toutes les lignes d'un même appel, et rendre l'incident citable par le client | un incident signalé par un tiers ne se retrouve plus |

L'acteur n'est pas le demandeur. La réservation porte un nom de personne ; la ligne de journal ne le porte pas. Un identifiant technique remplit le même rôle et survit à un changement de nom comme à une fusion de comptes, alors qu'un nom écrit dans un journal y reste.

Le troisième champ a un second usage, qui n'apparaît qu'en section IV : c'est le seul élément que le client recevra, et donc le seul par lequel un incident signalé de l'extérieur peut être retrouvé. Il est tiré au hasard, court et non devinable. Un compteur incrémental ne convient pas, parce qu'il permettrait d'énumérer les requêtes des autres.

Le formateur de la ligne existe déjà ; ce qui s'ajoute est la fonction qui décide des champs d'un événement de sécurité, et le refus d'un motif inventé.

```python
# app/securite.py
MOTIFS = (
    "identifiants_invalides",
    "role_insuffisant",
    "proprietaire_different",
    "format_invalide",
)


def evenement_securite(
    logger: logging.Logger,
    nom: str,
    *,
    request_id: str,
    acteur: str,
    route: str,
    motif: str | None = None,
    niveau: int = logging.WARNING,
) -> None:
    """Écrit un événement de sécurité, avec un motif pris dans une liste fermée."""
    if motif is not None and motif not in MOTIFS:
        raise ValueError(f"motif hors liste : {motif}")
    champs = {"request_id": request_id, "acteur": acteur, "route": route}
    if motif is not None:
        champs["motif"] = motif
    logger.log(niveau, nom, extra=champs)
```

Le niveau est un paramètre, et son défaut suit la ligne la plus fréquente du tableau de la
section I : `WARNING` pour les deux refus. L'entrée rejetée s'écrit avec `logging.INFO`,
l'erreur interne avec `logging.ERROR` ; le défaut évite de répéter le niveau sur les deux cas
majoritaires, et les deux autres se nomment à l'appel, là où le tableau les décrit.

Deux appels, le premier sur une connexion refusée, le second sur l'objet d'un autre, produisent ces deux lignes.

```text
{"horodatage": "2026-12-10T08:19:52+00:00", "niveau": "WARNING", "evenement": "refus_authentification", "request_id": "3f9a1c", "acteur": "anonyme", "route": "POST /auth/login", "motif": "identifiants_invalides"}
{"horodatage": "2026-12-10T08:19:52+00:00", "niveau": "WARNING", "evenement": "refus_autorisation", "request_id": "7c21be", "acteur": "u_7", "route": "GET /reservations/42", "motif": "proprietaire_different"}
```

La première établit qu'un compte a été visé sans qu'on sache lequel, ce qui est exactement ce qu'on sait d'une tentative sur un identifiant. La seconde établit qu'un compte authentifié a demandé une réservation qui n'est pas la sienne, et que la demande a été refusée. Aucune des deux ne dit ce qui a été essayé, et c'est le sujet de la sous-section suivante.

### B. Ce qui n'y entre jamais

La liste des champs autorisés est déjà la règle pour les lignes d'accès : on écrit les sept champs décidés en revue, jamais une liste de noms à masquer, qui laisse toujours passer le suivant. Sur un événement de sécurité, la tentation se déplace. Le champ le plus informatif est la valeur qui a été refusée, et c'est précisément celle qu'il ne faut pas écrire : le mot de passe saisi sur une connexion échouée, le jeton présenté et rejeté, l'adresse qui a échoué à la validation.

La règle tient en une substitution : le motif remplace la valeur. Un code pris dans une liste fermée dit pourquoi l'appel a été refusé, sans dire ce qui a été tenté, et la liste est assez courte pour être relue en revue de code.

| Motif | Ce qu'il établit |
| --- | --- |
| `identifiants_invalides` | le couple présenté ne correspond à aucun compte, ou le mot de passe est faux |
| `role_insuffisant` | le compte existe et son rôle ne couvre pas la fonction appelée |
| `proprietaire_different` | l'objet existe et son propriétaire n'est pas l'appelant |
| `format_invalide` | la valeur ne respecte pas le contrat de la route |

Les deux lignes qui suivent décrivent le même incident. La première est celle qu'on écrit par facilité, la seconde celle qui tient.

```text
refus_autorisation acteur=u_7 route=GET /reservations/42 jeton=<presente> valeur_comparee=<nom du proprietaire>
refus_autorisation acteur=u_7 route=GET /reservations/42 motif=proprietaire_different
```

La première ne fuit pas seulement un secret : elle nomme le propriétaire légitime de la réservation, ce qui met une donnée personnelle dans un fichier qui sera exporté, agrégé et conservé. La seconde suffit à décider, parce que la question posée au journal n'est pas "quelle valeur a été comparée" mais "combien de fois, sur quel compte, sur quelles routes".

Le contrôle qui tient cette règle est un test, et il coûte dix lignes. Il n'interdit pas des champs, il exige un jeu exact : toute addition devient un acte explicite, et un champ ajouté à la hâte en pleine correction fait échouer la campagne.

```python
def test_evenement_securite_tient_dans_un_jeu_de_champs_ferme(caplog):
    with caplog.at_level(logging.WARNING, logger="app.securite"):
        evenement_securite(
            logger,
            "refus_autorisation",
            request_id="7c21be",
            acteur="u_7",
            route="GET /reservations/42",
            motif="proprietaire_different",
        )
    entree = json.loads(FormateurUneLigne().format(caplog.records[0]))
    assert set(entree) == {
        "horodatage",
        "niveau",
        "evenement",
        "request_id",
        "acteur",
        "route",
        "motif",
    }
```

Une question reste ouverte une fois les champs choisis : combien de temps on garde. Un journal de sécurité conservé trois jours ne sert à rien pour un incident découvert une semaine plus tard, et un journal conservé sans limite accumule des données que personne n'a décidé de garder. La durée se fixe avec la même exigence que le contenu : ce qu'on doit pouvoir reconstituer, et sur quelle profondeur. Une durée par défaut n'est pas une décision, c'est un oubli.

> ⚠️ Un journal est souvent moins protégé que la base qu'il décrit : sans contrôle d'accès, exporté vers un tiers, conservé selon une durée décidée par défaut. La règle de cette sous-section tient même quand le fichier fuit, et c'est ce qui la distingue d'une précaution.

<a id="10-iii-la-condition-exceptionnelle-mal-traitée"></a>

## III. La condition exceptionnelle mal traitée

La dixième catégorie du Top 10 est nouvelle dans l'édition 2025, et elle ne parle pas d'erreur mais de comportement. Un programme prévoit un flux, et ce qui arrive n'y ressemble pas : une valeur nulle, une ressource disparue entre deux requêtes, une réponse d'une autre forme que celle attendue. Ce que le code fait alors décide à la fois de la réponse et de la trace, et les deux défauts possibles sont symétriques : trop taire, ou trop montrer.

### A. Une capture trop large

Le défaut commence par une intention défendable, celle de ne jamais renvoyer une erreur brute à un client.

```python
# app/routes/reservations.py
@app.get("/salles/{salle_id}/reservations")
def reservations_de_la_salle(salle_id: int, session: SessionDep):
    """Rend les réservations d'une salle."""
    try:
        salle = session.get(Salle, salle_id)
        return list(session.exec(
            select(Reservation).where(Reservation.salle_id == salle.id)
        ))
    except Exception:
        return {"code": "erreur_interne", "message": "Une erreur est survenue."}
```

Trois conséquences, et la troisième est la plus chère.

1. La réponse est incohérente. Le statut reste 200, alors qu'aucune réservation n'a été rendue, et le corps change de forme selon le chemin pris. Le client qui attend une liste reçoit une enveloppe d'erreur avec le code du succès, échoue dans son propre analyseur, et rapporte un défaut d'API là où le défaut est ailleurs. Une salle absente produit exactement le même résultat, par un `AttributeError` sur `salle.id`, avalé comme le reste.
2. L'incident devient invisible. L'exception ne traverse plus le serveur, donc celui-ci n'écrit plus rien, et le gestionnaire qui écrit la ligne d'erreur n'est jamais appelé. Il ne reste aucune trace, aucun identifiant de corrélation, et l'alerte de la section I ne se déclenche pas. Le défaut du corps est visible côté client ; le défaut de trace est invisible, et c'est celui qu'on paie six mois plus tard.
3. La cause est perdue. Un `except Exception` sans `as` et sans remontée interrompt la chaîne. Quand quelqu'un signalera le problème, il faudra le reproduire au hasard, parce que l'information qui aurait suffi à le dater, le situer et l'attribuer a été jetée à l'endroit précis où elle était disponible.

Ce qu'on attrape, c'est ce qu'on sait nommer et dont on sait répondre : l'erreur métier du parcours, l'erreur de validation, l'absence d'une ressource. Le reste remonte, et c'est le gestionnaire global de la section IV qui le reçoit, avec son contexte. Un `try` qui attrape `Exception` autour d'une route affirme que cette route n'a pas de panne imprévue, ce qui n'est jamais vrai.

### B. Une trace recopiée au client

Le défaut symétrique consiste à rendre la cause au client, avec l'intention de l'aider à corriger. Deux gestes y mènent : recopier le message de l'exception dans le corps de la réponse, et laisser le mode debug actif sur un environnement qui n'est pas un poste de développement.

```python
    except Exception as exc:
        return JSONResponse(
            status_code=500,
            content={"code": "erreur_interne", "message": str(exc)},
        )
```

Ce que `str(exc)` rend dépend de l'exception, et c'est ce qui rend le défaut difficile à voir en relecture. Sur une erreur de conversion, une phrase inoffensive ; sur une erreur de base, la requête et parfois la valeur qui l'a fait échouer ; sur une erreur d'attribut, le nom d'un objet interne et son type. La même ligne produit une fuite un jour sur dix, et personne ne la relit le jour où elle fuit.

Une pile d'appels complète, elle, ne laisse aucun doute sur ce qu'elle donne à lire :

- des chemins absolus, qui portent souvent un nom de personne et toujours une organisation de fichiers ;
- les versions exactes des bibliothèques, qu'un audit de dépendances rapproche ensuite des avis publiés ;
- la requête envoyée à la base, avec le modèle de données et parfois une valeur ;
- des routes et des noms internes qui ne figurent dans aucun inventaire publié.

Les deux réponses qui suivent rendent le même incident. La première est un cadeau à qui explore, la seconde ne dit rien.

```text
HTTP/1.1 500 Internal Server Error
{"detail": "Traceback (most recent call last):\n  File \"/srv/app/routes/reservations.py\", line 41..."}

HTTP/1.1 500 Internal Server Error
X-Request-ID: b04d5e
{"code": "erreur_interne", "message": "Une erreur interne est survenue."}
```

Le second corps ne perd rien d'utile. Le client ne peut rien faire de la cause, il peut seulement signaler l'incident, et l'identifiant de corrélation est ce qui rend le signalement exploitable.

Ce que le premier corps donne n'est d'ailleurs pas seulement une information, c'est un vocabulaire. L'appel suivant n'explorera pas au hasard : il nommera les routes, les paramètres, les tables et les versions qui viennent d'être lus. Une pile d'appels rendue une fois vaut une carte de l'application, et c'est pour cela qu'elle ne se rend jamais.

Reste le cas du mode debug resté actif. Il rend une page entière, avec la trace complète, les variables locales et parfois un interpréteur de code dans la page. Ce n'est plus une question de journalisation mais de configuration, et la correction est un réglage, pas une ligne de code.

<a id="10-iv-échouer-proprement"></a>

## IV. Échouer proprement

Un même incident produit deux messages, avec deux lecteurs et deux durées de vie. Celui du client vit une seconde et doit lui dire quoi faire ; celui du serveur vit des mois et doit permettre de reconstituer ce qui s'est passé. Les confondre est la cause commune des deux défauts de la section précédente.

### A. Ce que le client apprend

L'enveloppe d'erreur du parcours ne change pas : `code` et `message`, rien de plus. L'identifiant de corrélation voyage dans un en-tête de réponse, `X-Request-ID`, posé par le middleware à partir de la même valeur que la ligne de journal. Un client qui veut signaler un incident n'a donc pas de corps à analyser, seulement un en-tête à recopier.

| Statut | Ce que le client peut faire | Ce que le corps lui apprend |
| --- | --- | --- |
| 400, 422 | corriger son appel | le ou les champs en défaut, jamais leur valeur refusée |
| 401 | présenter des identifiants valides | que l'authentification a échoué, sans dire laquelle des deux parties est fausse |
| 403 | demander un droit | que le droit manque, sans nommer la règle interne |
| 404 | rien | que la ressource n'existe pas, ou qu'elle n'est pas la sienne |
| 500 | signaler l'incident avec la référence | qu'une erreur interne est survenue, et l'identifiant pour la retrouver |

Les erreurs de la première ligne sont des décisions : le client peut agir, et le message doit l'y aider. Les suivantes sont des constats : la seule action possible est de changer d'identité, de droit ou de cible, ou de signaler. Un message qui explique la règle interne satisfait la curiosité du premier cas et renseigne l'explorateur du second.

Le gestionnaire global traduit ce partage en code. Il écrit la ligne, puis rend l'enveloppe.

```python
# app/main.py
from uuid import uuid4


@app.exception_handler(Exception)
async def erreur_interne_handler(request: Request, exc: Exception) -> JSONResponse:
    """Rend une enveloppe stable et garde la cause côté serveur."""
    request_id = getattr(request.state, "request_id", None) or uuid4().hex[:6]
    logger.error(
        "erreur_interne",
        exc_info=exc,
        extra={
            "request_id": request_id,
            "acteur": acteur_courant(request),
            "route": f"{request.method} {request.url.path}",
        },
    )
    return JSONResponse(
        status_code=500,
        content={
            "code": "erreur_interne",
            "message": "Une erreur interne est survenue.",
        },
        headers={"X-Request-ID": request_id},
    )
```

Un gestionnaire ainsi écrit n'attrape pas les erreurs de programmation pour les cacher : il les rend visibles au bon endroit. La réponse au client est stable et sans contenu ; la ligne de journal, elle, porte la cause.

Il ne reçoit pas tout, et c'est heureux. Les exceptions que le framework sait déjà traduire, l'erreur de validation et le refus porté par `HTTPException`, gardent leur traitement et leur statut : c'est ce qui permet aux refus des sections précédentes de rester des 403 et des 404 au lieu de devenir la ligne d'erreur interne. Un gestionnaire global qui les intercepterait transformerait chaque refus en incident, et ferait disparaître la distinction que la section I demande de journaliser.

### B. Ce que le serveur garde

La ligne d'erreur interne garde quatre choses, et il n'y en a pas de cinquième : la cause avec sa pile, la route et la méthode, l'acteur, et l'identifiant de corrélation qui relie le tout. Voici la ligne obtenue en exécutant ce chemin sous Python 3.13.5, avec une division par zéro tenant lieu d'erreur métier ; les chemins absolus de la pile sont masqués ici, pour la raison que donne la section III.

```text
{"horodatage": "2026-12-10T08:19:52+00:00", "niveau": "ERROR", "evenement": "erreur_interne", "request_id": "b04d5e", "acteur": "u_7", "route": "GET /salles/2/reservations", "trace": ["Traceback (most recent call last):", "  File \"<chemin masqué>\", line 89, in <module>", "    places_restantes(12, 0)", "  File \"<chemin masqué>\", line 85, in places_restantes", "    return capacite / effectif", "ZeroDivisionError: division by zero"]}
```

La pile tient dans un champ de la ligne, et non à sa suite. Sans ce champ, le formateur qui rend une ligne par événement jetterait la trace au moment de l'écrire : il ne garde que ce qu'on lui a appris à garder. C'est le point où deux exigences se rencontrent, un journal lisible par une machine et une cause complète, et il se règle dans le formateur, une fois.

Pour que la cause soit celle du fond et non celle de la surface, la remontée se fait avec `from`. Sans lui, le gestionnaire journalise l'exception qu'on a levée et perd celle qui l'a provoquée ; avec lui, la chaîne porte les deux, et la ligne dit où le défaut est né plutôt que là où il a été traduit.

```python
    except SQLAlchemyError as exc:
        raise ErreurMetier(
            statut=503, code="base_indisponible", message="Le service est indisponible."
        ) from exc
```

La ligne s'écrit une fois, et à un seul endroit. Un service qui journalise l'erreur qu'il traduit, puis le gestionnaire qui journalise l'exception qu'il reçoit, produisent deux entrées pour un incident, avec deux causes qui ne se ressemblent pas. La règle est celle du corps d'erreur : une décision, un écrit. Ce qui remonte se journalise à l'arrivée, et ce qui est traduit se journalise là où il est traduit.

> 💡 Le journal se relit à froid. Prendre dix lignes au hasard et essayer de raconter l'incident qu'elles décrivent est le seul contrôle de lisibilité qui vaille : s'il manque une information, c'est qu'elle n'a jamais été écrite.

<a id="10-v-vérifier-quune-alerte-se-déclenche"></a>

## V. Vérifier qu'une alerte se déclenche

Une alerte qu'on n'a jamais vue se déclencher n'est pas une alerte, c'est une intention. La vérification tient en trois requêtes, choisies pour produire trois événements différents, et en une lecture du fichier de journal.

### A. Provoquer le cas

| Requête | Statut attendu | Événement attendu | Ce qui doit manquer |
| --- | --- | --- | --- |
| connexion avec un mot de passe faux | 401 | `refus_authentification` | le mot de passe, le compte saisi |
| réservation de `u_9` demandée avec le jeton de `u_7` | 404 | `refus_autorisation` | le nom du demandeur, le jeton |
| liste des réservations d'une salle supprimée entre-temps | 500 | `erreur_interne` | la pile dans la réponse |

Les trois se lancent avec `curl`, et la réponse porte l'en-tête `X-Request-ID`. C'est cette valeur qu'on cherche ensuite dans le journal, et non l'heure approximative de l'essai.

La vérification se rejoue à chaque livraison, et pas une fois pour toutes. Une route réorganisée peut cesser d'écrire son événement sans que rien ne casse : le refus continue de refuser, et la ligne disparaît. Personne ne s'en aperçoit avant l'incident, c'est-à-dire au moment où elle aurait servi.

```bash
curl -i -X POST http://127.0.0.1:8000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"utilisateur": "u_7", "mot_de_passe": "faux"}'
```

Quatre contrôles se font sur chaque ligne, dans cet ordre : l'identifiant de la réponse est celui de la ligne ; le motif appartient à la liste fermée ; la pile est présente pour l'erreur interne et absente pour les deux refus ; aucune valeur essayée n'y figure. Le dernier est celui qu'on oublie, parce que les trois premiers se voient d'un coup d'oeil et le quatrième demande de chercher.

Une ligne peut aussi manquer pour une raison de placement. Le premier événement du tableau, l'échec d'authentification, survient dans une dépendance, avant que la route soit appelée : écrit dans le corps de la route, il ne serait jamais écrit. Chaque événement se journalise là où la décision est prise, et non là où l'on suppose que le flux passe. Un journal dont une branche n'écrit rien ne se distingue pas d'un journal où cette branche n'a jamais été prise.

Le seuil de la section I se vérifie de la même façon. Une règle réglée à cinq refus d'autorisation en dix minutes se teste avec six requêtes, pas avec une intuition : on franchit le seuil et on constate que le message arrive, chez le destinataire nommé, avec le compte et le nombre. Une règle qu'on n'a pas franchie une fois n'est pas une règle, c'est une ligne de configuration.

### B. Ce que le module précédent a déjà posé

L'API porte déjà une chaîne de journalisation : un middleware qui ouvre et ferme chaque requête, un formateur qui rend une ligne JSON (JavaScript Object Notation), un identifiant de corrélation propagé, et une liste de champs autorisés. Rien de cela n'est à refaire. Le refaire créerait deux formats concurrents, donc deux endroits où chercher un incident et deux jeux de règles pour dire ce qu'on a le droit d'écrire.

| Déjà en place | Ce que ce chapitre ajoute |
| --- | --- |
| le middleware qui mesure chaque requête | rien : il tire déjà l'identifiant de corrélation |
| le formateur JSON et son jeu de champs | un champ `motif`, et la pile quand il y en a une |
| la propagation de l'identifiant | son retour au client dans `X-Request-ID` |
| la liste des champs autorisés | la liste fermée des motifs |
| une ligne d'accès par requête | un événement nommé, pour les quatre cas de la section I.A |

Le contrôle qui dit si l'ajout est propre tient en une phrase : chaque requête refusée doit laisser exactement deux lignes, une d'accès et une de sécurité. Si le middleware se met à écrire ce que le gestionnaire écrit déjà, le compte double, et un compteur qui compte double rend faux tous les seuils de la section I.

<a id="10-exercices"></a>

## Exercices

### Exercice 16 - Journaliser un refus sans fuite

La route de consultation d'une réservation a reçu son contrôle d'accès : un appelant authentifié qui demande la réservation d'un autre reçoit un 404, sans confirmation d'existence. Le refus n'est journalisé nulle part.

```python
@app.get("/reservations/{reservation_id}")
def lire_reservation(
    reservation_id: int,
    request: Request,
    session: SessionDep,
    utilisateur: UtilisateurDep,
):
    """Rend une réservation à son propriétaire."""
    reservation = session.get(Reservation, reservation_id)
    if reservation is None or reservation.demandeur != utilisateur.nom:
        raise HTTPException(status_code=404, detail="Reservation introuvable")
    return reservation
```

1. écrivez l'événement de refus, avec ses trois champs et son motif, en distinguant l'objet absent de l'objet d'un autre ;
2. montrez la ligne obtenue, et dites ce qu'elle permet de décider ;
3. listez ce qui n'y figure pas, et pourquoi chaque absence est volontaire ;
4. donnez le contrôle qui empêcherait un champ de s'ajouter plus tard sans qu'on le voie.

<details>
<summary>Corrigé - Exercice 16</summary>

**1. L'événement, et la distinction qui compte.**

```python
@app.get("/reservations/{reservation_id}")
def lire_reservation(
    reservation_id: int,
    request: Request,
    session: SessionDep,
    utilisateur: UtilisateurDep,
):
    """Rend une réservation à son propriétaire, et journalise le refus."""
    reservation = session.get(Reservation, reservation_id)
    if reservation is None:
        raise HTTPException(status_code=404, detail="Reservation introuvable")
    if reservation.demandeur != utilisateur.nom:
        evenement_securite(
            logger,
            "refus_autorisation",
            request_id=request.state.request_id,
            acteur=utilisateur.identifiant,
            route=f"GET /reservations/{reservation_id}",
            motif="proprietaire_different",
        )
        raise HTTPException(status_code=404, detail="Reservation introuvable")
    return reservation
```

Les deux conditions rendent le même 404 et ne disent pas la même chose au journal. Une seule condition, comme dans l'énoncé, produirait un événement de refus d'autorisation pour une réservation qui n'a jamais existé : la ligne mentirait, et le seuil de la section I compterait des tentatives qui n'en sont pas. C'est la contrepartie exacte de la décision de rendre 404 plutôt que 403.

**2. La ligne obtenue.**

```text
{"horodatage": "2026-12-10T08:19:52+00:00", "niveau": "WARNING", "evenement": "refus_autorisation", "request_id": "7c21be", "acteur": "u_7", "route": "GET /reservations/42", "motif": "proprietaire_different"}
```

Elle permet trois décisions. Compter les refus par compte, ce qui distingue une erreur de client d'une exploration. Repérer une énumération, parce que la route porte l'identifiant demandé et que la suite des lignes montre un compte qui parcourt des réservations qui ne sont pas les siennes. Retrouver l'appel précis dans la journée, par l'identifiant de corrélation, quand un appelant affirme avoir reçu un 404 sur une réservation qui est la sienne.

**3. Ce qui n'y figure pas, et pourquoi.**

- le nom du demandeur, qui est une donnée personnelle : l'identifiant technique suffit à attribuer la série d'appels ;
- le jeton présenté, qui est un secret, et qui reste valide après avoir été refusé sur cette route ;
- le corps de la requête, qui n'apporte rien à la décision ;
- la valeur comparée, c'est-à-dire le nom du propriétaire légitime, qui désignerait un tiers dans un fichier conservé ;
- la pile d'appels, parce qu'il n'y a pas d'exception : un refus est une décision, pas une panne.

**4. Le contrôle.**

Un test qui exige le jeu exact des champs, comme en section II.B. Il porte sur la fonction de journalisation et non sur la route, donc il couvre les quatre événements d'un coup. Toute addition devient alors un acte explicite, relu, et non un champ ajouté en passant pendant une correction.

En complément, et hors du barème de cet exercice : la même route mérite un test qui vérifie que la ligne est écrite, avec `caplog`, et un autre qui vérifie qu'elle ne l'est pas quand la réservation appartient à l'appelant. Un journal qu'on ne teste pas dans le cas nominal grossit sans qu'on sache pourquoi.

</details>

---

[← Chapitre précédent](09-risques-api.md) · [Sommaire](Readme.md) · [Chapitre suivant →](11-TP-04-api-vulnerable.md)
