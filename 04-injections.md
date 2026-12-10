[← Chapitre précédent](03-controle-acces.md) · [Sommaire](Readme.md) · [Chapitre suivant →](05-conception-et-flux-metier.md)

# 04 - Injections

## Objectifs

Le chapitre précédent a montré qu'un contrôle d'accès déplacé dans le client ne protège rien, et que le serveur seul décide. Ce contrôle suppose encore que ce qui arrive dans une requête reste une valeur. Une recherche qui reçoit un nom de salle reçoit parfois une condition, et c'est la requête entière qui change de sens.

À l'issue de ce chapitre, vous serez capable de :

- expliquer le mécanisme commun aux injections, au-delà de SQL ;
- construire une requête vulnérable, puis la même en paramètres ;
- reconnaître une entrée qui devient du code ailleurs que dans une base ;
- dire ce que la validation garantit et ce qu'elle ne garantit pas ;
- écrire le test qui distingue la version corrigée de l'ancienne.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. Une entrée qui devient du code](#04-i-une-entrée-qui-devient-du-code)
- [II. La concaténation](#04-ii-la-concaténation)
- [III. La requête paramétrée](#04-iii-la-requête-paramétrée)
- [IV. L'injection hors de la base](#04-iv-linjection-hors-de-la-base)
- [V. Valider, puis prouver](#04-v-valider-puis-prouver)
- [Exercices](#04-exercices)

<a id="04-i-une-entrée-qui-devient-du-code"></a>

## I. Une entrée qui devient du code

L'injection, telle que l'OWASP (Open Worldwide Application Security Project) la classe en A05, recouvre des familles que la pratique nomme séparément : SQL, commande système, chemin de fichier, gabarit. Le nom change avec la couche attaquée, la cause non. Un texte écrit par un appelant finit par être lu comme une instruction par la couche qui le reçoit, et cette couche n'a aucun moyen de faire la différence.

### A. La frontière entre donnée et instruction

Chaque couche qui reçoit du texte possède sa grammaire. Une valeur reste une donnée tant qu'elle est transmise à côté du texte interprété ; elle devient une instruction dès qu'elle est collée dedans.

| Couche qui reçoit le texte | Ce qui y fait instruction | Ce qu'une valeur peut y ajouter |
| --- | --- | --- |
| Moteur SQL | le guillemet qui ferme une chaîne, un mot-clé | une condition, une seconde requête |
| Shell du système | le point-virgule, la barre verticale, la substitution | une seconde commande |
| Système de fichiers | le séparateur de chemin, la remontée de répertoire | un chemin hors du dossier prévu |
| Moteur de gabarit | ses délimiteurs d'expression | un objet du contexte, un appel de fonction |

La frontière n'est donc ni celle du réseau ni celle du formulaire : c'est celle de l'interpréteur. Un appelant qui envoie un nom de salle n'atteint pas le moteur SQL tant que ce nom reste une donnée. Assembler le texte avant de l'envoyer supprime cette séparation, et rien en aval ne la rétablit.

La question de revue tient en une phrase, et elle se pose devant chaque ligne qui construit un texte destiné à être interprété : qu'est-ce qui, dans cette chaîne, vient de l'appelant. Si la réponse est rien, la ligne est sûre et le restera. Si la réponse est un champ, une valeur ou un paramètre, la ligne est le lieu du défaut, et le correctif ne consiste pas à filtrer ce qui entre mais à changer la façon dont la valeur rejoint le texte.

Une entrée, au sens de ce chapitre, est tout ce qui vient d'un appelant : un paramètre de la chaîne de requête, un segment de chemin, un en-tête, un champ du corps. Un formulaire n'est qu'une des façons d'en produire, et la plus visible, donc la plus contrôlée. Deux autres sources se laissent oublier. Un segment de chemin déclaré comme un nombre n'est pas une entrée dangereuse, et c'est la seule catégorie où l'on peut s'en remettre au contrat. Et la réponse d'un service tiers est une entrée comme une autre dès qu'elle alimente une requête ou un chemin : elle a été écrite par quelqu'un qui n'a pas de compte chez vous.

![Une même requête menée deux fois : en haut la valeur reçue est assemblée dans le texte SQL et la base la lit comme du code, en bas le texte reste fixe, la valeur part à côté et le pilote la lie à son emplacement.](assets/injection-sequence.svg)

### B. Quatre familles, un principe

Les quatre familles se corrigent de la même façon : ne jamais construire le texte interprété par assemblage, et lier la valeur au dernier moment. Ce qui change d'une couche à l'autre est le mécanisme de liaison, pas le principe.

1. En SQL, on lie des paramètres ; le pilote transmet la requête et ses valeurs séparément.
2. En ligne de commande, on passe une liste d'arguments sans shell ; chaque élément reste un argument.
3. Sur un chemin, on résout le chemin puis on vérifie qu'il reste sous la racine prévue.
4. Dans un gabarit, on laisse l'échappement automatique actif et on ne marque comme sûr aucun contenu venu d'un appelant.

Le principe dit aussi où se place le correctif, et c'est ce qui le rend économique. Il y a un seul endroit où le texte interprété est construit ; c'est là que la liaison se fait, une fois, pour toutes les valeurs qui empruntent ce chemin. Une route qui assemble sa requête à trois endroits demande trois corrections, et il suffit d'en oublier une pour que le défaut survive au correctif. La contrainte de forme rejoint ici la contrainte de sécurité : une requête se construit à un seul endroit, comme un contrôle d'accès se déclare dans une seule dépendance.

Une même valeur traverse souvent plusieurs couches dans un seul appel. Elle entre dans une requête, ressort dans une ligne de journal, puis dans un fichier exporté. Chaque couche qui l'interprète est une frontière, et une valeur peut être correctement liée en SQL puis collée dans un chemin de fichier dix lignes plus loin, dans la même fonction. Le défaut ne se cherche donc pas route par route, mais couche par couche.

L'OWASP Top 10 2025 place cette famille en A05, sous <https://owasp.org/Top10/2025/>. Le même intitulé portait le code A03 dans l'édition 2021, et beaucoup de notes internes emploient encore ce code ; en 2025, A03 désigne les défaillances de chaîne d'approvisionnement logicielle. Recopier un commentaire de 2021 sans le relire place donc le défaut dans la mauvaise catégorie. L'API Security Top 10 2023, sous <https://owasp.org/API-Security/editions/2023/en/0x11-t10/>, ne comporte pas de catégorie dédiée à l'injection : elle existait sous le nom API8 dans l'édition 2019, et c'est A05 qui s'applique désormais, quel que soit le style d'interface exposé.

<a id="04-ii-la-concaténation"></a>

## II. La concaténation

La faille tient en une ligne, et cette ligne a l'air d'une commodité : une variable posée au milieu d'une chaîne de format. Sur le labo, la liste des salles accepte un filtre sur le nom, et la première version du filtre assemble la condition.

### A. Ce que la chaîne envoie à la base

La table des salles du labo porte trois lignes : `Atelier`, `Grande salle` et `Bureau`. Le filtre de la route de liste sert à retrouver une salle par son nom ; il est facultatif, et la route rend les trois lignes quand il est absent.

```python
# app/routes/salles.py
from fastapi import APIRouter, Depends
from sqlmodel import Session, text

from app.db import get_session

router = APIRouter()


@router.get("/salles")
def lister_salles(q: str = "", session: Session = Depends(get_session)):
    """Liste les salles dont le nom contient q."""
    requete = f"SELECT id, nom, capacite FROM salle WHERE nom LIKE '%{q}%'"
    lignes = session.execute(text(requete)).mappings().all()
    return list(lignes)
```

La route rend les salles attendues tant que le filtre reste un nom. La valeur est pourtant concaténée dans le texte SQL, et le moteur reçoit une seule chaîne, sans savoir laquelle de ses parties venait d'un appelant. Un filtre qui referme la chaîne et ajoute une condition toujours vraie ramène toutes les lignes de la table, quel que soit le nom cherché. La chaîne construite, pour ce filtre, est celle-ci.

```sql
SELECT id, nom, capacite FROM salle WHERE nom LIKE '%x%' OR '1'='1' -- %'
```

La seconde condition est vraie pour chaque ligne, et le commentaire de fin avale le reste du gabarit, guillemet fermant compris : le filtre ne filtre plus. Sans le commentaire, la version concaténée rendrait zéro ligne, parce que le fragment résiduel `1%` rendrait la comparaison fausse. C'est le genre de détail qui fait qu'une démonstration d'injection se vérifie en l'exécutant, jamais en la relisant. Ce qui rend la démonstration possible est le laboratoire local, avec sa table de trois salles : le chapitre s'arrête là et ne fournit aucune charge utile réutilisable ailleurs, parce que le mécanisme suffit à comprendre le défaut et que le reste est de l'outillage.

Ce qui rend le défaut durable est qu'il ne se voit pas. La route fonctionne, les tests écrits sur des noms ordinaires passent, et la relecture voit une ligne courte qui ressemble à un gabarit de message. Le développeur a résolu un problème réel, celui d'insérer une valeur dans un texte, et la solution qu'il a trouvée est exactement celle qu'il emploie partout ailleurs pour composer des chaînes. C'est pourquoi un correctif se choisit à la lecture de la requête envoyée, pas du code qui la prépare.

La trace qui prouve le défaut n'est pas l'écran, c'est la requête telle que le pilote l'a reçue. C'est le seul endroit où l'on voit la valeur devenue syntaxe, et c'est pourquoi le journal des requêtes s'active en développement.

Une conséquence utile pour la suite : les deux versions rendent la même forme de réponse. La liste des salles est identique, champ pour champ, que le filtre soit concaténé ou lié. C'est ce qui rend le correctif possible sans toucher au contrat, et c'est aussi ce qui rend le défaut invisible à un test qui ne vérifie que la forme.

Le laboratoire emploie volontairement la requête écrite à la main plutôt qu'un modèle, et ce choix est pédagogique : la chaîne fautive doit être lisible dans le corps de la route, à l'endroit où on la corrige, et non cachée dans une couche que personne ne relit.

### B. Pourquoi échapper les guillemets ne suffit pas

Le premier réflexe est de doubler le guillemet apostrophe avant l'assemblage. Ce geste traite un cas et laisse les autres ouverts.

1. Une valeur numérique collée sans guillemets n'a aucun guillemet à doubler : dans `WHERE capacite > {nombre}`, la valeur n'a jamais été dans une chaîne.
2. Doubler l'apostrophe ne protège pas un identifiant. Un nom de colonne ou un ordre de tri n'accepte pas de paramètre lié : c'est un fragment de syntaxe par nature.
3. Le jeu de caractères et le mode d'échappement changent le résultat. Une séquence d'échappement en fin de valeur peut annuler le guillemet ajouté, selon le moteur et la configuration de la connexion.
4. Le commentaire SQL neutralise la fin d'une requête. Une protection qui ne porte que sur le début de la chaîne est contournée sans forcer le guillemet.
5. L'opérateur `LIKE` a ses propres caractères spéciaux, le pour cent et le souligné. Ce n'est pas une injection, mais le filtre ne veut plus dire ce qu'il annonce.

Une fonction d'échappement écrite à la main est un composant de sécurité rédigé par une personne qui n'a pas la charge de le maintenir, et qui sera recopiée dans trois autres fichiers. La bonne réponse n'est pas de mieux échapper : c'est de ne pas assembler.

Échapper, d'ailleurs, ne veut pas dire la même chose selon la couche. Ce qui neutralise un guillemet en SQL n'a aucun sens dans une ligne de commande, où le problème est le séparateur de commandes ; ce qui convient au shell ne dit rien d'un chemin de fichier, où le problème est la remontée de répertoire. Un projet qui choisit l'échappement manuel doit donc entretenir trois ou quatre routines distinctes, chacune dans la grammaire d'une couche qu'il ne connaît pas, et c'est le genre de dette qui se paie au premier changement de moteur.

Un cadre applicatif ne change rien à ce constat. FastAPI valide une entrée, Pydantic la convertit, et ni l'un ni l'autre n'échappe quoi que ce soit avant l'assemblage : ils décrivent la forme de la valeur, ils ne la protègent pas de la couche qui la recevra. C'est pourquoi la protection se trouve dans la construction de la requête, et nulle part ailleurs dans la chaîne de traitement.

Le réflexe utile est donc plus simple que le catalogue des échappements : quand une valeur doit entrer dans un texte interprété, on ne cherche pas comment la neutraliser, on la sort du texte.

> ⚠️ Une expression régulière n'est pas un échappement. Un motif qui n'accepte que des lettres et des espaces refuse un nom légitime comme `Salle de l'atelier`, donc quelqu'un l'élargit, et c'est dans cet élargissement que le guillemet revient. Une validation qui rejette des données valides se fait désactiver ; une validation qui n'impose que des bornes se maintient.

<a id="04-iii-la-requête-paramétrée"></a>

## III. La requête paramétrée

Le même besoin, écrit de la seule façon qui sépare les deux natures. Le texte SQL part d'un côté, les valeurs de l'autre, et le moteur ne voit jamais les secondes avant d'avoir analysé le premier.

### A. Un paramètre, pas un fragment

La couche qui parle à la base dispose de deux canaux. Elle envoie d'abord le texte de la requête, avec des marqueurs à la place des valeurs. Le moteur analyse ce texte et construit son plan d'exécution. Les valeurs sont liées ensuite, une par une, à leurs marqueurs. Au moment où le moteur décide de la syntaxe, il n'a encore rien lu de l'appelant : une valeur ne peut donc pas devenir de la syntaxe, puisqu'elle arrive après la décision.

```python
    requete = text("SELECT id, nom, capacite FROM salle WHERE nom LIKE :motif")
    lignes = session.execute(requete, {"motif": f"%{q}%"}).mappings().all()
    return list(lignes)
```

Le `:motif` est un marqueur, pas une concaténation. Le pour cent qui entoure le filtre appartient à la valeur liée, pas au texte SQL : il est donc traité comme une donnée, ce qui est son seul statut possible. La valeur reste une chaîne du début à la fin ; le moteur la compare, il ne la lit pas.

La forme du marqueur dépend du pilote. SQLite accepte le marqueur nommé employé ici et le marqueur positionnel, que la bibliothèque standard emploie volontiers ; un projet peut donc voir les deux écritures dans le même fichier. Ce qui ne change pas est le principe : un marqueur par valeur, et les valeurs fournies à part, nommées par leur clé ou ordonnées comme les marqueurs.

Un marqueur règle la syntaxe, il ne règle pas le sens du filtre. Un appelant qui place un pour cent dans sa recherche élargit sa propre recherche, ce qui n'est pas une injection mais reste une surprise pour qui lit le contrat. Quand le besoin est de chercher une chaîne littérale, y compris ses caractères spéciaux, le filtre se décrit jusqu'au bout : caractère d'échappement déclaré dans la requête, valeur préparée en conséquence. La différence avec la section II est que ce réglage porte sur une valeur déjà liée, donc sans effet sur la structure de la requête.

| Forme | Ce qui est envoyé à la base | Ce qu'une valeur peut y devenir |
| --- | --- | --- |
| Chaîne assemblée | un seul texte, valeurs comprises | de la syntaxe |
| Marqueur lié | le texte, puis les valeurs, séparément | une valeur comparée |
| Modèle et `select` | une requête construite par la couche objet | une valeur comparée |

La troisième ligne mérite une réserve. Un modèle et un `select` ne protègent que la requête qu'ils produisent : ils ne disent rien du tri, du filtre ou de la colonne qui viendraient de l'appelant, et rien de ce qui est écrit ensuite à la main.

Ce que le pilote ne fait pas, en revanche, doit être dit clairement : il ne valide pas la valeur. Il l'envoie telle quelle, et c'est très bien ainsi, puisque son travail est de transmettre et non de juger. Une valeur absurde liée proprement reste absurde, et c'est la section V qui s'en occupe.

### B. Ce que SQLModel fait, et ce qu'il laisse faire

Un modèle SQLModel et un `select` produisent la même séparation sans qu'on écrive de SQL : les valeurs passent par les paramètres du constructeur de requête, jamais par une chaîne.

```python
from sqlmodel import select


def lister_salles(q: str = "", session: Session = Depends(get_session)):
    statement = select(Salle)
    if q:
        statement = statement.where(Salle.nom.contains(q))
    return session.exec(statement).all()
```

`contains` produit un `LIKE` avec un paramètre lié, pas une chaîne assemblée. La protection tient donc à la façon dont la requête est construite, pas à la présence d'un ORM : la fonction `text()` de la section II est aussi du SQLModel, et elle ramène exactement le même problème dès qu'une valeur entre dans sa chaîne.

Trois gestes réintroduisent l'assemblage dans un projet qui utilise un ORM. Le premier est une chaîne de format dans `text()`. Le deuxième est un tri dont la colonne vient de l'appelant, comme `ORDER BY {colonne}`, qui n'a pas de paramètre lié possible. Le troisième est un filtre `in_()` nourri d'une liste déjà mise en texte à la main. Pour les deux premiers, la réponse est une liste fermée de colonnes autorisées, comparée avant construction ; pour le troisième, la liste de valeurs se lie normalement.

La relecture, elle, se fait sur la requête produite et non sur le code Python. Un appel qui n'emploie que des modèles et des opérateurs de colonne ne peut pas concaténer de valeur ; un appel qui contient `text()`, une chaîne de format ou une concaténation se relit ligne par ligne, en se demandant ce qui, dans cette chaîne, vient de l'appelant. C'est un contrôle court, et c'est celui qu'on peut exiger d'une relecture de code sans exécuter l'application.

<a id="04-iv-linjection-hors-de-la-base"></a>

## IV. L'injection hors de la base

Le défaut n'est pas propre au SQL. Toute couche qui interprète un texte le reproduit, et deux cas se rencontrent assez souvent pour être reconnus à la lecture : la commande système et le chemin de fichier.

### A. subprocess avec une chaîne assemblée

```python
import subprocess


def compter_lignes(nom_fichier: str) -> str:
    """Compte les lignes d'un fichier de notes du labo."""
    resultat = subprocess.run(
        f"wc -l notes/{nom_fichier}",
        shell=True,
        capture_output=True,
        text=True,
    )
    return resultat.stdout
```

Avec `shell=True`, la chaîne est confiée à un shell, qui applique sa grammaire. Un point-virgule dans la valeur fait exécuter une seconde commande, et le programme appelé n'y est pour rien : il n'a jamais vu la chaîne d'origine. Le correctif ne consiste pas à filtrer le point-virgule, il consiste à ne pas passer par un shell.

Les portes d'entrée sont peu nombreuses et se reconnaissent vite : `os.system`, `os.popen`, et `subprocess` avec `shell=True`. Les trois reviennent à écrire une ligne de commande dans une chaîne, puis à la confier à un interpréteur. Une bibliothèque qui reçoit une commande sous forme de chaîne, quel que soit son nom, fait la même chose ; une bibliothèque qui reçoit une liste d'arguments ne la fait pas.

Ces trois motifs se cherchent donc dans un dépôt comme on cherche une aiguille par son métal : une recherche textuelle, un contrôle de revue, et le tour est joué pour cette couche. Ce qui ne se cherche pas de la même façon, c'est la chaîne assemblée puis passée à un programme qui l'interprète lui-même : là, le motif est propre au programme, et seule la lecture de l'appel le montre. C'est la raison pour laquelle une liste d'appels externes courte et commentée vaut mieux qu'une vingtaine d'appels dispersés.

```python
def compter_lignes(nom_fichier: str) -> str:
    resultat = subprocess.run(
        ["wc", "-l", f"notes/{nom_fichier}"],
        shell=False,  # valeur par défaut, écrite ici pour qu'une relecture la voie
        capture_output=True,
        text=True,
    )
    return resultat.stdout
```

La liste ferme l'interprétation : chaque élément reste un argument, et une valeur qui contient un point-virgule devient un nom de fichier invalide plutôt qu'une commande. Elle laisse deux choses ouvertes. Un argument qui commence par un trait d'union est lu comme une option par le programme appelé, et seul le séparateur `--` l'arrête, quand ce programme le comprend. Et la liste ne dit rien de ce que l'argument désigne : c'est l'objet de la section suivante.

Il reste un cas que ni la liste ni `shell=False` ne traitent, et il faut le connaître pour ne pas croire la question close. Certains programmes ne prennent pas des arguments, mais une expression : un filtre, une requête, un motif. La valeur redevient alors un petit langage pour ce programme, exactement comme une valeur redevient du SQL dans une chaîne. La réponse est la même qu'ailleurs : quand l'outil accepte une entrée structurée, on lui passe la structure, et quand il n'accepte qu'une expression, il faut choisir un outil qui accepte autre chose.

La meilleure ligne de commande est souvent celle qu'on n'écrit pas. Une archive se fabrique avec la bibliothèque d'archives du langage, un fichier se copie avec la bibliothèque de fichiers, un listing se lit avec la bibliothèque de chemins. Chacune de ces bibliothèques reçoit des objets et des arguments, jamais une ligne de commande, et la question de l'injection de commande disparaît avec le shell. Garder un appel externe se justifie quand l'outil fait un travail que le langage ne fait pas ; il ne se justifie pas pour éviter d'écrire dix lignes.

### B. Le chemin et le nom de fichier

```python
from pathlib import Path

BASE = Path("notes")


def lire_note(nom: str) -> str:
    """Rend le contenu d'une note du labo, par son nom."""
    return (BASE / nom).read_text(encoding="utf-8")
```

Un nom qui remonte l'arborescence sort du dossier sans que rien ne le refuse. L'opérateur de jointure ne vérifie pas que le résultat reste sous `BASE`, et le système de fichiers obéit : il ne connaît pas la notion de dossier prévu. Un nom absolu fait de même, puisqu'il remplace la base au lieu de s'y ajouter. Le correctif résout le chemin, puis compare.

```python
from fastapi import HTTPException


def lire_note(nom: str) -> str:
    racine = BASE.resolve()
    chemin = (racine / nom).resolve()
    if not chemin.is_relative_to(racine):
        raise HTTPException(status_code=404, detail="note inconnue")
    return chemin.read_text(encoding="utf-8")
```

`resolve()` supprime les remontées et rend le chemin réel, liens symboliques compris ; `is_relative_to` compare alors deux chemins absolus. Comparer les chaînes avant résolution ne vaut rien : un préfixe textuel se contourne par un chemin absolu, par un encodage différent, ou par une remontée qui ne disparaît qu'à la résolution. Le même raisonnement vaut pour un nom de fichier renvoyé dans un en-tête de réponse, où un retour à la ligne suffit à ajouter un en-tête : la couche qui reçoit le texte est alors le client, et la résolution de chemin n'y change rien. Le remède y est le refus des caractères de contrôle, appliqué à ce qui part, pas à ce qui arrive.

Une liste de noms autorisés rend le même service quand le besoin est fermé, et elle est plus facile à justifier. Si les notes sont nommées par un identifiant, alors le contrat n'a pas à accepter un chemin : il accepte un identifiant, la route le résout dans son propre répertoire, et le nom de fichier n'est plus jamais une entrée libre. La règle générale qui couvre les deux cas est celle de la section I : ne pas faire porter par une valeur ce qui appartient à la structure.

Un dernier point, qui explique pourquoi le contrôle se fait sur le chemin résolu et jamais sur la chaîne reçue. Un segment de chemin arrive encodé par le cadre applicatif, qui le décode avant de le transmettre ; contrôler la chaîne brute revient donc à comparer autre chose que ce que le système de fichiers recevra. La résolution déplace le contrôle du texte vers l'objet qui sera réellement ouvert, et c'est le seul endroit où la comparaison veut dire quelque chose.

La résolution règle aussi le cas du lien symbolique, qu'une comparaison de chaînes ne voit pas. Un lien posé dans le répertoire autorisé, et pointant ailleurs, porte un nom parfaitement conforme et désigne un autre fichier ; `resolve()` le suit, puis la comparaison refuse. C'est la raison de principe : on ne contrôle pas ce qu'un appelant a écrit, on contrôle ce que le système va ouvrir.

<a id="04-v-valider-puis-prouver"></a>

## V. Valider, puis prouver

Une fois la requête paramétrée, la tentation est de considérer l'affaire close. Elle l'est pour la syntaxe, pas pour la valeur : une longueur démesurée, un type inattendu, un jeu de caractères exotique restent des entrées que les couches suivantes devront traiter.

### A. La validation réduit la surface, elle ne corrige pas

Le contrat d'entrée est le premier endroit où une valeur est décrite. Pydantic y place le type, les bornes et les listes fermées.

```python
from typing import Literal

from pydantic import BaseModel, Field


class FiltreSalle(BaseModel):
    q: str = Field(default="", max_length=80)
    tri: Literal["nom", "capacite"] = "nom"
```

Le modèle ne se contente pas de décrire le champ : il décide de ce qui est accepté. Un champ du corps qui n'y figure pas est ignoré par défaut, ce qui suffit rarement, et refusé dès que le modèle interdit les champs supplémentaires. Placer ce contrat sur le corps, la chaîne de requête et le chemin, plutôt que dans le corps de la fonction, a un effet de bord utile : la validation apparaît dans la documentation produite par l'application, et le refus devient un comportement du contrat au lieu d'un cas particulier.

Ce que ce contrat apporte est réel. Une valeur hors contrat est refusée avant d'atteindre la base, avec une réponse unique. Un type déclaré empêche qu'un entier arrive là où une chaîne est attendue. Une liste fermée interdit une colonne de tri inventée, ce qui ferme le fragment que la section III laissait sans paramètre lié. Une borne de longueur évite qu'un filtre de dix mille caractères parte en requête.

Ce qu'il ne fait pas compte autant. Il ne rend pas le paramétrage inutile, parce qu'un nom légitime peut contenir une apostrophe, et c'est exactement cette valeur qu'un assemblage casse. Il ne dit rien de la sémantique : une capacité de zéro est valide au sens du type et absurde pour une salle. Il ne couvre que ce qui est déclaré, et un champ ajouté au corps sans passer par le modèle lui échappe. Et il ne compte pas quand il est exécuté dans le client, puisque celui qui décide de l'envoyer est aussi celui qui peut le désactiver.

L'ordre des trois contrôles est stable d'une route à l'autre. Le contrat refuse ce qui n'a pas la bonne forme, avant toute lecture. La couche métier refuse ce qui n'a pas de sens, avec le code d'erreur du domaine. La requête lie ce qui reste, et c'est la seule des trois qui protège contre l'injection, parce que c'est la seule qui sépare la donnée de la syntaxe. Un projet qui inverse les deux premiers produit des messages d'erreur qui parlent de types là où il faudrait parler de réservation.

Un exemple suffit à voir la limite de la validation seule. Une borne de quatre-vingts caractères sur un filtre de nom n'empêche pas une valeur de quatre-vingts caractères de refermer une chaîne SQL et d'ajouter une condition : elle est dans les bornes, elle est du bon type, et elle est dangereuse. La validation a fait son travail, qui est de borner ; elle n'a pas fait celui du paramétrage, qui est de séparer.

> 💡 Les deux, jamais l'un à la place de l'autre. La validation choisit ce qui entre ; le paramétrage garantit qu'une fois entré, cela reste une donnée. Un correctif qui ne garde qu'un des deux laisse ouverte la porte qu'il a négligée.

### B. Le test de non-régression

Un correctif sans test se défait au premier remaniement. Le test utile n'est pas celui qui vérifie que la route répond, c'est celui qui échoue sur l'ancienne version et passe sur la nouvelle.

```python
# tests/test_recherche_salles.py
FILTRE_PIEGE = "x%' OR '1'='1' -- "


def test_filtre_piege_ne_rend_aucune_salle(client, trois_salles):
    reponse = client.get("/salles", params={"q": FILTRE_PIEGE})
    assert reponse.status_code == 200
    assert reponse.json() == []


def test_recherche_rend_les_champs_du_contrat(client, trois_salles):
    reponse = client.get("/salles", params={"q": "Atelier"})
    assert set(reponse.json()[0]) == {"id", "nom", "capacite"}
```

Avec trois salles en base, la version concaténée rend trois lignes et le premier test échoue : le rapport affiche, à gauche du `==`, la liste des trois salles rendues, et à droite la liste vide attendue. La version paramétrée rend une liste vide, puisque aucune salle ne porte ce nom. Le compte est la preuve : le code de statut vaut 200 dans les deux cas, et une assertion sur le statut n'aurait rien distingué. Le second test tient l'autre moitié de la promesse, celle qu'un correctif ne casse pas le contrat de réponse en chemin.

Un tel test ne prouve pas que l'application est exempte d'injection. Il prouve qu'un filtre précis, sur une route précise, ne se comporte plus comme avant. Trois conséquences pratiques. Le test se lance avant le correctif, et on le voit rouge : un test qu'on n'a jamais vu échouer ne mesure peut-être rien. Il porte sur la valeur qui déborde, pas sur un caractère interdit, parce qu'un filtre par caractère se contente du premier contournement venu. Et il se répète pour chaque endroit où une valeur entre dans un texte, ce qui est la liste des routes qui assemblent quelque chose.

Le nom du test dit la propriété, pas la technique : ce qui est affirmé est qu'un filtre qui déborde ne rend rien, et non qu'une requête paramétrée est employée. Un test nommé d'après l'implémentation oblige à le réécrire le jour où l'implémentation change, alors que la propriété, elle, ne change pas.

Les deux tests s'appuient sur les mêmes éléments que le reste de la suite : le client de test de l'application et une base en mémoire, garnie de trois salles avant chaque test. Rien n'est propre à ce chapitre, et c'est le signe que le contrôle est à sa place : il tient dans la suite ordinaire, il se lance avec elle, et il ne demande aucun outillage de sécurité.

<a id="04-exercices"></a>

## Exercices

### Exercice 7 - Réécrire la recherche

La route qui liste les réservations d'une salle accepte deux filtres et un ordre de tri. Le tri est pris dans la chaîne de requête, sans contrôle. Le contrat de réponse est celui du socle : chaque réservation est rendue avec ses six champs, `id`, `salle_id`, `debut`, `fin`, `demandeur` et `effectif`, triées par `debut` quand aucun tri n'est demandé.

```python
# app/routes/reservations.py
@router.get("/salles/{salle_id}/reservations")
def reservations_de_la_salle(
    salle_id: int,
    demandeur: str = "",
    tri: str = "debut",
    session: Session = Depends(get_session),
):
    """Liste les réservations d'une salle, filtrées par demandeur."""
    conditions = [f"salle_id = {salle_id}"]
    if demandeur:
        conditions.append(f"demandeur = '{demandeur}'")
    requete = (
        "SELECT id, salle_id, debut, fin, demandeur, effectif "
        f"FROM reservation WHERE {' AND '.join(conditions)} ORDER BY {tri}"
    )
    lignes = session.execute(text(requete)).mappings().all()
    return list(lignes)
```

1. réécrivez la fonction avec des paramètres liés, sans changer le contrat de réponse : mêmes champs, même ordre par défaut, mêmes filtres facultatifs ;
2. dites ce qui, dans cette fonction, ne peut pas devenir un paramètre lié, et comment le fermer ;
3. montrez par une valeur de filtre que la version d'origine rend les réservations de toutes les salles, et dites ce que la version corrigée rend pour le même appel.

<details>
<summary>Corrigé - Exercice 7</summary>

**1. La fonction réécrite.**

```python
TRI_AUTORISE = {"debut": "debut", "fin": "fin", "demandeur": "demandeur"}


@router.get("/salles/{salle_id}/reservations")
def reservations_de_la_salle(
    salle_id: int,
    demandeur: str = "",
    tri: str = "debut",
    session: Session = Depends(get_session),
):
    """Liste les réservations d'une salle, filtrées par demandeur."""
    colonne = TRI_AUTORISE.get(tri)
    if colonne is None:
        raise HTTPException(status_code=422, detail="tri non autorisé")
    requete = text(
        "SELECT id, salle_id, debut, fin, demandeur, effectif "
        "FROM reservation WHERE salle_id = :salle_id "
        "AND (:demandeur = '' OR demandeur = :demandeur) "
        f"ORDER BY {colonne}"
    )
    lignes = session.execute(
        requete, {"salle_id": salle_id, "demandeur": demandeur}
    ).mappings().all()
    return list(lignes)
```

Le contrat est tenu : mêmes champs, même tri par défaut sur `debut`, et les deux filtres restent facultatifs. Le `salle_id` du chemin n'a pas besoin d'être lié contre une injection : le type `int` le refuse avant d'entrer dans la fonction, et c'est un cas où la validation suffit, parce qu'elle porte sur une valeur qui ne peut pas être autre chose qu'un nombre.

**2. Ce qui ne peut pas être un paramètre.** La colonne de tri. Un nom de colonne est un fragment de syntaxe : le pilote ne peut pas le lier sans en faire une chaîne, et une chaîne à cet endroit ne trie rien. La réponse est un dictionnaire fermé, consulté avant la construction de la requête, avec un refus explicite pour une clé absente. Une liste de colonnes vérifiée par `if colonne in (...)` rend le même service ; une expression régulière sur le nom reçu rend le même service moins lisiblement, et vieillit mal quand une colonne est renommée.

**3. La valeur qui déborde.** Un `demandeur` valant `x' OR '1'='1` produit la condition `demandeur = 'x' OR '1'='1'`, vraie pour chaque ligne : la version d'origine rend donc les réservations de toutes les salles, alors que l'appel désignait une seule salle. La version corrigée lie la valeur entière, la compare comme une chaîne, et rend une liste vide, puisqu'aucun demandeur ne s'appelle ainsi.

</details>

### Exercice 8 - Une commande, quatre variantes

Quatre appels système cohabitent dans un script d'export du labo. Aucun n'est commenté, et tous produisent le même fichier.

```python
import os
import subprocess

dossier = "notes"

# 1
os.system(f"tar -czf exports/{dossier}.tgz {dossier}")

# 2
subprocess.run(f"tar -czf exports/{dossier}.tgz {dossier}", shell=True)

# 3
subprocess.run(["tar", "-czf", f"exports/{dossier}.tgz", dossier])

# 4
subprocess.run("du -sh notes", shell=True)
```

1. dites lesquels sont injectables, et par quel mécanisme ;
2. réécrivez ceux qui le sont, en gardant le même effet ;
3. dites lequel des quatre n'est pas injectable mais doit changer quand même, et pour quelle raison ;
4. pour un appel réécrit en liste, dites ce qui reste à vérifier et qui ne relève plus de l'injection de commande.

<details>
<summary>Corrigé - Exercice 8</summary>

**1. Les deux premiers.** `os.system` confie toujours sa chaîne à un shell, et l'appel 1 y concatène `dossier` : un point-virgule dans cette valeur fait exécuter une seconde commande. L'appel 2 fait la même chose explicitement, par `shell=True`, alors que `subprocess.run` accepte une liste et n'en a pas besoin. Les appels 3 et 4 ne sont pas injectables par cette voie : l'appel 3 ne passe par aucun shell, et l'appel 4 ne contient aucune valeur variable.

**2. Les deux réécritures.**

```python
import subprocess

dossier = "notes"

subprocess.run(["tar", "-czf", f"exports/{dossier}.tgz", dossier], check=True)
```

Un seul appel suffit pour les deux, puisque l'appel 1 et l'appel 2 faisaient la même chose de deux façons. `check=True` n'a rien à voir avec la sécurité : il fait échouer le script quand l'archive n'est pas produite, ce qu'aucun des quatre appels d'origine ne faisait.

**3. L'appel 4.** Il n'est pas injectable, faute de valeur variable, mais il paie un shell pour lancer une commande qui n'utilise ni tube ni redirection ni caractère de remplacement. `subprocess.run(["du", "-sh", "notes"], check=True)` fait le même travail sans interpréteur intermédiaire. Le motif à retenir n'est pas "filtrer les valeurs" mais "ne pas ouvrir un shell dont on n'a pas besoin" : c'est la même règle que la requête paramétrée, appliquée à une autre couche.

**4. Ce qui reste à vérifier.** Ce que l'argument désigne. Un `dossier` valant une remontée d'arborescence ou un chemin absolu fait archiver tout autre chose que le dossier prévu, sans qu'aucune commande supplémentaire ne s'exécute : la liste a fermé l'injection de commande, pas l'injection de chemin. La vérification est celle de la section IV.B, résolution puis comparaison avec la racine.

</details>

---

[← Chapitre précédent](03-controle-acces.md) · [Sommaire](Readme.md) · [Chapitre suivant →](05-conception-et-flux-metier.md)
