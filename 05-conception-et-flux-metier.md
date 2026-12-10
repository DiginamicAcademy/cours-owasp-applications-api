[← Chapitre précédent](04-injections.md) · [Sommaire](Readme.md) · [Chapitre suivant →](06-authentification-defaillante.md)

# 05 - Conception non sécurisée et flux métier sensibles

## Objectifs

Le chapitre précédent a montré une donnée qui franchit une frontière et devient du code ; le paramètre rétablissait la séparation. Ce chapitre traite l'autre moitié du problème, celle où aucune ligne fautive n'existe et où il n'y a donc rien à corriger : la ligne qui manque n'a jamais été écrite parce que personne ne l'avait demandée.

À l'issue de ce chapitre, vous serez capable de :

- reconnaître une faille née d'une exigence absente plutôt que d'un code fautif ;
- construire un modèle de menace minimal en trois questions ;
- distinguer un abus de volume d'un défaut d'implémentation ;
- écrire une exigence de sécurité qu'un test peut vérifier.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. La faille qui vient d'avant le code](#05-i-la-faille-qui-vient-davant-le-code)
- [II. Un modèle de menace minimal](#05-ii-un-modèle-de-menace-minimal)
- [III. Automatiser un flux légitime](#05-iii-automatiser-un-flux-légitime)
- [IV. Écrire une exigence vérifiable](#05-iv-écrire-une-exigence-vérifiable)
- [Exercices](#05-exercices)

<a id="05-i-la-faille-qui-vient-davant-le-code"></a>

## I. La faille qui vient d'avant le code

Un défaut d'implémentation laisse une trace : une requête assemblée, un contrôle placé du mauvais côté, une comparaison inversée. Le relire suffit à le nommer. La faille de conception ne laisse rien de tel. Le code est juste, la campagne de tests est verte, la fonctionnalité fait exactement ce que le cahier des charges demandait, et c'est précisément là que le problème se tient.

### A. Correctement codé, mal conçu

Le socle du parcours expose six routes sans préfixe. Trois d'entre elles suffisent à décrire le parcours de réservation, et chacune est écrite comme il faut : le corps est validé par un modèle, l'effectif est confronté à la capacité de la salle, le chevauchement est refusé, l'annulation tardive est rejetée, et tous les refus métier sortent dans la même enveloppe.

```python
# reservations.py : le parcours de réservation, réduit à trois routes
class RefusMetier(Exception):
    """Porte un code du contrat ; le gestionnaire le rend dans l'enveloppe {code, message}."""

    def __init__(self, code: str) -> None:
        self.code = code


@app.post("/reservations", status_code=201)
def creer_reservation(corps: ReservationCreate, session: SessionDep) -> ReservationRead:
    salle = session.get(Salle, corps.salle_id)
    if salle is None:
        raise HTTPException(status_code=404, detail="Salle inconnue.")
    if corps.effectif > salle.capacite:
        raise RefusMetier("capacite_depassee")
    if chevauchement(session, corps.salle_id, corps.debut, corps.fin):
        raise RefusMetier("salle_indisponible")
    reservation = Reservation(**corps.model_dump())
    session.add(reservation)
    session.commit()
    session.refresh(reservation)
    return reservation


@app.delete("/reservations/{reservation_id}", status_code=204)
def annuler_reservation(reservation_id: int, session: SessionDep) -> None:
    reservation = session.get(Reservation, reservation_id)
    if trop_tard(reservation.debut):
        raise RefusMetier("annulation_tardive")
    session.delete(reservation)
    session.commit()


@app.get("/salles/{salle_id}/reservations")
def lister_reservations(salle_id: int, session: SessionDep) -> list[ReservationRead]:
    requete = select(Reservation).where(Reservation.salle_id == salle_id)
    return session.exec(requete).all()
```

Cherchez la faute dans ces trente lignes : il n'y en a pas. Chaque route tient son contrat, chaque refus porte le code métier qui le décrit, et le modèle `reservation` accepte bien les cinq champs annoncés. Une relecture ligne à ligne ne trouvera rien, et c'est le résultat attendu.

Dressons pourtant ce que chaque route garantit, et ce qu'aucune ne dit.

| Ce qui est garanti | Par quoi | Ce qui reste non dit |
| --- | --- | --- |
| l'effectif tient dans la salle | `capacite_depassee` | combien de réservations un même demandeur peut détenir |
| deux réservations ne se chevauchent pas | `salle_indisponible` | quelle durée une réservation peut atteindre |
| le corps est bien formé | le modèle Pydantic | qui a le droit de réserver au nom de qui |
| l'annulation n'est pas trop tardive | `annulation_tardive` | ce qu'est une réservation active, et pendant combien de temps |

Regardons de près la deuxième ligne, parce qu'elle est le modèle du contrôle bien posé. La fonction `chevauchement` compare deux plages et ne les déclare incompatibles que si elles se recouvrent réellement : deux réservations qui se touchent, l'une finissant à dix heures et l'autre commençant à dix heures, ne se chevauchent pas.

```python
def chevauchement(
    session: Session, salle_id: int, debut: datetime, fin: datetime
) -> bool:
    """Vrai si une réservation existante de la salle recouvre la plage demandée."""
    requete = select(Reservation).where(
        Reservation.salle_id == salle_id,
        Reservation.debut < fin,
        Reservation.fin > debut,
    )
    return session.exec(requete).first() is not None
```

Les deux inégalités sont strictes, et c'est cela qui rend le contact direct acceptable. Avec des inégalités larges, une réservation de neuf heures à dix heures interdirait celle de dix heures à onze, et le planning deviendrait inutilisable. Cette précision n'est pas un détail d'implémentation : c'est une décision de conception écrite dans le code, et elle est juste. Une règle d'usage trop stricte est un défaut au même titre qu'une règle absente, seulement plus facile à repérer.

La dernière case du tableau est la plus instructive, parce qu'elle ne ressemble pas à un manque. Le modèle `reservation` porte cinq champs et aucun état : ni annulée, ni honorée, ni passée. L'état n'est pourtant pas indéterminé, il est déductible de deux décisions prises ailleurs. Une annulation supprime la ligne, donc une réservation annulée n'existe plus. Une réservation terminée, elle, reste en base, parce que la route d'annulation refuse les plages passées et que rien ne les efface.

Il en découle une définition implicite et jamais écrite : une réservation est active tant que sa fin n'est pas atteinte. Toute règle qui comptera des réservations actives devra donc filtrer sur `fin`, et non compter des lignes. Une clause `where` oubliée suffira à rendre le comptage faux dans les six mois, quand les réservations passées seront devenues majoritaires dans la table.

La conséquence de ce choix est plus lourde qu'il n'y paraît, et elle porte un nom : l'annulation détruit la trace. Après un `session.delete`, plus rien ne distingue une réservation annulée d'une réservation qui n'a jamais existé, et trois choses deviennent impossibles à dire.

- combien un demandeur a annulé ce mois-ci, donc qui use du service sans jamais l'occuper ;
- combien de fois une salle a été réservée puis libérée, donc ce que la salle a réellement servi ;
- à quelle heure une place s'est libérée, donc si l'annulation tardive a coûté quelque chose à quelqu'un.

Aucune de ces trois questions n'était au cahier des charges, et c'est le point : un choix d'implémentation parfaitement défendable, la suppression de la ligne, a retiré la possibilité de répondre à des questions que personne n'avait encore posées. Le défaut de conception ne se trouve pas seulement dans ce qui manque, il se trouve aussi dans ce qu'un choix antérieur rend désormais impossible.

Une seconde ambiguïté sommeille dans la même table. Le champ `demandeur` est une chaîne libre, sans lien vers un compte, sans contrainte d'unicité, et rien n'empêche deux graphies voisines de désigner la même personne ou deux homonymes de se confondre. Un plafond compté sur ce champ comptera donc des chaînes, pas des personnes, et il sera à la fois trop strict pour qui écrit son nom de deux façons et trop permissif pour qui en change. Ce n'est pas une raison de ne pas écrire le plafond, c'est une contrainte à énoncer avec lui.

### B. L'exigence qui manquait

Reprenons les trois absences du tableau, et posons pour chacune la seule question qui compte : à qui appartenait-elle ?

| L'exigence absente | À qui elle revenait | Ce que son absence produit |
| --- | --- | --- |
| un plafond de réservations actives par demandeur | au commanditaire, qui seul connaît la politique d'accès aux salles | une offre entièrement absorbable par un seul compte |
| une durée maximale de réservation | au commanditaire, la encore, puis au développeur pour la borne technique | une plage de trois semaines passe les mêmes contrôles qu'une plage d'une heure |
| le droit de réserver au nom d'un tiers | à la personne qui a spécifié le champ `demandeur` | deux lectures défendables, donc un comportement décidé par les tests |

Le premier cas mérite d'être déroulé, parce qu'il montre comment une absence se propage. Le champ `demandeur` existe dans la table, il est validé comme une chaîne non vide, et il remplit parfaitement son rôle d'étiquette. Aucune règle ne dit combien de lignes il peut porter. Le développeur qui a écrit `creer_reservation` a répondu exactement à la question posée, qui portait sur une réservation au singulier. La question du pluriel n'a jamais été posée, donc elle n'appartient à personne, et ce qui n'appartient à personne ne se fait pas.

Le troisième cas est d'une autre nature et vaut d'être distingué. Ici l'exigence n'est pas absente, elle est ambiguë. Le champ `demandeur` peut désigner l'appelant ou un bénéficiaire, les deux lectures sont recevables à la lecture du contrat, et aucune phrase ne tranche. Une ambiguïté non tranchée produit un comportement réel, choisi au hasard des tests écrits, et ce comportement devient contrat par le seul fait d'exister.

Reste la question pratique : comment trouve-t-on une exigence absente, puisqu'elle ne se lit nulle part ? La méthode tient en trois gestes, et aucun ne demande d'outil.

1. Réécrire le service en une phrase de métier : des personnes réservent des salles sur des plages horaires. Tout ce que la phrase ne dit pas est candidat à une exigence manquante.
2. Confronter la phrase aux routes, une par une, en demandant pour chacune ce qu'elle permet quand on l'appelle cent fois, ou avec les valeurs extrêmes du modèle.
3. Écrire les questions qui restent sans réponse. Ce sont les exigences absentes, et chacune attend un nom de responsable, pas une décision de développeur.

Cette méthode a un mérite concret : elle ne demande aucun outil et se pratique sur une serviette. Elle a une limite aussi, et il faut la connaître : elle ne trouve que les exigences dont on peut imaginer l'usage. Une exigence qui manque à un usage auquel personne dans la salle n'a pensé restera invisible, et c'est pourquoi on la cherche aussi du côté des actifs, en demandant ce qui arriverait si celui-ci disparaissait.

Un dernier angle complète ces gestes, et il porte sur l'autre bout du parcours. La route de lecture rend l'historique complet d'une salle, avec le nom des demandeurs, et aucun document n'a jamais dit si le planning était public, réservé aux demandeurs de la salle, ou visible seulement de l'exploitant. Ce n'est pas une question d'autorisation mal posée sur une route : c'est une question qui n'a jamais été posée, et qui laisse aujourd'hui la réponse au hasard du premier client écrit. L'actif que ce parcours protège le plus visiblement est l'exactitude du planning ; la discrétion de qui réserve quoi aurait dû s'y ajouter, et c'est le genre d'oubli qu'une relecture de code ne rattrape jamais.

Aucune des trois exigences du tableau ne se corrige par un correctif. On ne peut pas réparer l'absence d'une règle, on ne peut que l'écrire, puis la faire respecter. La catégorie du référentiel qui porte cette famille de défauts s'appelle Insecure Design, et son existence même est un aveu : une liste de défauts techniques ne suffisait pas à couvrir les applications qui n'ont jamais décidé ce qu'elles autorisaient.

> ℹ️ A06:2025 Insecure Design. La catégorie du Top 10 2025 de l'OWASP (Open Worldwide Application Security Project), la fondation qui publie ces référentiels, désigne les défauts nés d'une conception insuffisante et non d'une implémentation fautive. Page de référence : <https://owasp.org/Top10/2025/>.

Le réflexe à installer est simple : devant une fonctionnalité, demander ce qu'elle permet quand on l'utilise trop, trop vite, ou pas dans l'intention prévue. La question ne porte pas sur le code, elle porte sur ce que le code autorise. Elle se pose au moment où la fonctionnalité est décrite, et elle coûte alors une phrase ; posée après la mise en service, elle coûte une règle, une migration et une explication aux utilisateurs dont le comportement change.

<a id="05-ii-un-modèle-de-menace-minimal"></a>

## II. Un modèle de menace minimal

Un modèle de menace a mauvaise réputation parce qu'on le confond avec un document. Il tient pourtant sur une page et se réduit à trois questions, posées dans cet ordre : que protège-t-on, contre qui, et jusqu'où va la confiance qu'on accorde à ce qui appelle.

### A. Actifs, acteurs, frontières

Un actif est ce dont la perte ou l'altération change quelque chose pour l'organisation. Un acteur est celui qui peut agir sur cet actif. Une frontière est l'endroit où ce qui arrive cesse d'être digne de confiance par défaut. Les trois se répondent, et une réponse vague à l'une rend les deux autres inutiles.

| Question | Réponse sur le parcours de réservation | Ce que la réponse engage |
| --- | --- | --- |
| Que protège-t-on ? | la disponibilité des salles, l'équité entre demandeurs, l'exactitude du planning | un actif est un choix : si l'équité n'est pas nommée, personne ne la défendra |
| Contre qui ? | un demandeur authentifié qui automatise, un demandeur qui réserve pour gêner, un visiteur sans compte | l'acteur anonyme échappe au jeton, donc le contrôle change de nature |
| Où la confiance s'arrête ? | entre le client et la route, entre la route et la base, entre la route et un service tiers | chaque flèche qui traverse une frontière est un endroit où valider |

Chaque ligne se trompe d'une façon caractéristique, et les reconnaître vaut mieux que remplir la case.

Un actif n'est pas un composant. Nommer "la base de données" ou "le serveur" comme actif ne protège rien, parce qu'aucune décision ne découle de cette phrase : on ne peut ni la contredire, ni la mesurer. Un actif se nomme en termes de service rendu, et la disponibilité des salles en est un, tandis que le serveur qui l'héberge n'en est que le support.

Les actifs se hiérarchisent ensuite, et la hiérarchie n'est pas un classement de valeur mais d'irréparabilité. Une réservation fausse se corrige en une minute ; une semaine de planning perdue ne se reconstitue pas ; la confiance des demandeurs dans le service, une fois entamée, ne revient pas par un correctif. Ce qui ne se répare pas passe devant ce qui se répare, et cette règle suffit à ordonner les trois actifs du parcours sans débat de personnes.

Un acteur n'est pas une adresse. Lister des plages d'adresses réseau décrit une topologie, pas des intentions. Ce qui compte est ce que l'acteur peut faire avec les droits qu'il détient : un demandeur authentifié ordinaire peut créer une réservation, donc il peut en créer mille, et c'est cette capacité-la qui est l'acteur. L'adresse n'est qu'un attribut mobilisable plus tard, quand il faudra compter.

Le bon nombre d'acteurs est celui qu'on peut énumérer sans se répéter, et il est presque toujours de trois. Un acteur qui détient un compte ordinaire, un acteur qui détient des droits d'administration, un acteur qui n'a pas de compte : ces trois-là couvrent la plupart des services, et en ajouter un quatrième demande de nommer une capacité vraiment différente. Une liste de dix acteurs est le signe qu'on a décrit des personnes ou des adresses, pas des pouvoirs.

Une frontière n'est pas un pare-feu. Le pare-feu sépare le réseau de l'extérieur ; la frontière qui nous intéresse ici est à l'intérieur de l'application, entre la route et ce qui l'appelle, et entre la route et ce qu'elle interroge. La troisième ligne du tableau en nomme trois, et chacune est un endroit où le code doit se méfier d'une valeur qu'il vient de recevoir.

Sur le schéma que ce modèle produit, ce sont les flèches qui portent l'information utile, pas les boîtes. Une flèche qui traverse une frontière décrit une valeur qui change de camp, et la question à écrire dessus est toujours la même : qu'est-ce qui, dans ce que je reçois, n'a pas été produit par quelqu'un à qui je fais confiance. Tant que la réponse est un silence, la frontière est décorative.

La troisième ligne est celle qu'on saute le plus volontiers. Une application qui traite son propre client comme une source fiable n'a pas de frontière à l'intérieur, elle en a une à l'entrée et rien derrière. Or le client est précisément ce que l'acteur contrôle.

Un catalogue n'est pas un modèle de menace, et c'est la confusion la plus coûteuse de ce chapitre. Un catalogue, comme un Top 10, énumère ce qui peut mal tourner dans une application quelconque. Un modèle dit ce qui compte dans celle-ci, et par conséquent ce qui n'y compte pas encore. Remplir les vingt lignes d'un catalogue ne remplace jamais les trois questions, alors que les trois questions rendent le catalogue lisible : elles disent quelles lignes lire en premier.

L'ordre des trois questions n'est pas indifférent. Commencer par l'acteur produit des listes de menaces sans cible, où chaque ligne est vraie et aucune n'est prioritaire ; commencer par la frontière produit des architectures défensives qui protègent un actif que personne n'a nommé. L'actif d'abord, parce qu'il décide de tout le reste : c'est lui qui dit quel acteur est pertinent, et donc quelle frontière mérite une validation.

Un modèle de menace se juge enfin à une chose : il tient sur une page et quelqu'un le relit six mois plus tard sans son auteur. Un modèle qui demande un outil, un format et une réunion n'est pas faux, il est mort, et un modèle mort ne protège rien.

![Trois acteurs à gauche, une frontière de confiance au centre, la route et les trois actifs à droite : les trois questions du modèle se répondent sur un seul dessin, et l'endroit où la confiance s'arrête s'y voit.](assets/modele-menace-frontieres.svg)

### B. Le scénario d'abus

Un scénario d'abus décrit un usage détourné avant de décrire la parade. Sa forme tient en une phrase : en tant que tel acteur, je peux faire ceci, ce qui atteint tel actif. Trois exemples sur le parcours de réservation, dans cette forme et sans autre détail.

- En tant que demandeur authentifié, je peux créer en quelques secondes des réservations sur toutes les plages de la semaine, ce qui atteint la disponibilité des salles pour les autres demandeurs.
- En tant que demandeur authentifié, je peux réserver au nom d'une personne qui n'a rien demandé, ce qui atteint l'exactitude du planning et engage un tiers.
- En tant que demandeur authentifié, je peux réserver puis annuler au dernier moment autorisé, ce qui atteint la disponibilité sans jamais détenir de réservation.

Le point délicat est le niveau de détail. Un scénario d'abus n'est pas un mode opératoire : il nomme l'usage et son effet, jamais la suite de gestes qui y conduit. La différence n'est pas une précaution de rédaction, elle est pédagogique. Décrire un geste apprend à reproduire une attaque ; décrire un usage apprend à reconnaître un raisonnement, et le raisonnement se transpose à un autre domaine.

> 💡 Un scénario d'abus se relit à voix haute. S'il faut expliquer pourquoi l'usage est nuisible, l'actif n'était pas assez précis : reprenez le tableau de la section précédente avant d'écrire la parade.

Le troisième exemple vaut d'être regardé de près, parce que le contrat le borne déjà : l'annulation tardive porte son code métier, donc une ligne l'empêche partiellement. Un scénario d'abus n'a pas besoin d'être une faille ouverte pour être utile. Il indique ce qui est protégé, jusqu'où, et par quelle ligne exactement. La valeur d'un scénario est souvent là : il transforme une protection implicite en protection nommée, donc vérifiable.

Reste à choisir par quoi commencer, car trois scénarios ne se traitent pas ensemble. Le classement utile croise deux facteurs et se lit dans un tableau à quatre cases : ce que l'abus coûte à l'actif, et ce qu'il coûte à mettre en oeuvre pour l'acteur.

| | mise en oeuvre facile | mise en oeuvre coûteuse |
| --- | --- | --- |
| coût élevé pour la cible | à traiter en premier | à surveiller dans les journaux |
| coût faible pour la cible | à consigner, sans priorité | à ignorer |

La case du haut à gauche est celle qui justifie tout l'exercice. Un abus coûteux pour la cible et facile pour l'acteur se traite avant tout le reste ; un abus ruineux mais qui demande des semaines de préparation attend, et il attend sans danger tant que la préparation reste visible dans les journaux. Le classement n'est pas un jugement de gravité, c'est un ordre de travail.

Ce classement se range ensuite à côté du code, et c'est la seule façon qu'il serve. Un scénario d'abus qui reste dans un document de conception ne sera lu par personne au moment d'écrire la route ; le même scénario, posé en tête du fichier de tests ou en commentaire d'en-tête de la route concernée, se relit à l'endroit exact où il faut le contredire. La question à se poser en revue n'est alors plus "avons-nous un modèle de menace", elle est "cette route ferme-t-elle le scénario qui la concerne".

Il ne faut pas confondre pour autant le scénario d'abus et le cas de test. Le scénario dit ce qui est craint, en une phrase et pour un actif ; le cas de test dit ce qu'on observe, avec des valeurs et une assertion. Le premier se garde même après que la parade a été écrite, parce qu'il explique pourquoi la règle existe ; le second change dès que le seuil ou le contrat bouge. Un projet qui ne garde que les tests perd la mémoire de ses raisons, et ses règles deviennent des contraintes inexplicables qu'on finit par contourner.

Le nombre de scénarios à écrire n'est pas une question de rigueur mais de temps disponible. Trois scénarios bien formés valent mieux que quinze lignes recopiées d'un catalogue, parce que les trois seront traités et les quinze seront classés. Si le temps manque pour en écrire trois, c'en est déjà un : il y a un actif dont personne ne sait dire ce qu'il craint.

<a id="05-iii-automatiser-un-flux-légitime"></a>

## III. Automatiser un flux légitime

Reste le cas où l'usage est légitime à l'unité et nuisible en volume. Il ne relève ni de l'injection ni du contrôle d'accès : chaque requête est bien formée, dûment authentifiée, et chacune produit un résultat correct. C'est leur nombre qui pose problème, et le référentiel des API (Application Programming Interface) lui consacre une catégorie propre.

### A. API6 et le multiplicateur

> API6:2023 Unrestricted Access to Sensitive Business Flows, accès non restreint aux flux métier sensibles. La formulation du référentiel dit l'essentiel : une API expose un flux métier sans compenser ce que ce flux peut coûter à l'entreprise s'il est utilisé de manière excessive et automatisée, et cela ne vient pas nécessairement d'un défaut d'implémentation. Page de référence : <https://owasp.org/API-Security/editions/2023/en/0x11-t10/>.

Le mot qui porte la catégorie est le multiplicateur. Une requête coûte un prix dérisoire, un millier de requêtes coûte mille fois ce prix, et la victime n'est pas forcément le serveur : c'est parfois l'offre, parfois un prestataire facturé à l'unité, parfois une personne dont le temps de relecture est la ressource réelle.

| Flux | Ce qui se multiplie | Qui paie |
| --- | --- | --- |
| réserver une salle | la demande, jusqu'à saturer l'offre disponible | les autres demandeurs, puis l'exploitant du planning |
| publier un commentaire | le volume stocké et le temps de modération | l'exploitant, en heures de relecture |
| demander l'envoi d'un code par message | un envoi facturé à l'unité par un prestataire | l'organisation, en argent |

Seul le premier de ces trois flux existe dans le socle du parcours. Les deux autres sont là pour une raison : ils montrent que la catégorie ne se limite pas aux réservations, et que le coût change de nature selon le flux. Un multiplicateur sur une offre est un problème de disponibilité, un multiplicateur sur un envoi facturé est un problème de facture, et les deux ne se défendent pas avec le même réglage.

Le calcul à faire est court, et il se fait sur les données du service, pas sur une intuition. Prenons une salle ouverte quarante plages horaires dans la semaine et un demandeur qui en occupe une par seconde : la totalité de ce qu'une salle peut offrir disparaît en moins d'une minute, et le coût par requête reste négligeable. Ce rapport entre le coût unitaire et l'effet agrégé définit la catégorie, et il explique pourquoi un déni de service classique n'est pas la bonne comparaison : le service répond, il répond même très vite, il a seulement été vidé de son contenu.

Ce rapport est aussi profondément asymétrique, et c'est ce qui le rend difficile à faire admettre. L'acteur paie une seconde de script ; la victime paie une semaine de planning, et parfois la crédibilité du service. Aucun arbitrage budgétaire ne se fait sur des ordres de grandeur aussi éloignés, ce qui explique pourquoi la parade est rarement choisie spontanément : elle coûte tout de suite à quelqu'un qui n'est pas la victime.

Avant de fixer un plafond, il faut choisir sur quoi il compte, et ce choix n'est jamais neutre. Trois clés sont disponibles sur le parcours de réservation, et chacune laisse passer ce que les autres arrêtent.

- Compter par demandeur protège l'équité entre les personnes, et se contourne par plusieurs comptes si l'inscription est libre.
- Compter par salle protège la salle la plus demandée, et n'empêche pas un acteur de prendre une réservation dans chacune.
- Compter par période protège les heures de pointe, et laisse la nuit et les fins de semaine entièrement ouvertes.

Aucune clé n'est la bonne dans l'absolu : la bonne clé est celle qui correspond à l'actif nommé à la section II. Si l'actif est l'équité entre demandeurs, la clé est le demandeur ; si l'actif est la disponibilité d'une salle rare, la clé est la salle. Écrire le plafond sans écrire la clé revient à laisser le développeur choisir l'actif à la place du commanditaire.

Le multiplicateur, enfin, a besoin d'une fenêtre pour produire son effet, et cette fenêtre fait partie de la règle. Un plafond mensuel de cinq réservations n'empêche pas d'occuper la semaine prochaine si la fenêtre comptée est le mois et que l'offre se joue à la semaine. La question à poser est donc double : sur quoi compte-t-on, et sur quelle durée. Les deux réponses se décident ensemble, et une exigence qui n'en donne qu'une sera mal implémentée par un développeur qui, lui, devra trancher.

Un dernier point, souvent négligé : le multiplicateur n'est pas réservé au demandeur hostile. Un script écrit par un utilisateur satisfait, pour réserver systématiquement les mêmes plages d'un semestre, produit exactement le même effet sans aucune intention. La règle qu'on écrit protège donc autant le service contre ses amis que contre ses adversaires, et cela change la façon de la présenter à un commanditaire.

### B. Ce n'est pas un bug d'implémentation

Aucun correctif de code ne ferme ce défaut, et il faut comprendre pourquoi avant d'écrire la règle. Le code fait ce qu'il doit : il accepte une réservation valide. Il n'existe pas de ligne à déplacer, pas de paramètre à ajouter, pas de contrôle oublié. Ce qui manque est une règle métier, et une règle métier ne s'écrit que si quelqu'un décide d'une limite.

Une règle métier ajoute trois choses qu'un correctif technique n'apporte jamais : un plafond exprimé dans les termes du métier, un comportement défini au-delà du plafond, et un responsable de ce plafond, capable de dire pourquoi cinq et pas trois. Aucune de ces trois choses ne se déduit du code existant, et c'est pour cela que la décision revient au commanditaire et pas au développeur.

Les compensations possibles se rangent en quatre familles, et chacune laisse un trou que les autres bouchent.

1. Le plafond : un nombre maximal d'objets détenus, ici de réservations actives par demandeur. Il protège l'offre, il ne ralentit rien.
2. Le délai : un temps minimal avant l'échéance, ou une fenêtre d'ouverture des réservations. Il protège l'équité, il n'empêche pas l'occupation d'une fenêtre entière.
3. La preuve de présence : une validation humaine, un code envoyé, une confirmation différée. Elle ralentit l'automatisation, elle ne la rend pas impossible.
4. La traçabilité : journaliser qui a créé combien, et alerter au-delà d'un seuil. Elle ne protège rien par elle-même, elle rend les trois autres mesurables.

Sur le parcours de réservation, les trois premières familles se combinent plutôt qu'elles ne se remplacent. Le plafond ferme l'occupation massive par un compte unique ; le délai ferme la rafle des plages lointaines, qui est le moyen le plus simple de contourner un plafond ; la preuve de présence ralentit l'automatisation qui reste possible malgré les deux autres. Choisir une seule famille et s'arrêter la revient à fermer une porte sur trois, en espérant que l'acteur ne trouvera pas les autres.

Il n'y a pas de liste de contrôle à cocher pour autant. Une famille qu'on applique sans savoir quel abus elle ferme devient une gêne : on ajoute une validation humaine sur une route que personne n'attaque en volume, et on perd l'adhésion des utilisateurs pour un gain nul. Le scénario d'abus de la section II est ce qui donne un sens à chacune des quatre familles, et c'est l'ordre inverse qu'il faut tenir.

> ⚠️ Un quota n'est pas une limite de débit. Une limite de débit compte des requêtes par intervalle et protège le serveur ; un quota compte ce que l'action métier a produit, ici des réservations actives par demandeur, et protège le service. Un quota de cinq réservations n'empêche pas d'envoyer mille requêtes par minute, et une limite de débit de cent requêtes par minute n'empêche pas d'occuper la semaine en dix minutes. Les deux réglages coexistent, et confondre l'un avec l'autre laisse la moitié du défaut ouvert.

Un plafond se choisit sur une mesure, jamais sur une impression. Avant d'écrire cinq, on regarde combien de réservations actives détient le demandeur le plus chargé du mois écoulé : si le maximum observé est douze, un plafond à cinq ferme le service à un usage qui existait déjà et que personne n'avait jugé abusif. Cette mesure n'est pas du code, c'est une requête de comptage sur des données existantes, et elle suffit.

Le plafond produit aussi des faux positifs qu'il faut nommer d'avance. Une équipe qui réserve une salle pour chaque réunion d'un séminaire atteindra dix réservations légitimes en une matinée, et un plafond aveugle la bloquera au mauvais moment. La réponse n'est pas de relever le plafond pour tout le monde : c'est de prévoir le traitement de l'exception, et de dire qui peut la lever.

Une réponse fréquente du commanditaire mérite d'être anticipée : "nous ne voulons pas de plafond, cela gênerait les utilisateurs". Elle est souvent sincère et presque toujours incomplète, parce qu'elle compare un coût visible, la gêne occasionnelle d'un utilisateur bloqué, à un coût invisible, l'offre absorbée par un seul compte. La réponse utile n'est pas d'insister sur le plafond, c'est de chiffrer le second coût, et de proposer le plafond le plus haut qui protège encore l'actif.

La quatrième famille, la traçabilité, porte une condition qu'on oublie presque toujours : un journal que personne ne lit n'est pas une mesure, c'est un fichier qui grossit. Il ne devient une protection que si un seuil a été fixé à l'avance et si quelqu'un est désigné pour regarder ce qui le franchit. Sans ces deux précisions, la journalisation donne le sentiment d'avoir traité le sujet, et c'est le pire des états : le défaut est documenté quelque part que personne ne consulte.

Une dernière propriété distingue la règle métier du réglage d'infrastructure : elle doit être tenue par le serveur. Une application qui grise un bouton après trois réservations n'a pas de quota, elle a une suggestion d'interface, et la route reste ouverte à qui l'appelle directement.

<a id="05-iv-écrire-une-exigence-vérifiable"></a>

## IV. Écrire une exigence vérifiable

Il reste à transformer le constat en une phrase qui tienne. C'est le geste de conception proprement dit, et il a une forme précise, plus étroite qu'on ne le croit.

### A. De l'abus à l'exigence

Une exigence de sécurité utile tient en trois parties, dans cet ordre : une phrase qui nomme la règle, un seuil chiffré, et le comportement attendu au-delà du seuil. Sans seuil, la règle n'est pas vérifiable ; sans comportement au-delà, le seuil n'est pas exploitable.

Comparons deux formulations du même besoin. "Il ne faut pas qu'un utilisateur puisse réserver déraisonnablement de salles" est un souhait : personne ne peut dire si l'application le respecte, et deux développeurs en liront deux choses différentes. "Un demandeur ne peut détenir plus de cinq réservations actives ; une création qui porterait ce total à six est refusée avec le code de statut 409 et une enveloppe {code, message} dont le champ code vaut quota_atteint" est une exigence : on peut la contredire par une observation, et une seule lecture en découle.

Les exigences mal formées se reconnaissent à quelques symptômes, et chacun a sa réécriture.

| Ce qu'on lit | Pourquoi cela ne tient pas | Ce qu'il faut écrire à la place |
| --- | --- | --- |
| "ne pas abuser du service" | aucun seuil, donc aucune observation possible | un nombre, une période, un objet compté |
| "limiter les réservations" | on ne sait pas si c'est par minute, par jour, ou au total | la clé de comptage, explicitement |
| "refuser les utilisateurs suspects" | "suspect" n'est pas une propriété du système | la condition qui rend le refus reproductible |
| "afficher un message d'erreur" | le message n'est pas un comportement vérifiable | le code de statut et le code métier |

La dernière clause de l'exigence modèle mérite un mot. Le contrat d'erreur du socle porte une seule enveloppe, {code, message}, et trois valeurs métier : salle_indisponible, capacite_depassee, annulation_tardive. Aucune ne décrit un dépassement de quota, et c'est normal : la valeur n'existait pas parce que la règle n'existait pas. Écrire l'exigence oblige donc à nommer la valeur qu'elle ajoute. La forme de l'enveloppe ne bouge pas, et les trois valeurs déjà au contrat ne changent ni de sens ni de portée, mais le contrat s'étend, et cette extension fait partie de la même décision que le seuil.

Le choix du seuil, lui, ne se justifie jamais par le code. Cinq ne se déduit pas de la structure de la table : c'est une politique d'accès aux salles, et elle appartient au commanditaire. Ce que le développeur apporte, c'est la contrainte technique qui rend le chiffre tenable, et la mesure qui permettra de le réviser plus tard. Une exigence dont le seuil n'est justifié par personne est une exigence qui changera au premier mécontentement, sans qu'on puisse dire si elle a été trahie ou révisée.

Une exigence se juge enfin sur deux propriétés et rien d'autre. Elle est vérifiable : quelqu'un peut écrire l'observation qui la contredit. Elle est bornée : elle dit ce qui se passe à la limite, et pas seulement en deçà. Une phrase qui ne satisfait pas les deux reste un commentaire, et un commentaire ne se teste pas.

Une troisième propriété, implicite, sépare les exigences utilisables des autres : elle doit nommer ce qu'elle compte. Ici, "réservations actives" n'est pas un mot vide, c'est la définition déduite à la section I : les lignes dont la fin n'est pas encore atteinte. Une exigence qui dirait "réservations" sans préciser laisserait le développeur compter les lignes terminées, et le quota deviendrait faux sans qu'aucun test ne le signale.

Reste la question du lieu, qui n'est pas anodine. Une exigence écrite dans un document que personne n'ouvre au moment de coder n'existe pas plus qu'une exigence absente ; elle a seulement coûté une réunion. Le seul endroit où une exigence survit est celui où elle est contredite à chaque exécution, c'est-à-dire le test qui la vérifie, et c'est pourquoi la section suivante est la suite directe de celle-ci et non un appendice technique.

Une dernière distinction évite un malentendu fréquent. Une exigence de sécurité et un critère d'acceptation ne sont pas la même chose, même quand ils se ressemblent à l'écrit. Le critère d'acceptation dit ce qui doit marcher pour que la fonctionnalité soit livrée ; il est tourné vers l'usage prévu et il se négocie avec le commanditaire. L'exigence de sécurité dit ce qui doit rester vrai même quand on sort de l'usage prévu ; elle ne se négocie pas contre un délai, elle se reporte avec une date. Les deux vivent dans les mêmes tests, mais leur violation n'a pas le même sens dans une revue.

### B. De l'exigence au test

Une exigence atterrit dans la suite de tests du projet, sous la forme de cas au minimum au nombre de deux : celui qui doit passer et celui qui doit être refusé. Le premier vérifie que la règle n'a pas fermé ce qu'elle devait laisser ouvert, le second qu'elle ferme bien ce qu'elle annonce.

```python
# tests/test_quota_reservations.py
def test_cinquieme_reservation_active_acceptee(client, quatre_actives):
    reponse = client.post("/reservations", json=corps_libre)
    assert reponse.status_code == 201


def test_sixieme_reservation_active_refusee(client, cinq_actives):
    reponse = client.post("/reservations", json=corps_libre)
    assert reponse.status_code == 409
    corps = reponse.json()
    assert corps["code"] == "quota_atteint"
    assert corps["message"]


def test_annulation_rend_une_place_dans_le_quota(client, cinq_actives):
    identifiant = client.get("/reservations").json()[0]["id"]
    assert client.delete(f"/reservations/{identifiant}").status_code == 204
    assert client.post("/reservations", json=corps_libre).status_code == 201
```

Quatre remarques sur ces dix-huit lignes. Le seuil est écrit une fois, dans la constante du
service, et c'est elle que la règle compare : un cinq recopié à trois endroits devient trois
seuils le jour d'une révision. Les tests, eux, ne recopient pas le chiffre : ils portent le cas
de la limite dans leur nom, et préparent quatre ou cinq réservations actives par des fixtures. Les préparations, quatre et cinq réservations actives, sont des fixtures, parce que le comptage préparatoire n'est pas ce que le test vérifie. Le second test n'affirme pas seulement le refus, il affirme le code et la présence du message : un 409 sans code métier respecterait le statut et trahirait le contrat. Le troisième test, enfin, vérifie la propriété implicite de l'exigence, celle qui dit qu'une réservation annulée ne compte plus : sans lui, une implémentation qui compterait toutes les lignes passerait les deux premiers et fermerait le service à ses utilisateurs au bout d'un mois.

Ces tests s'écrivent avant la règle, et deux sur trois échouent d'abord. Le deuxième parce que la sixième réservation est acceptée comme les autres ; le troisième pour la même raison, puisque la place n'a jamais été refusée. Le premier, lui, passe déjà, et c'est exactement ce qu'on attend d'un test de non-fermeture : il ne prouve pas le quota, il prouve que le quota ne cassera pas ce qui fonctionnait.

Un test de quota vu vert le jour de son écriture est un test qui n'a pas mesuré le quota. La règle vient après, et elle se relit contre les trois tests, pas contre l'intention qui les a fait écrire.

```python
# app/services/reservations.py
def horloge() -> datetime:
    """L'heure courante, remplacée par une valeur fixe dans les tests."""
    return datetime.now(timezone.utc)


def compter_actives(session: Session, demandeur: str, maintenant: datetime) -> int:
    """Compte les réservations du demandeur dont la fin n'est pas encore atteinte."""
    requete = select(func.count()).select_from(Reservation).where(
        Reservation.demandeur == demandeur,
        Reservation.fin > maintenant,
    )
    return session.exec(requete).one()


# dans creer_reservation, avant l'insertion
if compter_actives(session, corps.demandeur, horloge()) >= SEUIL_ACTIVES:
    raise RefusMetier("quota_atteint")
```

Ces lignes ne sont pas la partie difficile du chapitre, et c'est bien le propos. Une fois l'exigence écrite, le plafond tient en cinq lignes, dont la seule subtilité est le filtre `fin > maintenant` : c'est le mot "actives" de l'exigence, traduit une fois, et vérifié par le troisième test.

Le nom des tests compte autant que leur contenu. `test_sixieme_reservation_active_refusee` se relit six mois plus tard sans commentaire, et dit à lui seul la règle qu'il défend ; `test_quota` n'apprend rien à personne et finit par être modifié sans que quiconque sache ce qu'il protégeait. Un nom de test est la seule documentation qu'on ne peut pas oublier de mettre à jour, parce que la campagne la lit à chaque exécution.

Le fichier, lui, se nomme par la règle et non par la route. Un fichier `test_quota_reservations.py` rassemble les cas d'une décision de conception ; un fichier `test_reservations.py` rassemble les cas d'un fichier de routes, et la première réorganisation du code disperse les cas de la règle dans trois fichiers dont aucun ne porte son nom. Le découpage par règle survit aux refactorisations, le découpage par fichier de code non.

Une dernière difficulté attend celui qui applique le plafond sur un service déjà en production, et elle se règle avant d'écrire la règle. Les données existantes peuvent déjà dépasser le seuil, et une implémentation qui refuse à partir de cinq laisse alors ces comptes dans l'impossibilité de créer quoi que ce soit, y compris une réservation qu'ils auraient le droit de faire. La question à trancher explicitement est double : les réservations déjà créées entrent-elles dans le comptage, et que fait-on des comptes qui se trouvent au-dessus du plafond le jour de la mise en service.

Ce qui reste difficile, c'est de savoir que ces cinq lignes doivent exister, et cette connaissance ne vient pas du code. Le jour où quelqu'un demandera pourquoi un demandeur ne peut pas réserver une sixième salle, la réponse ne sera pas dans le fichier de routes : elle sera dans le test, et c'est exactement l'endroit où on veut qu'elle soit.

Reste à savoir ce que ces tests ne prouvent pas, et la liste est courte mais décisive. Ils ne prouvent pas que le seuil est le bon : cinq est une décision, et aucun test ne juge une politique. Ils ne prouvent pas que le comptage est juste pour tous les demandeurs à la fois : deux demandeurs qui réservent simultanément peuvent chacun lire un total de quatre et créer tous les deux une cinquième réservation. C'est une course entre deux transactions, et sa correction relève de la base et des verrous, pas de la suite de tests.

Ils ne prouvent pas davantage que le quota protège contre un acteur qui change de nom à chaque réservation. Le plafond compte des chaînes, on l'a vu à la section I, et un acteur qui écrit trente graphies différentes ne sera jamais plafonné. Une exigence honnête dit cette limite avec elle, plutôt que de la laisser découvrir en production.

Cette limite a une correction, et elle se décide encore en conception : rattacher le champ `demandeur` à un compte plutôt qu'à un texte libre. Le jour où cette décision se prend, les trois tests ci-dessus continuent de passer sans modification, et le plafond devient réellement un plafond par personne. Un test qui survit sans retouche à un changement de modèle de données est un test qui vérifiait la règle et non son implémentation ; c'est la meilleure preuve qu'une exigence a été écrite avant le code.

Il reste à dater la décision. Le seuil, la clé de comptage et le code d'erreur se notent au registre des décisions du projet, avec leur date et le nom de qui les a tranchés, parce que le jour où quelqu'un voudra relever le plafond, c'est cette ligne qui dira de quel droit il le fait et ce qu'il contredit.

<a id="05-exercices"></a>

## Exercices

### Exercice 9 - Deux abus et une exigence

L'extrait de la section I montre les trois routes du parcours de réservation, avec ses trois codes métier. Aucun plafond de réservations actives, aucune borne de durée, aucune comparaison entre le champ `demandeur` et la personne qui appelle.

1. décrivez deux usages abusifs de ce parcours, chacun en une phrase à la forme "en tant que ..., je peux ..., ce qui atteint ..." ;
2. pour chacun, nommez l'acteur et l'actif atteint, en reprenant les termes du tableau de la section II ;
3. gardez le plus coûteux des deux, et écrivez-en l'exigence : une phrase, un seuil chiffré, le comportement au-delà du seuil avec son code de statut et son code métier ;
4. écrivez les deux tests qui la vérifient, le cas passant et le cas refusé, et dites lequel des deux échoue aujourd'hui sur le socle, et pourquoi.

<details>
<summary>Corrigé - Exercice 9</summary>

**1. Deux usages abusifs.**

- "En tant que demandeur authentifié, je peux créer en quelques secondes des réservations sur toutes les plages de la semaine, ce qui atteint la disponibilité des salles pour les autres demandeurs."
- "En tant que demandeur authentifié, je peux réserver au nom d'une personne qui n'a rien demandé en renseignant son nom dans le champ `demandeur`, ce qui atteint l'exactitude du planning et engage un tiers."

D'autres réponses sont recevables, à condition que la phrase nomme l'usage et non la technique. Une formulation qui décrit une suite de requêtes précises est un mode opératoire, pas un scénario d'abus, et elle sort du cadre de l'exercice même si elle décrit un défaut réel.

**2. Acteur et actif.**

La première ligne a pour acteur le demandeur authentifié qui automatise, et pour actif la disponibilité des salles. La seconde a le même acteur, et pour actif l'exactitude du planning. Aucune des deux ne fait intervenir un visiteur sans compte : le parcours de réservation suppose un appelant identifié, et un scénario qui placerait un anonyme à l'origine obligerait à décrire d'abord comment il obtient un jeton, ce qui est un autre sujet.

Cette étape paraît mécanique et ne l'est pas. Beaucoup de scénarios mal posés s'effondrent ici, parce qu'ils supposent un acteur qui n'a pas les droits qu'ils lui prêtent. Nommer l'acteur force à vérifier que le parcours est réellement atteignable par lui.

**3. L'exigence.**

Le premier usage est retenu, et la raison est bornée. Le second est un défaut de donnée : il produit des lignes fausses, corrigeables à la main, et son ampleur est limitée par le nombre de noms qu'un demandeur connaît. Le premier n'a pas de borne de ce genre : l'offre de salles est finie, et elle est la seule chose que le service existe pour distribuer. Voici l'exigence.

> Un demandeur ne peut détenir plus de cinq réservations actives. Une création qui porterait ce total à six est refusée avec le code de statut 409 et une enveloppe {code, message} dont le champ code vaut quota_atteint.

Trois éléments y sont présents, et c'est ce qui la rend vérifiable : une règle dans les termes du métier, un seuil chiffré, et un comportement défini précisément à la limite. La quatrième propriété est implicite et doit être dite à l'écrit, faute de quoi l'implémentation la perdra : le comptage porte sur les réservations actives, donc une réservation annulée ne compte plus dans le total, et une réservation terminée non plus.

Le chiffre cinq, lui, ne se déduit d'aucun code. Une autre réponse est acceptable si elle est justifiée : trois, huit, dix, à condition que la justification soit une politique et non une préférence. Ce qui est exigé de l'exercice n'est pas le chiffre, c'est que le chiffre soit décidé et écrit.

Le contenu du message mérite un dernier mot, parce que c'est la partie qu'on rédige le plus vite. Le message dit le seuil atteint et l'action possible, et rien d'autre : "le plafond de réservations actives est atteint, annulez une réservation pour en créer une autre". Il ne dit pas quelle salle le demandeur détient déjà, puisqu'il connaît son propre planning mais pas celui des autres, et il ne dit pas combien de places restent sur la salle visée, puisque ce serait publier l'occupation du service. Un refus trop bavard rétablit par la bande l'information que la règle venait de protéger.

**4. Les deux tests.**

```python
# tests/test_quota_reservations.py
def test_cinquieme_reservation_active_acceptee(client, quatre_actives):
    reponse = client.post("/reservations", json=corps_libre)
    assert reponse.status_code == 201


def test_sixieme_reservation_active_refusee(client, cinq_actives):
    reponse = client.post("/reservations", json=corps_libre)
    assert reponse.status_code == 409
    corps = reponse.json()
    assert corps["code"] == "quota_atteint"
    assert corps["message"]
```

C'est le second qui échoue aujourd'hui, et pour une raison qui n'a rien d'accidentel : la route de création du socle ne compte rien avant d'insérer, donc la sixième réservation passe un 201 comme les cinq premières. Le premier test, lui, passe déjà, ce qui est exactement ce qu'on attend d'un test de non-fermeture.

Un mot sur la conduite. Écrire les deux tests avant la règle, les lancer, constater un vert et un rouge, puis seulement implémenter le comptage. Un quota implémenté sans test rouge préalable est un quota dont personne ne sait s'il s'applique, et la démonstration en revue se réduit alors à une affirmation.

**Pour aller plus loin.** Reprenez le troisième usage de la section II, celui qui réserve puis annule au dernier moment autorisé, et dites ce qui le borne déjà dans le contrat. La réponse tient en un nom de code métier et en une ligne de l'extrait : `annulation_tardive`, levé par la route d'annulation avant la suppression de la ligne. L'exercice a une morale utile : tout abus n'appelle pas une règle neuve, et distinguer ce qui est déjà borné de ce qui ne l'est pas fait partie du travail de conception.

**Une variante pour aller plus loin encore.** Écrivez l'exigence qui manque au deuxième usage, celui du nom d'un tiers. Elle n'a pas besoin de seuil chiffré : elle peut être de la forme "le champ demandeur est l'appelant authentifié, et toute autre valeur est refusée". C'est une exigence vérifiable sans plafond, ce qui montre que le seuil n'est pas toujours un nombre, mais qu'il est toujours une condition qu'on peut observer.

</details>

---

[← Chapitre précédent](04-injections.md) · [Sommaire](Readme.md) · [Chapitre suivant →](06-authentification-defaillante.md)
