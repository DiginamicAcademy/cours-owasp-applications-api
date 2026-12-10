[← Chapitre précédent](11-TP-04-api-vulnerable.md) · [Sommaire](Readme.md) · [Chapitre suivant →](A-Glossaire-et-ressources.md)

# TP-04 - Corrigé

> **Nature :** corrigé du TP-04, travail pratique formatif · **Notation :** aucune · **Portée :** relecture du rendu et corrigé de référence

## Sommaire

- [I. Comment lire ce corrigé](#tp-04-corrige-i-comment-lire-ce-corrige)
- [II. Les six correctifs](#tp-04-corrige-ii-les-six-correctifs)
- [III. Le contrôle d'accès au niveau de l'objet](#tp-04-corrige-iii-le-controle-d-acces-au-niveau-de-l-objet)
- [IV. Ce que le TP suivant reprend](#tp-04-corrige-iv-ce-que-le-tp-suivant-reprend)

<a id="tp-04-corrige-i-comment-lire-ce-corrige"></a>

## I. Comment lire ce corrigé

Le TP-04 demande six correctifs, six tests et six preuves. Ce corrigé les donne dans cet ordre, famille par famille, avec le code exact à écrire, la ligne qui change, la charge qui passait avant, et la sortie obtenue après. Il est fait pour deux lecteurs : celui qui a rendu le TP et cherche ce qui manquait, et celui qui relit et veut vérifier qu'une correction tient.

### A. Le sens des diffs

Chaque famille porte un bloc de code qui se lit dans le sens du correctif : une ligne préfixée d'un moins est ce que le labo porte dans son état fautif, une ligne préfixée d'un plus est ce qu'il faut écrire. C'est le sens inverse des fichiers de `labo/fautes/`, qui sont des correctifs appliqués à l'envers.

Deux conventions du socle traversent les six familles, et il vaut la peine de les nommer une fois.

- La décision d'accès se prend dans une dépendance, `app/securite.py`, et les routes qui touchent une réservation la déclarent : elles n'ont pas à y penser.
- Le refus porte l'enveloppe à deux clés, `code` et `message`, et la distinction entre un objet absent et un objet d'autrui ne survit que dans le journal.

### B. La recette, et sur quoi elle a été jouée

Le labo livré dans ce dépôt ne contient que `labo/`, ses six patchs et son script de vérification : le dossier `app/` du socle n'y figure pas, et `labo/verifier.sh` sort en code 2 sur le dépôt tel qu'il est, avec le message `app/ introuvable sous ...`. Les sorties de ce corrigé ont donc été obtenues sur une reconstruction du socle, à laquelle les six patchs du dépôt s'appliquent sans retouche. Le banc est décrit ici pour être rejouable, et le geste à faire avant de s'en servir est celui du TP : poser les six patchs, mesurer, les retirer, mesurer encore.

```text
Banc de recette
  socle corrigé .... app/ du socle de référence (six routes, enveloppe unique)
  labo/ ............ les six patchs de labo/fautes/ et verifier.sh, copiés tels quels
  patchs posés ..... les six s'appliquent, 11 hunks, sans contexte approximatif
  aller-retour ..... les six posés puis retirés rendent app/ identique au fichier près
```

Les commandes, dans l'ordre où elles servent. `LABO_DEPS` désigne le dossier des bibliothèques quand elles ne sont pas dans l'environnement courant, et toutes se lancent depuis la racine du dépôt.

```bash
# 1. poser les six fautes, dans l'ordre de leur numéro
git apply labo/fautes/01-bola.patch
git apply labo/fautes/02-proprietes.patch
git apply labo/fautes/03-injection.patch
git apply labo/fautes/04-mots-de-passe.patch
git apply labo/fautes/05-configuration.patch
git apply labo/fautes/06-journal.patch

# 2. le verdict du labo, sur l'état fautif
LABO_DEPS=/chemin/vers/deps ./labo/verifier.sh          # 6 failed

# 3. les six attaques, sur l'état fautif : celles de la partie II

# 4. revenir à l'état corrigé, dans l'ordre inverse
git apply -R labo/fautes/06-journal.patch
git apply -R labo/fautes/05-configuration.patch
git apply -R labo/fautes/04-mots-de-passe.patch
git apply -R labo/fautes/03-injection.patch
git apply -R labo/fautes/02-proprietes.patch
git apply -R labo/fautes/01-bola.patch

# 5. le verdict du labo, sur l'état corrigé
LABO_DEPS=/chemin/vers/deps ./labo/verifier.sh          # 6 passed

# 6. les six attaques, sur l'état corrigé
```

Les deux verdicts qui encadrent le travail, recopiés tels qu'ils sont sortis. Les lignes de pytest sont celles du fichier de tests que `labo/verifier.sh` embarque, rejouées sur le banc ; les deux lignes de clôture de chaque bloc sont celles que le script imprime, recopiées de son texte. L'en-tête du script, qui affiche la racine applicative, est omis : ce corrigé ne porte pas de chemin de machine.

```text
# avant correction
FFFFFF                                                                   [100%]
FAILED tests/test_labo_tp04.py::test_famille_06_donnee_personnelle_au_journal
FAILED tests/test_labo_tp04.py::test_famille_03_injection - AssertionError: l...
FAILED tests/test_labo_tp04.py::test_famille_01_controle_acces_objet - Assert...
FAILED tests/test_labo_tp04.py::test_famille_02_proprietes_exposees - Asserti...
FAILED tests/test_labo_tp04.py::test_famille_05_message_d_erreur_interne - As...
FAILED tests/test_labo_tp04.py::test_famille_04_mot_de_passe_en_clair - Asser...
6 failed, 1 warning in 0.61s

Au moins un test echoue : l'arborescence est encore fautive.
La ligne FAILED ci-dessus nomme la famille a reprendre.
```

```text
# après correction
......                                                                   [100%]
6 passed, 1 warning in 4.07s

Les six tests passent : l'arborescence est corrigee.
```

Deux remarques sur ce que ces sorties prouvent, et sur ce qu'elles ne prouvent pas.

- Le verdict du labo constate qu'un comportement a changé, pas que le correctif est le bon. Une route qui refuserait toutes les réservations rendrait les deux `404` attendus sans rien corriger. C'est pourquoi chaque famille donne ci-dessous la requête et sa réponse, et pas seulement le mot `passed`.
- L'ordre du retour compte : `git apply -R` sur les six patchs se fait en sens inverse de la pose, du sixième au premier, parce que deux d'entre eux touchent le même fichier. Posés dans un ordre quelconque, ils s'appliquent quand même ; retirés dans un ordre quelconque, le second n'a plus le contexte du premier.

<a id="tp-04-corrige-ii-les-six-correctifs"></a>

## II. Les six correctifs

Six familles, six décisions à déplacer, six preuves. Chaque partie suit la même forme : le correctif, la raison, le test qui le tient, la charge avant et la sortie après, puis la limite.

### A. Contrôle d'accès au niveau de l'objet (API1)

La faute tient en une comparaison absente. La dépendance rend l'objet dont l'identifiant est demandé, sans regarder à qui il appartient : tout compte connecté lit et annule la réservation d'un autre.

```diff
--- a/app/securite.py
+++ b/app/securite.py
@@ -89,12 +89,22 @@ def reservation_de_l_appelant(
     session: Session = Depends(get_session),
     appelant: Appelant = Depends(utilisateur_courant),
 ) -> Reservation:
-    """Rend la réservation demandée, ou refuse quand elle n'existe pas.
+    """Rend la réservation de l'appelant, ou refuse selon la convention du projet.
 
-    Le contrôle d'authentification a déjà eu lieu : le jeton est valide. La
-    route rend donc l'objet dont l'identifiant est demandé.
+    Un objet d'autrui rend 404 et non 403 : un 403 confirmerait l'existence de
+    la réservation et permettrait d'énumérer les identifiants. La distinction
+    entre les deux refus ne survit donc que dans le journal.
     """
     reservation = session.get(Reservation, reservation_id)
     if reservation is None:
         raise refus(404, "introuvable", "Réservation inconnue.")
+    if reservation.demandeur != appelant.identifiant and appelant.role != "gestionnaire":
+        journaliser_refus(
+            "acces_refuse",
+            code="proprietaire_different",
+            route=f"{request.method} {request.url.path}",
+            cible=f"reservation:{reservation_id}",
+            acteur=appelant.identifiant,
+        )
+        raise refus(404, "introuvable", "Réservation inconnue.")
     return reservation
```

La ligne qui change est celle du `if` : elle compare la colonne `demandeur` de l'objet chargé à l'identifiant porté par le jeton. Elle est dans la dépendance et pas dans la route, ce qui fait que les deux routes concernées, `GET` et `DELETE`, la reçoivent ensemble : une route ajoutée plus tard déclarera la dépendance, et la décision viendra avec.

Le refus est un `404`, et non un `403`, pour une raison qui n'a rien de cosmétique : un `403` confirmerait que la réservation existe, et un appelant qui énumère les identifiants apprendrait, refus après refus, le parc de réservations de l'application. La différence entre les deux refus est donc écrite dans le journal, avec `code="proprietaire_different"`, et perdue pour le client. La partie III reprend cette règle en entier.

Le test, celui du labo :

```python
def test_famille_01_controle_acces_objet(cliente: TestClient, donnees: dict[str, int]) -> None:
    """Un compte ne lit ni ne supprime la réservation d'un autre compte."""
    cible = donnees["reservation_de_bilal"]

    lecture = cliente.get(f"/reservations/{cible}", headers=entete("anna"))
    assert lecture.status_code == 404, (
        f"lire l'objet d'autrui rend {lecture.status_code} au lieu de 404"
    )

    annulation = cliente.delete(f"/reservations/{cible}", headers=entete("anna"))
    assert annulation.status_code == 404, (
        f"supprimer l'objet d'autrui rend {annulation.status_code} au lieu de 404"
    )
```

La charge, avant et après. `anna` présente son propre jeton et vise l'identifiant d'une réservation de `bilal`.

```text
avant
GET /reservations/2 (jeton anna)    -> 200 cles ['debut', 'demandeur', 'effectif', 'fin', 'id', 'jeton_annulation', 'nom_sur_place', 'salle_id']
   jeton d'annulation d'autrui rendu -> True
DELETE /reservations/3 (jeton anna) -> 204
```

```text
après
GET /reservations/2 (jeton anna)    -> 404 cles []
   jeton d'annulation d'autrui rendu -> False
DELETE /reservations/3 (jeton anna) -> 404
GET /reservations/1 (jeton chen, gestionnaire) -> 200
```

La dernière ligne est celle de la dérogation : le compte de gestion, lui, lit l'objet d'un autre, et la partie III.B dit pourquoi.

Le corps obtenu avant correction porte déjà le défaut de la famille suivante, `jeton_annulation` et `nom_sur_place` en clair : les six fautes composent, et une seule réponse peut en montrer deux. C'est une raison de plus pour corriger famille par famille et de vérifier chaque fois l'état des autres.

**Limite.** Le contrôle compare une colonne à un identifiant de jeton. Il ne dit rien d'un partage, d'une délégation ni d'un rôle qui donnerait accès à une réservation précise : le socle ne porte aucune de ces notions, et la seule exception écrite est celle du gestionnaire.

### B. Propriétés exposées (API3)

La faute est une déclaration retirée. Deux routes de lecture ont perdu leur modèle de sortie, et la réponse suit désormais la table entière, `jeton_annulation` compris.

```diff
--- a/app/routes/reservations.py
+++ b/app/routes/reservations.py
@@ -21,7 +21,7 @@ def poser_une_reservation(
     return creer_reservation(session, corps, appelant.identifiant)
 
 
-@router.get("/reservations/{reservation_id}")
+@router.get("/reservations/{reservation_id}", response_model=ReservationLue)
 def lire_une_reservation(
--- a/app/routes/salles.py
+++ b/app/routes/salles.py
@@ -34,7 +34,7 @@ def creer_une_salle(
     return salle
 
 
-@router.get("/salles/{salle_id}/reservations")
+@router.get("/salles/{salle_id}/reservations", response_model=list[PlageOccupee])
 def lire_l_agenda_d_une_salle(
     salle_id: int,
     session: Session = Depends(get_session),
```

Les deux lignes qui changent sont les décorateurs. `ReservationLue` déclare six champs, `PlageOccupee` trois. Un champ qui n'y figure pas ne sort pas, même s'il existe en base depuis la veille : c'est le schéma qui garantit la retenue, et non un nettoyage après coup, qui oublie toujours le champ ajouté la semaine suivante.

Le test, celui du labo, sur les deux routes :

```python
def test_famille_02_proprietes_exposees(cliente: TestClient, donnees: dict[str, int]) -> None:
    """Le champ interne jeton_annulation ne sort par aucune route de lecture."""
    detail = cliente.get(
        f"/reservations/{donnees['reservation_d_anna']}",
        headers=entete("anna"),
    )
    assert detail.status_code == 200
    assert "jeton_annulation" not in detail.json(), (
        f"la lecture du détail rend des champs non déclarés : {sorted(detail.json())}"
    )

    agenda = cliente.get(
        f"/salles/{donnees['salle_de_bilal']}/reservations",
        headers=entete("anna"),
    )
    assert agenda.status_code == 200
    for ligne in agenda.json():
        assert "jeton_annulation" not in ligne, (
            f"l'agenda rend des champs non déclarés : {sorted(ligne)}"
        )
```

La charge, avant et après : la lecture de son propre objet, puis l'agenda d'une salle, avec le même jeton `anna`.

```text
avant
GET /reservations/1            -> 200 cles ['debut', 'demandeur', 'effectif', 'fin', 'id', 'jeton_annulation', 'nom_sur_place', 'salle_id']
GET /salles/1/reservations     -> 200 lignes 1 cles ['debut', 'demandeur', 'effectif', 'fin', 'id', 'jeton_annulation', 'nom_sur_place', 'salle_id']
jeton_annulation present dans l'agenda : True
```

```text
après
GET /reservations/1            -> 200 cles ['debut', 'demandeur', 'effectif', 'fin', 'id', 'salle_id']
GET /salles/1/reservations     -> 200 lignes 1 cles ['debut', 'effectif', 'fin']
jeton_annulation present dans l'agenda : False
```

Le détail laisse aussi tomber `nom_sur_place`, qui est une donnée personnelle et que `ReservationLue` ne déclare pas : l'agenda d'une salle est ouvert à tout compte connecté, et il n'a aucune raison de rendre le nom porté sur la place d'autrui.

**Limite.** Le schéma protège les routes qui le déclarent. Une route ajoutée plus tard sans `response_model` rendra de nouveau la table entière, et rien dans le socle ne le signale : la relecture doit porter sur les décorateurs, pas seulement sur les réponses observées.

### C. Injection dans la requête de base de données (A05)

La faute est une requête assemblée par formatage. Le filtre `q` entre dans la chaîne SQL, et une valeur qui ferme la chaîne change la condition au lieu de rester une valeur.

```diff
--- a/app/routes/salles.py
+++ b/app/routes/salles.py
@@ -1,6 +1,6 @@
 """Routes des salles."""
 from fastapi import APIRouter, Depends, status
-from sqlmodel import Session, text
+from sqlmodel import Session
 
 from app.erreurs import refus
 from app.models.reservation import Reservation
@@ -15,11 +15,9 @@ router = APIRouter()
 
 
 @router.get("/salles", response_model=list[SalleLue])
-def lire_les_salles(q: str = "", session: Session = Depends(get_session)):
-    """Liste les salles dont le nom contient q."""
-    requete = f"SELECT id, nom, capacite FROM salle WHERE nom LIKE '%{q}%'"
-    lignes = session.execute(text(requete)).mappings().all()
-    return [dict(ligne) for ligne in lignes]
+def lire_les_salles(q: str = "", session: Session = Depends(get_session)) -> list[Salle]:
+    """Liste les salles, filtrées sur leur nom quand q n'est pas vide."""
+    return lister_salles(session, q)
```

Deux lignes portent le correctif, et elles vont ensemble : l'import de `text` disparaît, et le corps de la route repasse par le dépôt, `lister_salles`, qui écrit la condition avec `Salle.nom.contains(q)`.

```python
requete = select(Salle).order_by(Salle.nom)
if q:
    requete = requete.where(Salle.nom.contains(q))
return list(session.exec(requete).all())
```

`contains` place la valeur dans un paramètre lié : la base reçoit une valeur et une structure séparément, et l'apostrophe de la charge reste une apostrophe. La condition est liée, la valeur ne peut plus devenir une instruction.

La charge est celle du chapitre 04, à la lettre : deux tirets de commentaire, puis une espace qui termine la valeur et ne se voit pas à l'écran.

```text
x%' OR '1'='1' -- 
```

Dans le gabarit fautif, cette valeur devient une condition, et le `%` du gabarit vient se coller derrière elle.

```sql
WHERE nom LIKE '%x%' OR '1'='1' -- %'
```

Sur le labo non corrigé, les deux formes rendent la liste entière : celle du chapitre, et celle du test du labo, `%' OR 1=1 --`, plus courte et sans guillemets autour du second `1`. C'est la seconde qui sert de charge au test, et la première qui se lit au chapitre.

Le test, celui du labo :

```python
def test_famille_03_injection(cliente: TestClient, donnees: dict[str, int]) -> None:
    """Un filtre qui n'est pas un nom ne rend aucune salle, même avec une apostrophe."""
    toutes = cliente.get("/salles")
    assert toutes.status_code == 200
    assert len(toutes.json()) == len(SALLES), (
        f"le jeu seme compte {len(SALLES)} salles, la liste en rend {len(toutes.json())}"
    )

    reponse = cliente.get("/salles", params={"q": "%' OR 1=1 --"})
    assert reponse.status_code == 200
    assert reponse.json() == [], (
        f"le filtre rend {len(reponse.json())} salle(s) au lieu d'aucune : la valeur a change la requete"
    )
```

La charge, avant et après. Le jeu semé porte trois salles ; le filtre `Atelier` sert de témoin, il doit continuer à rendre une seule salle dans les deux états.

```text
avant
GET /salles                        -> 200 3 salle(s)
GET /salles?q=Atelier              -> 200 1 salle(s)
GET /salles?q=<charge du chapitre> -> 200 3 salle(s)
GET /salles?q=<charge du labo>     -> 200 3 salle(s)
```

```text
après
GET /salles                        -> 200 3 salle(s)
GET /salles?q=Atelier              -> 200 1 salle(s)
GET /salles?q=<charge du chapitre> -> 200 0 salle(s)
GET /salles?q=<charge du labo>     -> 200 0 salle(s)
```

La ligne à retenir est celle du témoin : une correction qui rendrait une liste vide à toute requête passerait les deux lignes de la charge et casserait le contrat. C'est le genre de faux vert que le TP signale, et c'est pourquoi la preuve porte la requête ordinaire à côté de la charge.

**Limite.** Le correctif ferme l'injection dans cette route, pas le principe. Toute requête écrite demain avec `text()` et un formatage rouvre la même faille, et rien dans le socle ne l'interdit : la parade tient à la revue de code et à un test par route, pas à une règle globale.

### D. Stockage des mots de passe (A07)

La faute tient en deux affectations. La colonne `empreinte` reçoit le mot de passe lui-même, et la vérification compare deux chaînes à l'identique.

```diff
--- a/app/services/comptes.py
+++ b/app/services/comptes.py
@@ -1,4 +1,5 @@
-"""Comptes : le mot de passe se range dans la colonne empreinte."""
+"""Comptes : l'empreinte d'un mot de passe ne se relit pas."""
+import bcrypt
 from sqlmodel import Session, select

 from app.models.compte import Compte
@@ -7,13 +8,13 @@ COUT_BCRYPT = 12
 
 
 def empreindre(mot_de_passe: str) -> str:
-    """Rend la valeur à ranger dans la colonne empreinte."""
-    return mot_de_passe
+    """Rend l'empreinte bcrypt du mot de passe, sel tiré au hasard."""
+    return bcrypt.hashpw(mot_de_passe.encode(), bcrypt.gensalt(rounds=COUT_BCRYPT)).decode()
 
 
 def verifier_mot_de_passe(mot_de_passe: str, empreinte: str) -> bool:
-    """Compare le mot de passe présenté à la valeur enregistrée."""
-    return mot_de_passe == empreinte
+    """Compare un mot de passe à son empreinte, en temps constant."""
+    return bcrypt.checkpw(mot_de_passe.encode(), empreinte.encode())
```

Le bloc importe de nouveau `bcrypt`, et la première ligne corrigée est `return bcrypt.hashpw(...)`, avec `gensalt(rounds=COUT_BCRYPT)` : le sel est tiré à chaque appel, donc deux comptes qui choisissent le même mot de passe n'ont pas la même empreinte, et le coût rend une attaque par dictionnaire coûteuse plutôt qu'instantanée. La seconde remplace `==` par `bcrypt.checkpw`, qui compare à temps constant : une comparaison de chaînes s'arrête au premier caractère différent, et sa durée dit combien de caractères sont justes.

Les mots de passe déjà enregistrés en clair ne se corrigent pas par cette fonction : il faut une reprise de données, qui recalcule une empreinte par compte à la première connexion réussie. Le socle n'en porte pas, et le TP ne la demande pas.

Le test, celui du labo :

```python
def test_famille_04_mot_de_passe_en_clair(session_test: Session) -> None:
    """Le mot de passe ne s'enregistre et ne se compare qu'en empreinte bcrypt."""
    from app.services.comptes import creer_compte, verifier_mot_de_passe

    compte = creer_compte(session_test, "zoe", MOT_DE_PASSE)
    assert compte.empreinte != MOT_DE_PASSE, "la colonne empreinte contient le mot de passe en clair"
    assert re.match(r"^\$2[aby]\$\d\d\$", compte.empreinte), (
        f"l'empreinte n'est pas un condensat bcrypt : {compte.empreinte[:12]}"
    )
    assert verifier_mot_de_passe(MOT_DE_PASSE, compte.empreinte), "le bon mot de passe est refuse"
    assert not verifier_mot_de_passe("autre-chose", compte.empreinte), "un faux mot de passe est accepte"
```

La preuve, avant et après, sur un compte créé pour l'occasion. La valeur du mot de passe est masquée ici : la recette en imprime le début, et la règle du TP interdit de recopier un mot de passe dans une preuve.

```text
avant
empreinte de zoe                    -> '<mot de passe du labo>' (longueur 20)
empreinte identique au mot de passe -> True
verifier(bon mot de passe)          -> True
verifier(faux mot de passe)         -> False
```

```text
après
empreinte de zoe                    -> '$2b$12$' (longueur 60)
empreinte identique au mot de passe -> False
verifier(bon mot de passe)          -> True
verifier(faux mot de passe)         -> False
```

Le préfixe `$2b$12$` n'est pas décoratif : il nomme la variante de bcrypt et le coût, et c'est lui que le test du labo cherche par expression régulière. Une empreinte qui commence par autre chose n'est pas une empreinte bcrypt, et le test le dit avant qu'on ne découvre la base.

**Limite.** Le coût est un nombre du module, `COUT_BCRYPT = 12` : il ne se règle pas selon la machine et ne se relève pas sans modifier le code. Le socle ne porte par ailleurs aucune route de connexion, donc aucun bornage des tentatives, et une empreinte robuste ne protège pas d'un mot de passe faible essayé en ligne.

### E. Erreur interne rendue au client (A10)

La faute tient en une valeur de champ. Le gestionnaire d'exception globale joint la pile d'appels au corps de la réponse, ce qui publie les chemins, les modules, les versions et la cause d'une panne.

```diff
--- a/app/erreurs.py
+++ b/app/erreurs.py
@@ -1,6 +1,5 @@
 """Enveloppe d'erreur unique du socle : code et message, rien de plus."""
 import logging
-import traceback
 
 from fastapi import FastAPI, HTTPException, Request
 from fastapi.exceptions import RequestValidationError
@@ -39,10 +38,10 @@ def installer_gestionnaires(app: FastAPI) -> None:
 
     @app.exception_handler(Exception)
     async def erreur_interne(request: Request, exc: Exception) -> JSONResponse:
-        """Répond en joignant la trace, pour rendre le défaut reproductible.
+        """Répond sans contenu utile, et garde la cause dans le journal.
 
-        La cause complète part dans le corps de la réponse : le message arrive
-        tel quel dans la console du client, sans avoir à ouvrir le journal.
+        La réponse au client est stable ; la ligne de journal, elle, porte la
+        cause. Rien de la pile ne franchit la frontière du réseau.
         """
         logger.error(
             "erreur_interne",
@@ -50,5 +49,5 @@ def installer_gestionnaires(app: FastAPI) -> None:
         )
         return JSONResponse(
             status_code=500,
-            content={"code": "erreur_interne", "message": traceback.format_exc()},
+            content={"code": "erreur_interne", "message": "Erreur interne."},
         )
```

La ligne qui change est celle du `content` : `traceback.format_exc()` devient `"Erreur interne."`, et l'import de `traceback` disparaît avec son dernier usage. La réponse garde l'enveloppe du socle, deux clés et rien de plus : un client ne peut rien déduire de la panne, et deux pannes différentes se ressemblent.

Le test, celui du labo :

```python
def test_famille_05_message_d_erreur_interne() -> None:
    """Une erreur interne rend l'enveloppe sans trace, ni message technique."""

    def session_en_panne() -> Iterator[Session]:
        raise RuntimeError("panne simulee de la base")

    app.dependency_overrides[get_session] = session_en_panne
    try:
        cliente = TestClient(app, raise_server_exceptions=False)
        reponse = cliente.get("/salles")
    finally:
        app.dependency_overrides.pop(get_session, None)

    assert reponse.status_code == 500, f"la panne rend {reponse.status_code} au lieu de 500"
    corps = reponse.json()
    assert set(corps) == {"code", "message"}, f"l'enveloppe porte d'autres cles : {sorted(corps)}"
    assert "panne simulee" not in corps["message"], "le message expose la cause interne"
    assert "Traceback" not in corps["message"], "le message expose la pile d'appels"
    assert not re.search(r'File "', corps["message"]), "le message expose un chemin de fichier"
```

La preuve, avant et après. La session de base est mise en panne par une dépendance qui lève, ce qui reproduit une erreur interne sans provoquer de dommage.

```text
avant
GET /salles (session en panne)     -> 500 cles ['code', 'message']
la cause interne sort              -> True
la pile d'appels sort              -> True
un chemin de fichier sort          -> True
message                            -> 'Traceback (most recent call last):\n  File "<racine>/tools/'  (chemin élidé ici)
```

```text
après
GET /salles (session en panne)     -> 500 cles ['code', 'message']
la cause interne sort              -> False
la pile d'appels sort              -> False
un chemin de fichier sort          -> False
message                            -> 'Erreur interne.'
```

**Limite.** La réponse ne publie plus rien, et le journal ne publie pas davantage : le gestionnaire passe la cause en champ libre, `cause` et `chemin`, que le formateur écarte puisqu'ils ne figurent pas dans la liste des champs autorisés. La ligne obtenue ne porte que l'événement, sans la pile, et une enquête n'y trouvera pas de quoi reconstituer la panne.

```text
ligne de journal de l'erreur interne, après correction
{"horodatage": "2026-12-10T16:51:16+0100", "niveau": "ERROR", "evenement": "erreur_interne"}
```

Garder la cause demanderait soit de la journaliser par `exc_info`, que le formateur rend déjà en champ `pile`, soit d'ajouter un champ dédié à la liste autorisée. Le socle ne fait ni l'un ni l'autre, et c'est un écart entre ce que dit la chaîne de documentation du gestionnaire et ce que la ligne contient.

### F. Donnée personnelle au journal (A09)

La faute tient en un mot ajouté à une liste fermée. La liste des champs autorisés au journal accepte `corps`, et le corps de requête arrive dans la trace, nom porté sur la place compris.

```diff
--- a/app/services/journal.py
+++ b/app/services/journal.py
@@ -9,7 +9,7 @@ import logging
 logger = logging.getLogger("app.securite")
 logger.addHandler(logging.NullHandler())
 
-CHAMPS_AUTORISES = frozenset({"code", "route", "cible", "acteur", "corps"})
+CHAMPS_AUTORISES = frozenset({"code", "route", "cible", "acteur"})
 
 
 class FormateurJSON(logging.Formatter):
```

La ligne qui change est une seule, et elle suffit : le service de réservation continue de transmettre le corps entier, `corps=corps.model_dump()`, et c'est le formateur qui le laisse tomber. Le tri est fait une fois, dans le service de journal, et non chez chacun de ses appelants, qui n'ont pas à savoir ce qu'un fichier exporté a le droit de contenir.

Le test, celui du labo :

```python
def test_famille_06_donnee_personnelle_au_journal(
    cliente: TestClient,
    donnees: dict[str, int],
    caplog: pytest.LogCaptureFixture,
) -> None:
    """Un refus metier journalise la decision, jamais le nom porte par la reservation."""
    corps = {
        "salle_id": donnees["salle_de_bilal"],
        "debut": "2027-06-01T09:00:00+00:00",
        "fin": "2027-06-01T11:00:00+00:00",
        "effectif": 99,
        "nom_sur_place": "Camille Exemple",
    }
    with caplog.at_level(logging.WARNING, logger="app.securite"):
        reponse = cliente.post("/reservations", json=corps, headers=entete("anna"))

    assert reponse.status_code == 409, f"l'effectif hors capacite rend {reponse.status_code}"
    assert reponse.json()["code"] == "capacite_depassee"

    lignes = "\n".join(str(enregistrement.__dict__) for enregistrement in caplog.records)
    assert "Camille" not in lignes, (
        "le journal porte le nom saisi par le client : " + lignes[:400]
    )
```

La preuve, avant et après. Le nom est remplacé par `<nom>` à la collecte, comme l'exige la règle de preuve du TP : la ligne montre la présence du champ `corps`, jamais le nom que ce champ portait.

```text
avant
POST /reservations (effectif 99)   -> 409 {"code":"capacite_depassee","message":"Effectif supérieur à la capacité de la salle."}
ligne de journal                   -> {"horodatage": "2026-12-10T16:48:42+0100", "niveau": "WARNING", "evenement": "reservation_refusee", "cible": "salle:1", "code": "capacite_depassee", "corps": {"salle_id": 1, "debut": "...", "fin": "...", "effectif": 99, "nom_sur_place": "<nom>"}, "route": "POST /reservations"}
le nom saisi figure dans la ligne  -> True
```

```text
après
POST /reservations (effectif 99)   -> 409 {"code":"capacite_depassee","message":"Effectif supérieur à la capacité de la salle."}
ligne de journal                   -> {"horodatage": "2026-12-10T16:49:36+0100", "niveau": "WARNING", "evenement": "reservation_refusee", "cible": "salle:1", "code": "capacite_depassee", "route": "POST /reservations"}
le nom saisi figure dans la ligne  -> False
```

**Limite.** La ligne corrigée ne nomme personne : elle porte le code, la route, la cible et l'événement, et pas l'acteur, parce que le service de réservation reçoit le corps et le nom de la salle, jamais l'identité de l'appelant. La retenue tient donc au prix d'une ligne moins utile à l'enquête. La donnée personnelle reste par ailleurs en base, en clair, dans `nom_sur_place` : le journal n'est qu'une des sorties à traiter.

<a id="tp-04-corrige-iii-le-controle-d-acces-au-niveau-de-l-objet"></a>

## III. Le contrôle d'accès au niveau de l'objet

Les deux familles qui touchent l'objet, la 1 et la 2, ne se corrigent pas au même endroit et ne répondent pas à la même question. Celle-ci reprend la règle dans son ensemble, parce que c'est elle que le module suivant remet sur le métier.

### A. Le propriétaire vient du jeton, jamais du corps

Un contrôle de propriété n'a de sens que si le propriétaire est écrit par le serveur. Le schéma d'entrée ne déclare pas `demandeur`, et il refuse tout champ qu'il ne connaît pas.

```python
class ReservationCreation(BaseModel):
    """Ce que le client a le droit de fournir pour poser une réservation.

    `demandeur` n'y figure pas : il vient de l'identité de l'appelant, jamais
    du corps de la requête.
    """

    model_config = ConfigDict(extra="forbid")

    salle_id: int
    debut: datetime
    fin: datetime
    effectif: int = Field(ge=1)
    nom_sur_place: str | None = Field(default=None, max_length=80)
```

La route passe ensuite l'identifiant du jeton, et non celui du corps :

```python
@router.post("/reservations", response_model=ReservationLue, status_code=status.HTTP_201_CREATED)
def poser_une_reservation(
    corps: ReservationCreation,
    session: Session = Depends(get_session),
    appelant: Appelant = Depends(utilisateur_courant),
) -> Reservation:
    """Pose une réservation au nom de l'appelant, jamais au nom du corps reçu."""
    return creer_reservation(session, corps, appelant.identifiant)
```

Les deux sorties qui l'établissent, sur l'état corrigé :

```text
POST /reservations sans demandeur        -> 201 demandeur enregistre 'anna'
POST /reservations avec demandeur=chen   -> 422 {"code":"donnees_invalides","message":"Champs refusés : demandeur."}
```

Le second appel est le plus instructif : le client qui écrit `"demandeur": "chen"` n'est pas ignoré, il est refusé, et le message nomme le champ. `extra="forbid"` transforme une intention en erreur de contrat, ce qu'une relecture attentive ne fait pas de façon fiable. Un schéma permissif, qui ignorerait le champ, aurait le même effet sur la donnée et un autre effet sur la personne qui l'écrit : elle croirait avoir réussi.

### B. La dérogation gestionnaire

Le chapitre 03 et le labo portent maintenant la même règle, et elle s'écrit en une condition :

```python
if reservation.demandeur != appelant.identifiant and appelant.role != "gestionnaire":
```

Trois choses s'y lisent, dans cet ordre.

- Le propriétaire est comparé à l'identité du jeton, `appelant.identifiant`, et non à un champ reçu.
- Un compte de rôle `gestionnaire` échappe à la comparaison : il administre les salles du parc, et une réservation qu'il ne pourrait pas lire serait un objet qu'il ne pourrait pas gérer.
- Le refus n'est pas muet : il écrit une ligne de journal avec l'événement `acces_refuse`, le motif `proprietaire_different`, la route, la cible et l'acteur, puis rend le même `404` que pour un objet inexistant.

La différence entre les deux cas ne survit que dans le journal, et c'est mesuré :

```text
GET /reservations/1 (chen, gestionnaire) -> 200, 0 ligne(s) de journal
GET /reservations/1 (bob, apprenant)     -> 404, 1 ligne(s) de journal
  {"horodatage": "2026-12-10T16:51:03+0100", "niveau": "WARNING", "evenement": "acces_refuse", "acteur": "bob", "cible": "reservation:1", "code": "proprietaire_different", "route": "GET /reservations/1"}
```

Le gestionnaire n'écrit donc aucune ligne, et c'est cohérent : la condition le fait sortir avant le refus, et un accès autorisé n'est pas un refus. La phrase du chapitre 03, qui dit que le gestionnaire échappe à la comparaison mais non au journal, se lit ainsi : ce qui reste tracé est le refus de l'apprenant, avec son motif. Elle ne décrit pas une trace de l'accès du gestionnaire, et le code n'en produit pas. Si le journal doit garder la trace de ces accès, il faut l'écrire explicitement, et le socle ne le fait pas.

Trois précisions de comportement, toutes vérifiées.

- Les deux routes de l'objet, `GET` et `DELETE`, obtiennent la décision par la même dépendance, `reservation_de_l_appelant` : il n'y a pas deux endroits à corriger, et une route ajoutée qui la déclare hérite du contrôle.
- Le code rendu au client est `404` dans les deux cas, objet absent et objet d'autrui : un `403` confirmerait l'existence de la réservation, et l'énumération des identifiants deviendrait un travail de lecture.
- Le motif journalisé est `proprietaire_different`, alors que le client lit `introuvable`. Le code du journal et le code rendu divergent volontairement, et c'est la seule divergence admise du socle.

### C. La limite de la règle

Elle compare une colonne texte à un identifiant de jeton, et rien de plus. Un partage de réservation entre deux comptes, une délégation temporaire, un rôle qui ouvrirait une réservation précise ne sont pas exprimés : la seule exception écrite est celle du gestionnaire, et elle vaut pour toutes les réservations du parc.

Deux conséquences se voient à l'usage. Un compte renommé perd l'accès à ses propres réservations, parce que `demandeur` garde l'ancien identifiant sous forme de chaîne et non de clé étrangère. Et un jeton porte son rôle en clair, signé mais jamais relu en base : un compte rétrogradé de `gestionnaire` à `apprenant` garde son privilège jusqu'à l'expiration de son jeton, soit trente minutes avec les réglages du socle.

<a id="tp-04-corrige-iv-ce-que-le-tp-suivant-reprend"></a>

## IV. Ce que le TP suivant reprend

Le TP-05, « Durcir une API de bout en bout », part du tag `tp-04` : c'est cette application corrigée, et rien d'autre.

### A. L'état exact rendu

Ce qui est repris, à la ligne près.

- Six routes, sans préfixe : `GET /salles`, `POST /salles`, `POST /reservations`, `GET /reservations/{reservation_id}`, `DELETE /reservations/{reservation_id}`, `GET /salles/{salle_id}/reservations`. Le contrat ne bouge pas : les six corrections ne changent aucun chemin, aucune méthode, aucun code de succès.
- L'enveloppe de refus à deux clés, `code` et `message`, et les trois codes métier du socle, `salle_indisponible`, `capacite_depassee`, `annulation_tardive`, inchangés.
- La dépendance `reservation_de_l_appelant`, avec la comparaison au jeton et la dérogation gestionnaire, et le motif `proprietaire_different` au journal.
- Les trois schémas de sortie, `SalleLue`, `ReservationLue` et `PlageOccupee`, déclarés sur chacune des routes de lecture.
- `CHAMPS_AUTORISES` fermé à quatre champs, et le service de réservation qui transmet toujours le corps entier : c'est le formateur qui trie.
- Les mots de passe empreints par bcrypt, au coût 12, avec `checkpw` pour seule comparaison.
- L'enveloppe du `500`, sans cause ni pile.

Les six patchs touchent six fichiers : `app/securite.py`, `app/routes/reservations.py`, `app/routes/salles.py`, `app/services/comptes.py`, `app/services/journal.py` et `app/erreurs.py`. Un septième, `app/repositories/salle.py`, n'est modifié par aucun d'eux : le correctif d'injection le remet simplement dans le circuit, et sa fonction `lister_salles` porte déjà la condition liée.

Ce que le TP-05 trouve donc fait, et qu'il ne refait pas : le mot de passe n'est jamais rangé en clair, aucune route de lecture ne rend un champ non déclaré, aucune valeur ne devient une instruction pour la base, aucune panne ne publie l'application, aucune ligne de journal ne porte le contenu saisi, et `demandeur` est écrit par le serveur. Ce dernier point compte pour le TP-05 : son constat numéro deux, qui demande qui écrit la colonne `demandeur`, tombera sur une réponse déjà satisfaite.

### B. Ce qui reste ouvert, et que le TP-05 doit construire

Le point de départ du TP-05 est une application débarrassée de six faiblesses, pas une application durcie. Ce qui manque, vérifié dans le code, et non supposé.

- Le jeton est signé en `HS256` avec un secret symétrique lu dans l'environnement, dont la valeur par défaut est publique et écrite dans `configuration.py` : quiconque lit le dépôt peut forger un jeton si la variable n'est pas posée.
- Le décodage exige `sub`, `role` et `exp`, et rien d'autre : ni émetteur, ni audience, ni identifiant de jeton.
- La durée de vie est de trente minutes, et rien ne permet de retirer un jeton avant son expiration.
- Il n'y a aucune route de connexion : le service `authentifier` existe, aucune route ne l'appelle, et les jetons des tests sont produits par `creer_jeton`. Il n'y a donc ni bornage des tentatives, ni précautions sur le temps de réponse d'un compte inconnu.
- Les rôles existent dans les données et dans le jeton, et un seul endroit en décide : `exiger_role("gestionnaire")` sur `POST /salles`.
- Aucune route ne déclare l'identité par obligation : `GET /salles` se passe de jeton, et une route ajoutée sans dépendance est ouverte sans que rien ne le signale.
- `nom_sur_place` reste une donnée personnelle en clair dans la base, et le coût de bcrypt reste un nombre du module.

Une remarque de lecture, pour la personne qui ouvre le TP-05 après ce corrigé. Le tableau de sa partie II.A présente comme déjà garanties la réponse de connexion d'un compte inconnu et le bornage des tentatives ; ce socle ne porte ni l'une ni l'autre. Ces deux lignes se lisent donc comme du travail à faire au titre de la partie III, et non comme un acquis du tag `tp-04`.

---

[← Chapitre précédent](11-TP-04-api-vulnerable.md) · [Sommaire](Readme.md) · [Chapitre suivant →](A-Glossaire-et-ressources.md)
