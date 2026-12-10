[← Chapitre précédent](07-configuration-supply-chain-integrite.md) · [Sommaire](Readme.md) · [Chapitre suivant →](09-risques-api.md)

# 08 - Défaillances cryptographiques

## Objectifs

Le chapitre précédent a regardé le projet autour du code : le mode debug, les en-têtes, les
dépendances, les artefacts. Reste ce que l'application fait de la donnée elle-même, quand elle
la transporte, quand elle la range et quand elle la compare. Un mauvais usage cryptographique
ne lève aucune erreur : il rend une garantie que personne n'a vérifiée, et le programme
continue de répondre.

À l'issue de ce chapitre, vous serez capable de :

- distinguer chiffrer, hacher, encoder et signer, et nommer la garantie de chacun ;
- dire ce que TLS (Transport Layer Security) couvre et ce qu'il laisse en clair ;
- reconnaître quatre mauvais usages sans en inventer un cinquième ;
- choisir une bibliothèque éprouvée plutôt que d'assembler un algorithme ;
- reconnaître le moment où la décision revient à un spécialiste.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. Ce qui doit être protégé](#08-i-ce-qui-doit-être-protégé)
- [II. Quatre verbes, quatre garanties](#08-ii-quatre-verbes-quatre-garanties)
- [III. TLS et les données au repos](#08-iii-tls-et-les-données-au-repos)
- [IV. Les mauvais usages qui se rencontrent](#08-iv-les-mauvais-usages-qui-se-rencontrent)
- [Exercices](#08-exercices)

<a id="08-i-ce-qui-doit-être-protégé"></a>

## I. Ce qui doit être protégé

La question d'une défaillance cryptographique n'est jamais "quel algorithme", elle est d'abord
"quelle donnée". Une donnée sans valeur ne se chiffre pas, et une donnée qu'on ne sait pas
nommer se protège au hasard.

### A. En transit, au repos, en mémoire

Trois états, trois menaces, trois réponses qui ne se remplacent pas.

En transit, la donnée traverse un réseau qui n'appartient à personne : une borne, un opérateur,
le mandataire d'une entreprise. La menace est l'interception sur le chemin, et la réponse est
un canal chiffré entre le client et le serveur.

Au repos, la donnée dort sur un disque : le fichier de la base, la sauvegarde, le journal
d'audit. La menace est celle qui obtient le fichier sans passer par l'application, et la
réponse est soit de ne pas garder la donnée, soit de la chiffrer avec une clé qui ne dort pas
au même endroit.

En mémoire, la donnée est vivante le temps d'une requête : variable, clé, tampon, corps de
réponse. C'est le troisième état qui coûte le plus cher, parce qu'aucune bibliothèque ne le
règle. Il fuit par un vidage mémoire, une image de conteneur, une page de débogage ou une
ligne de journal écrite par distraction. On le borne par des règles de développement, pas par
un réglage.

Ce troisième état est aussi celui qu'on oublie de traiter, parce qu'il ne figure dans aucun
schéma d'architecture. Une ligne de journal qui recopie le corps d'une requête pour déboguer
déplace une donnée du disque vers un fichier que personne ne protège, et un vidage mémoire sur
incident la déplace vers un fichier de même nature. La règle qui tient est courte : ce qui n'a
pas besoin d'être écrit ne s'écrit pas.

| État | Où la donnée se trouve | La menace | La réponse |
| --- | --- | --- | --- |
| En transit | sur le réseau, entre deux machines | l'interception sur le chemin | un canal chiffré, avec un serveur authentifié |
| Au repos | un disque, une sauvegarde, un journal | qui obtient le fichier sans passer par l'application | ne pas garder, ou chiffrer avec une clé rangée ailleurs |
| En mémoire | dans le processus, le temps d'une requête | un vidage, une image, une page de débogage, une ligne de journal | des règles de développement, aucune bibliothèque |

Sur l'API de réservation du parcours, cette classification se fait en trois lignes. La
réservation en transit, c'est le corps JSON de `POST /reservations`. Le même objet au repos,
c'est sa ligne dans le fichier SQLite. En mémoire, c'est ce que le gestionnaire de route
manipule le temps de répondre, plus la clé qui aurait servi à chiffrer le fichier. Le champ
`demandeur` est le seul qui mérite une discussion, parce qu'il désigne une personne.

Un mot de passe n'appartient à aucun des trois états : il ne se stocke pas, il se vérifie. Ce
que la base garde est une empreinte, calculée de façon qu'on ne puisse pas revenir au mot de
passe, même en connaissant la fonction employée.

### B. Ce que la catégorie ne demande pas

A04 Cryptographic Failures, dans l'édition 2025 du Top 10 de l'OWASP (Open Worldwide
Application Security Project), ne demande pas de tout chiffrer. La page du référentiel est
<https://owasp.org/Top10/2025/>. Chiffrer suppose une clé, une clé suppose un endroit pour la
garder, et une clé rangée à côté de la donnée qu'elle protège n'achète rien : elle ajoute une
étape à celle qui détient déjà le disque.

La catégorie ne demande pas non plus d'écrire un algorithme. Elle demande de nommer les
données qui méritent une protection, d'employer pour cela un mécanisme éprouvé, et de pouvoir
dire où vit la clé, qui la lit et quand elle change.

Éprouvé veut dire éprouvé à une date. MD5 et SHA-1 (Secure Hash Algorithm, version 1) ont été
des choix raisonnables avant d'être cassés, et l'usage de DES (Data Encryption Standard) puis
de Triple DES a été retiré des recommandations avant de disparaître des bibliothèques
sérieuses. Une bibliothèque qui expose encore un de ces algorithmes ne le recommande pas :
elle refuse de casser le code qui s'en sert. La conséquence pratique n'est pas de suivre la
mode, c'est de dater la décision, parce qu'un algorithme choisi sans date est un algorithme
qu'on ne reverra jamais.

La proportion compte aussi. Sur l'API du parcours, un fichier SQLite protégé par les droits du
système de fichiers, une API liée à `127.0.0.1` et aucun compte réel : il n'y a rien à chiffrer
au repos, et prétendre le contraire produirait un mécanisme de plus à maintenir sans menace en
face. Ce qui reste à traiter, c'est le mot de passe et le canal, le jour où le service quitte
la machine.

Le référentiel des API ne porte aucune catégorie cryptographique : les dix intitulés de l'API
Security Top 10 2023 (<https://owasp.org/API-Security/editions/2023/en/0x11-t10/>) traitent
d'autorisation, d'authentification, de consommation, de configuration et d'inventaire, jamais
du chiffrement. Un défaut cryptographique constaté sur une API se lit donc dans A04, quel que
soit le référentiel ouvert à côté.

Un piège de millésime mérite d'être signalé, parce qu'il se rencontre dans du code. Dans
l'édition 2025, A02 est Security Misconfiguration et A04 est Cryptographic Failures. Un
commentaire laissé en 2021 sous la forme `# A02 : chiffrement` ne désigne donc plus la même
famille de défauts, et une revue qui se fie au code sans relire l'intitulé se trompe de
catégorie. Le code d'une catégorie ne vaut que pour son édition.

<a id="08-ii-quatre-verbes-quatre-garanties"></a>

## II. Quatre verbes, quatre garanties

"C'est chiffré" recouvre quatre opérations que la conversation courante confond, et qui ne
rendent pas le même service. Le tableau qui suit est celui qu'on garde sous la main devant une
ligne de code, parce qu'il répond en une lecture à la question que la ligne soulève.

### A. Encoder, chiffrer, hacher, signer

| Verbe | Ce qu'il produit | Ce qu'il garantit | Ce qu'il ne garantit pas |
| --- | --- | --- | --- |
| Encoder | une autre écriture des mêmes octets | rien | rien : qui reçoit la chaîne la décode |
| Chiffrer | une donnée illisible sans la clé | la confidentialité, tant que la clé reste secrète | l'origine, et l'intégrité si le mode ne l'authentifie pas |
| Hacher | une empreinte de taille fixe | qu'on ne remonte pas à l'entrée, et que deux entrées différentes diffèrent | la solidité de l'entrée : une entrée devinable se retrouve par essais |
| Signer | une valeur calculée avec une clé privée | l'origine et l'intégrité, vérifiées par la clé publique | que le contenu soit sans défaut, ni qu'il soit vrai |

Le chiffrement se lit en deux variantes. Symétrique, une seule clé pour chiffrer et
déchiffrer, rapide, employée pour les volumes. Asymétrique, une paire de clés dont l'une est
publique, employée pour échanger une clé symétrique et pour signer.

Hacher ne se déchiffre pas : la seule opération possible consiste à recalculer l'empreinte
d'une valeur candidate et à comparer. C'est ce qui rend le hachage bon pour vérifier sans
garder, et mauvais pour retrouver une valeur perdue. Le même hachage sert d'ailleurs à deux
choses qu'il ne faut pas confondre : constater qu'un fichier téléchargé est intact, et garder
l'empreinte d'un mot de passe. Le premier usage veut de la vitesse, le second veut de la
lenteur, et la fonction qui convient à l'un ne convient pas à l'autre.

Signer ne rend pas un contenu vrai. Une signature prouve qui a signé et que rien n'a bougé
depuis ; elle ne prouve ni que l'auteur avait raison, ni que l'artefact est sans défaut.

Une connexion ordinaire traverse les quatre verbes, ce qui explique la confusion. Le mot de
passe est haché à l'inscription, comparé à la connexion, la réponse est signée ou porte un
jeton signé, le tout passe dans un canal chiffré. Quatre opérations, quatre garanties, et une
seule phrase malheureuse pour les désigner toutes.

Chacune de ces garanties se traduit par une propriété qu'un test peut contredire : un mot de
passe stocké n'est jamais égal à ce qui a été saisi, deux comptes au même mot de passe ne
portent pas la même empreinte, une réponse signée cesse d'être acceptée dès qu'un octet
change. C'est cette propriété, et non le nom de l'algorithme, qu'une revue vérifie.

### B. L'encodage n'est pas une protection

L'encodage le plus rencontré est le Base64, qui range trois octets dans quatre caractères
imprimables pour faire voyager du binaire dans du texte. Il n'a pas de clé, donc il n'a aucun
secret à garder :

```python
>>> base64.b64encode(b"mot-de-passe")
b'bW90LWRlLXBhc3Nl'
```

Le même raisonnement vaut pour l'encodage de pourcentage des adresses, où `%20` remplace une
espace, et pour l'écriture hexadécimale. Un mot de passe rangé en Base64 dans une colonne est
lisible par quiconque lit la colonne ; une revue qui s'arrête au mot "encodé" croit avoir
protégé quelque chose.

Un jeton JWT (JSON Web Token) est signé, pas chiffré. Sa partie utile est du JSON encodé en
Base64, lisible par qui le tient : le lire n'est pas le falsifier, et la signature empêche la
falsification sans rien cacher. Confondre les deux conduit à placer dans un jeton des
informations qu'on n'y mettrait pas à l'écrit.

La confusion coûte dans un seul sens. Prendre un chiffrement pour un encodage fait chercher une
clé là où il n'y en a pas ; prendre un encodage pour un chiffrement fait publier une donnée
qu'on croyait cachée. Le second cas est celui qui produit un incident, et c'est celui qu'on
rencontre : une chaîne illisible ressemble à une chaîne protégée, et personne ne vérifie une
chose qui a l'air de fonctionner.

C'est aussi pour cela qu'un secret ne va pas dans une adresse. L'encodage de pourcentage rend
une chaîne lisible dans un journal, et les journaux d'accès conservent les adresses complètes,
paramètres compris.

<a id="08-iii-tls-et-les-données-au-repos"></a>

## III. TLS et les données au repos

Entre un client et une API, l'essentiel de la protection en transit est déjà là, et on n'écrit
pas une ligne de cryptographie pour en profiter. Ce qui se joue est ailleurs : savoir où le
canal s'arrête, et où la donnée recommence à vivre sans lui.

### A. Ce que TLS protège, et de qui

TLS chiffre le trajet entre le client et le serveur qui termine la connexion, et il authentifie
ce serveur par son certificat. Il protège contre celle ou celui qui écoute le réseau : une
borne, un mandataire, l'opérateur d'un accès.

Il ne protège de rien après ce point. La connexion se termine à un mandataire inverse ou au
serveur applicatif, et ce qui circule derrière circule en clair sur un réseau local. Il ne
protège pas la donnée au repos, puisque le serveur doit bien la lire pour répondre. Il ne
protège pas l'écran de la personne qui consulte, ni la sauvegarde nocturne, ni le journal où
la requête a été écrite.

Une adresse en `http://127.0.0.1` n'a pas besoin de TLS : la boucle locale ne traverse aucun
réseau, et un certificat y serait une cérémonie sans objet. La même API devient `https`
obligatoire dès que le service quitte la machine, et le certificat n'est pas un supplément de
sécurité, c'est la condition pour que le chiffrement ait un sens : sans lui, rien ne dit que
le serveur en face est le bon.

Un certificat se vérifie sur trois points, et les trois échouent séparément : la chaîne remonte
à une autorité de confiance, le nom demandé est celui que le certificat désigne, et la date de
validité couvre le jour de l'appel. Un certificat expiré produit exactement l'erreur d'un
certificat imité, ce qui explique la tentation de couper le contrôle plutôt que de renouveler.

Le défaut qu'on rencontre le plus souvent dans un client HTTP tient en un argument : désactiver
la vérification du certificat pour faire taire une erreur pendant le développement.
`verify=False` dans un appel httpx supprime le seul contrôle qui distingue le bon serveur d'un
serveur imité, et l'interception redevient silencieuse. La correction n'est pas de désactiver
le contrôle, c'est d'installer le certificat qui manque.

Le même piège existe côté serveur, sous une autre forme. Derrière un mandataire inverse,
l'application reçoit une requête en clair et lit un en-tête qui lui annonce le protocole
d'origine. Cet en-tête vient du client, et un client peut écrire ce qu'il veut : une
application qui y croit construit des adresses et des redirections qui ne correspondent pas au
canal réel.

### B. La clé ne vit pas dans le dépôt

Une clé a trois emplacements acceptables : l'environnement du processus, un coffre de secrets
interrogé au démarrage, un fichier hors du dépôt dont les droits sont restreints au compte qui
lance le service. Aucun des trois n'est le dépôt, ni un fichier de configuration versionné, ni
une valeur par défaut écrite dans le code.

La raison n'est pas le dépôt lui-même, c'est sa mémoire. Un fichier supprimé au commit suivant
reste dans le commit précédent, accessible par `git log -p`, par un clone, par un cache
d'intégration continue. Retirer la ligne ne retire pas l'historique, et réécrire l'historique
ne retire rien des copies déjà distribuées.

> ⚠️ Une clé publiée est une clé compromise. La supprimer du fichier ne la révoque pas : seule
> une rotation, côté service qui l'accepte, remet le compte à zéro. Entre l'exposition et la
> rotation, tout ce que la clé protégeait est à considérer comme lisible.

Une rotation se prépare avant d'en avoir besoin : deux clés acceptées en même temps, une date
de retrait écrite, et un chemin de lecture qui sait laquelle a servi. Une clé unique sans
procédure de remplacement se garde jusqu'à l'incident, puis se remplace dans l'urgence, ce qui
est la pire façon de changer une clé.

Le code se contente donc de réclamer la valeur et de refuser de démarrer sans elle. Un `.env`
reste hors du dépôt ; un `.env.example` y reste avec les noms des variables et aucune valeur,
et c'est le seul fichier d'environnement qu'un dépôt porte.

<a id="08-iv-les-mauvais-usages-qui-se-rencontrent"></a>

## IV. Les mauvais usages qui se rencontrent

Quatre motifs couvrent l'essentiel de ce qu'on trouve en revue, et ils se reconnaissent à la
lecture, sans exécuter une ligne.

1. un algorithme écrit à la main, ou un mode d'opération choisi à la main ;
2. une clé écrite en dur ;
3. un sel absent ou constant ;
4. un vecteur d'initialisation réutilisé.

Le premier tient au choix de l'algorithme ; les trois autres tiennent à une valeur qui devait
être unique ou secrète et qui ne l'est pas.

Ces quatre motifs survivent aux revues pour une raison commune : aucun ne produit d'erreur.
Le programme démarre, les tests passent, la donnée revient correctement à qui la demande. Le
défaut ne se voit que si la question posée est "quelle garantie, et où", et non "est-ce que ça
marche" : c'est la seule question qui demande de nommer une propriété au lieu de constater un
résultat.

### A. Algorithme maison, mode choisi à la main

Écrire son propre algorithme est le premier motif. Le défaut n'est presque jamais
l'arithmétique : c'est l'absence de relecture. Un algorithme publié a été attaqué pendant des
années par des gens qui n'avaient aucun intérêt à le trouver solide ; une fonction composée un
mardi après-midi n'a connu qu'un lecteur, celui qui l'a écrite.

Le second motif est plus discret : un algorithme éprouvé, AES (Advanced Encryption Standard)
par exemple, mais un mode d'opération choisi à la main. Le mode ECB (Electronic Codebook)
découpe le message en blocs et chiffre chaque bloc séparément, avec la même clé. Deux blocs
identiques en clair donnent alors deux blocs identiques en chiffré, et sur une colonne qui se
répète, la forme du contenu survit au chiffrement.

```python
# cryptography, mode ECB : les deux blocs identiques ressortent identiques
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

cle = bytes.fromhex("00112233445566778899aabbccddeeff")
bloc = b"ALICE           "  # un bloc de seize octets, un nom de fichier par exemple


def chiffrer_ecb(donnee: bytes) -> bytes:
    """Chiffre en ECB : chaque bloc de seize octets est traité isolément."""
    moteur = Cipher(algorithms.AES(cle), modes.ECB()).encryptor()
    return moteur.update(donnee) + moteur.finalize()


chiffre = chiffrer_ecb(bloc + bloc)
assert chiffre[:16] == chiffre[16:]
```

Rien dans cette ligne n'est une faute de syntaxe, et c'est ce qui rend le motif durable : il ne
casse aucun test, ne lève aucune alerte, et la donnée reste lisible dans sa structure. Le choix
correct se fait dans une bibliothèque qui expose des modes authentifiés, où l'intégrité est
vérifiée en même temps que le déchiffrement, comme AES en mode GCM (Galois/Counter Mode) ou
ChaCha20-Poly1305.

Le mot "authentifié" mérite un arrêt. Un mode qui ne fait que brouiller les octets laisse
passer une modification : quelqu'un qui retourne un bit dans le message chiffré obtient un
message déchiffré différent, sans que rien ne le signale. Un mode authentifié joint au message
une empreinte calculée avec la clé, et le déchiffrement échoue si un octet a bougé. Chiffrer
sans authentifier, c'est protéger la lecture et laisser l'écriture ouverte.

### B. Clé en dur, sel absent, vecteur réutilisé

Les trois défauts de cette section partagent une cause : une valeur qui devait être unique ou
secrète est constante et publique.

La clé en dur arrive par le code, par une fixture de test, par un fichier de configuration
versionné. Elle est souvent accompagnée d'un commentaire qui annonce un changement plus tard,
et ce commentaire est la seule chose qui distingue ce défaut d'une décision assumée.

Le sel, ensuite. Un sel est une valeur tirée au hasard, une par entrée, stockée à côté de
l'empreinte, et qui n'a pas besoin d'être secrète : son rôle est que deux comptes ayant choisi
le même mot de passe ne portent pas la même empreinte. Sans lui, une table précalculée couvre
tous les comptes d'un coup ; constant, il produit exactement le même effet.

Le vecteur d'initialisation ferme la marche. Il sert, dans un mode enchaîné comme CBC (Cipher
Block Chaining), à ce que deux messages chiffrés avec la même clé ne commencent pas par les
mêmes octets ; le fixer une fois pour toutes annule précisément ce qu'il apporte.

```python
# Même clé, même vecteur : les deux messages commencent par les mêmes octets.
a = AES.new(cle, AES.MODE_CBC, iv_fixe).encrypt(message_a)
b = AES.new(cle, AES.MODE_CBC, iv_fixe).encrypt(message_b)
```

Le défaut est plus grave sur un mode authentifié, et c'est le piège de la correction
elle-même. Réutiliser un nonce avec AES-GCM ne révèle pas seulement une égalité de préfixes :
la clé d'authentification se reconstruit à partir de deux messages, et un message forgé passe
ensuite la vérification. Passer à GCM sans changer la façon de tirer le nonce remplace un
défaut de confidentialité par un défaut d'intégrité, ce qui n'est pas un progrès.

Le nom change selon le mode, la règle ne change pas : la valeur qui doit être unique est tirée
à chaque message, transmise avec lui, et jamais rangée dans une constante du module.

> 💡 Une bibliothèque, pas une recette. On ne choisit pas un algorithme dans un chapitre, on
> choisit une bibliothèque maintenue qui en expose un : `bcrypt` ou `argon2-cffi` pour un mot
> de passe, `cryptography` pour le reste. Le paramètre de coût se règle une fois, se mesure
> sur la machine cible, et se documente à côté du code qui l'emploie.

Certaines décisions ne se tranchent pas en revue de code : le format de stockage d'une donnée
chiffrée, la durée de vie et la rotation d'une clé, la migration de données déjà chiffrées, la
compatibilité avec un partenaire. Elles demandent de connaître le volume, la durée de
conservation et le coût d'une indisponibilité, et se confient à quelqu'un dont c'est le métier.
Reconnaître ce moment fait partie de la compétence : un schéma de clés improvisé est plus
difficile à défaire qu'un défaut laissé visible.

<a id="08-exercices"></a>

## Exercices

### Exercice 13 - Classer six extraits

Six extraits viennent d'une revue de l'API de réservation du parcours. Cinq sont du code, le
dernier est une note de conception. Aucun n'est à exécuter.

Pour chacun, donnez une seule classe, `correct`, `à corriger` ou `à confier à un spécialiste`,
et la raison en une phrase. La raison nomme la garantie attendue, pas le style.

**Extrait A** - dans `app/securite.py`, à l'inscription d'un compte.

```python
def empreinte(mot: str) -> str:
    return hashlib.sha256(mot.encode()).hexdigest()
```

**Extrait B** - dans `app/securite.py`, sur la même fonction, après revue.

```python
def empreinte(mot: str) -> bytes:
    return bcrypt.hashpw(mot.encode(), bcrypt.gensalt())
```

**Extrait C** - dans `app/chiffrement.py`, pour protéger le champ `demandeur`.

```python
def chiffrer(valeur: bytes, cle: bytes) -> bytes:
    return AES.new(cle, AES.MODE_ECB).encrypt(valeur)
```

**Extrait D** - dans `app/partenaires.py`, pour interroger un service extérieur.

```python
async def lire_partenaire(url: str) -> dict:
    async with httpx.AsyncClient(verify=False) as client:
        return (await client.get(url)).json()
```

**Extrait E** - dans `app/jetons.py`, pour un lien de réinitialisation.

```python
def jeton_reinitialisation() -> str:
    return secrets.token_urlsafe(32)
```

**Extrait F** - dans une fiche de conception, sur le même champ `demandeur`.

```text
Chiffrer la colonne demandeur de la table reservation avec une clé partagée par trois
services, rotation annuelle, sans plan de migration des données déjà chiffrées.
```

<details>
<summary>Corrigé - Exercice 13</summary>

**A - à corriger.** SHA-256 est un hachage rapide, conçu pour vérifier l'intégrité d'un gros
fichier et non pour garder un mot de passe : une carte graphique en essaie des milliards par
seconde, et l'absence de sel fait partager l'empreinte à deux comptes qui ont choisi le même
mot de passe. La garantie attendue est celle d'un hachage lent et salé.

**B - correct.** `gensalt()` tire un sel neuf à chaque appel, et la fonction range le sel dans
la valeur rendue, à côté de l'empreinte : la vérification n'a donc besoin d'aucune autre
donnée. Le coût est un paramètre de la fonction, pas une constante du code.

**C - à corriger.** Le mode ECB chiffre chaque bloc séparément avec la même clé : deux blocs
identiques en clair donnent deux blocs identiques en chiffré, et une colonne répétitive reste
lisible dans sa structure. La garantie attendue n'est pas seulement la confidentialité, c'est
aussi l'intégrité, donc un mode authentifié avec un nonce neuf par message, par exemple
`AESGCM` de la bibliothèque `cryptography`.

**D - à corriger.** `verify=False` désactive la vérification du certificat, c'est-à-dire le
seul contrôle qui établit que le serveur en face est celui qu'on croit. La garantie attendue
est l'authentification du serveur, et elle ne s'obtient pas en faisant taire l'erreur mais en
installant le certificat qui manque.

**E - correct.** `secrets` puise dans la source aléatoire du système, celle qui convient à un
jeton. Le module `random` ne convient pas ici : son état se reconstitue à partir de quelques
sorties, et un jeton prévisible n'est plus un secret.

**F - à confier à un spécialiste.** Rien, dans cette note, n'est un code faux : ce qui manque
est une décision. Le format de stockage, la circulation d'une clé entre trois services, sa
rotation sans coupure et la migration des données déjà chiffrées engagent le volume, la durée
de conservation et le plan de reprise. Ces choix se valident avec quelqu'un dont c'est le
métier, et le travail attendu de l'équipe est de les poser par écrit, pas de les trancher dans
une revue.

| Extrait | Classe | La garantie en jeu |
| --- | --- | --- |
| A | à corriger | un hachage lent et salé, pour un mot de passe |
| B | correct | un sel neuf par entrée, un coût paramétré |
| C | à corriger | la confidentialité et l'intégrité, pas la première seule |
| D | à corriger | l'authentification du serveur |
| E | correct | l'imprévisibilité d'un jeton |
| F | à confier | le format, les clés et la migration |

Une classe se défend par la garantie attendue, jamais par la présence d'une bibliothèque : les
extraits B et D emploient tous deux une bibliothèque éprouvée, et n'ont pas la même classe.
Les deux classes extrêmes se distinguent par une question simple : `correct` et `à corriger`
portent sur une ligne qu'on peut réécrire, `à confier à un spécialiste` porte sur une décision
dont la conséquence dépasse le fichier.

Facultativement, pour chaque extrait à corriger, écrivez la ligne qui le remplace. Deux
précisions utiles en chemin : `bcrypt` ignore ce qui dépasse 72 octets d'entrée, ce qui impose
une limite de longueur explicite sur le champ de saisie ; et le jeton de l'extrait E se range
haché, jamais en clair, puisqu'il circule par un courriel et peut donc fuiter par un journal.

</details>

---

[← Chapitre précédent](07-configuration-supply-chain-integrite.md) · [Sommaire](Readme.md) · [Chapitre suivant →](09-risques-api.md)
