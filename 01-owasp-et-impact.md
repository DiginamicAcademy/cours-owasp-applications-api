[Sommaire](Readme.md) · [Chapitre suivant →](02-lire-les-top-10.md)

# 01 - OWASP, ses référentiels et leur impact

## Objectifs

Le module précédent a outillé le projet : un linter, un vérificateur de types, un pipeline qui
refuse une régression, des journaux structurés. Ces contrôles disent si le code fait ce qu'il
promet. Ils ne disent pas quelles menaces visent ce code, ni par quoi commencer. Cette
réponse-là est publique, écrite par une fondation qui ne vend rien, et elle se cite.

À l'issue de ce chapitre, vous serez capable de :

- expliquer ce qu'OWASP (Open Worldwide Application Security Project) produit, sous quelle
  licence, et à quelles conditions s'en réclamer ;
- rattacher une question de sécurité au document qui y répond, et reconnaître celle qu'aucun
  document ne tranche ;
- décrire comment une catégorie entre au Top 10, et ce que son rang mesure ;
- distinguer quatre coûts d'un incident, sans les confondre avec ses causes ;
- refuser une certification OWASP qui n'existe pas, et dire ce qu'un Top 10 ne prouve pas.

> 📖 Vocabulaire et acronymes : [glossaire du cours](A-Glossaire-et-ressources.md).

## Sommaire

- [I. Une fondation, pas un label](#01-i-une-fondation-pas-un-label)
- [II. Quatre documents, quatre usages](#01-ii-quatre-documents-quatre-usages)
- [III. Comment naît une catégorie](#01-iii-comment-naît-une-catégorie)
- [IV. Le coût, et les limites du référentiel](#01-iv-le-coût-et-les-limites-du-référentiel)
- [Exercices](#01-exercices)

<a id="01-i-une-fondation-pas-un-label"></a>

## I. Une fondation, pas un label

Un référentiel cité sans savoir qui l'écrit se confond vite avec un label commercial. La
question de cette section est celle de l'origine : qui produit ces documents, à quel titre, et
qu'est-ce que cette origine autorise à en dire ?

### A. Ce qu'OWASP produit

OWASP se présente comme une communauté ouverte, dont l'objet est de permettre aux
organisations de développer, d'acheter et de maintenir des applications et des API (interfaces
de programmation d'application) dignes de confiance. Ce qu'elle publie est gratuit et ouvert :
des outils, des standards, de la recherche, des livres, des fiches pratiques, des
présentations, des rencontres locales et des conférences.

La fondation OWASP est l'entité à but non lucratif qui porte ces projets dans la durée.
Presque toutes les personnes qui y travaillent sont bénévoles, du conseil d'administration aux
responsables de projet. La page de présentation ajoute deux engagements qui comptent pour la
suite : OWASP n'est affiliée à aucune entreprise de technologie, et cette indépendance
commerciale est présentée comme la condition d'une information non biaisée.

Citer correctement tient en trois éléments : le document, son millésime, son adresse. Le Top 10
2025 est publié sous licence Creative Commons Attribution - Partage dans les mêmes conditions,
version 4.0. Reprendre un extrait est donc permis, à condition de dire de qui il vient et sous
quelle licence, et de laisser le texte obtenu sous cette même licence.

La licence qui compte est celle écrite dans le document cité, jamais celle qu'on suppose à la
fondation. Un document sans mention de licence n'est pas un document libre : c'est un document
dont on ignore les conditions.

### B. Ce qu'OWASP ne délivre pas

OWASP ne réalise aucun audit, ne délivre aucun certificat et n'atteste aucune conformité. Ce
n'est pas une lacune de l'organisation, c'est sa nature : elle publie des exigences et des
méthodes, elle ne produit pas de verdict sur un système donné.

Le standard d'exigences du projet le dit noir sur blanc. L'ASVS (Application Security
Verification Standard) 5.0.0, dans son chapitre sur l'évaluation et la certification, écrit
qu'OWASP, en tant qu'organisation à but non lucratif
neutre vis-à-vis des fournisseurs, ne certifie ni les fournisseurs, ni les vérificateurs, ni les
logiciels, et que toute attestation, marque de confiance ou certification se réclamant de la
conformité ASVS n'est pas officiellement approuvée par OWASP. Le passage se lit dans le
document, à l'adresse <https://asvs.dev/v5.0.0/Assessment_and_Certification/>, consultée le
10 décembre 2026.

Deux conséquences, l'une pour l'achat, l'autre pour la vente. Un prestataire qui annonce une
certification OWASP se trompe ou vous trompe : ce qui peut exister est un audit mené par un
tiers, contre un niveau d'exigences donné, et dont le rapport se lit. Et un développeur qui
écrit sur son profil "certifié OWASP" n'a pas suivi un examen passé auprès d'OWASP.

Le mot référentiel trompe encore plus que le logo. Dans l'usage courant, il désigne un document
auquel on se conforme. Chez OWASP, il recouvre des objets de natures différentes : une liste de
sensibilisation, un standard d'exigences, une méthode de test, un outil. Seul le deuxième se
prête à une conformité, et encore faut-il dire contre quel niveau, et vérifié par qui.

> ⚠️ Un logo n'est pas une preuve. Une attestation qui se réclame d'OWASP ne vient pas
> d'OWASP. La question utile n'est jamais "êtes-vous certifiés ?" mais "qui a vérifié, quoi,
> quand, et contre quel niveau d'exigence ?".

Le Top 10 se décrit lui-même, dans sa page d'accueil, comme un document de sensibilisation, et
comme un large consensus sur les risques les plus critiques pour les applications web. Un
consensus n'est ni un contrat, ni une norme opposable : il sert à parler la même langue.

<a id="01-ii-quatre-documents-quatre-usages"></a>

## II. Quatre documents, quatre usages

La même fondation publie une liste de sensibilisation, un standard d'exigences, des fiches de
recettes et une méthode de test. Les prendre l'un pour l'autre produit des phrases fausses, du
genre "notre application est conforme au Top 10". Cette section dit quel document répond à
quelle question.

### A. Sensibiliser avec les deux Top 10

Deux listes coexistent, et elles ne disent pas la même chose. L'OWASP Top 10 2025 couvre les
applications web. L'OWASP API Security Top 10 2023 couvre les API. Dix entrées chacune, deux
objets différents, deux millésimes différents : citer l'une pour parler de l'autre est une
erreur de lecture fréquente, et coûteuse quand elle sert à cadrer un audit.

Les deux listes sont des documents de sensibilisation. Elles nomment des familles de défauts,
elles donnent à une équipe un vocabulaire commun, et elles permettent de dire "ce sujet est
connu, il a un nom et une adresse" au lieu de "il faudrait faire attention à la sécurité".

Ce qu'on en fait : ouvrir une revue, cadrer une discussion avec une direction, choisir les
sujets d'une sensibilisation. Ce qu'on n'en fait pas : une liste de courses à cocher, un plan de
test, ou une preuve de conformité.

| Liste | Objet couvert | Édition citée | Usage |
| --- | --- | --- | --- |
| OWASP Top 10 | applications web | 2025 | sensibiliser |
| OWASP API Security Top 10 | API | 2023 | sensibiliser |

Les publics diffèrent aussi, et c'est ce qui décide laquelle on projette. La liste web parle aux
développeurs d'interfaces et de services, et à ceux qui les relisent. La liste API parle à ceux
qui conçoivent et exposent un contrat d'échange, et qui raisonnent en objets, en propriétés et
en fonctions. Une même personne peut avoir besoin des deux, et c'est le cas ici : une
application de réservation est une API, consommée par un client, parfois par une page web.

Une précaution de millésime, qui est un piège de fond et non de forme : un même code ne désigne
pas la même famille d'une édition à l'autre, et un code cité sans son année ne veut rien dire.
La section III en donne un exemple précis.

### B. Vérifier, outiller, tester

Trois autres documents répondent à trois autres questions, et l'outil vient ensuite.

| Document | Question à laquelle il répond | Forme | Version citée |
| --- | --- | --- | --- |
| ASVS | quelles exigences doit satisfaire l'application, et comment les vérifier | exigences numérotées | 5.0.0, 30 mai 2025 |
| Cheat Sheet Series | comment faire, concrètement, sur un sujet précis | fiches courtes | pas de version unique |
| WSTG (Web Security Testing Guide) | comment tester, et dans quel ordre | guide de test | 4.2 publiée, 5.0 en préparation |
| Dependency-Check | quelles dépendances portent une vulnérabilité connue | outil d'analyse de composition | versions suivies à part |

L'ASVS se présente comme un cadre
d'exigences de sécurité pour concevoir, développer et tester des applications web et des
services web. Il est publié en version 5.0.0 depuis le 30 mai 2025, en PDF, en document texte
et en tableur, ce qui n'est pas un détail : un tableur d'exigences se filtre et s'épingle dans
un suivi de projet. Le projet annonce trois usages : une mesure pour situer la confiance qu'on
peut accorder à une application, un guide pour ceux qui construisent les contrôles, et une base
pour spécifier ce qu'on achète.

La Cheat Sheet Series, elle, se décrit comme une collection concise d'informations de forte
valeur sur des sujets précis de sécurité applicative. C'est une bibliothèque de recettes. La
fiche sur le stockage des mots de passe répond à "comment", pas à "faut-il".

Le WSTG, pour Web Security Testing Guide, se présente comme la ressource de test de référence
pour les développeurs et les professionnels de la sécurité. Sa version 4.2 est publiée et
consultable en ligne comme en PDF ; la version 5.0 est en préparation. C'est le document qui
répond à "dans quel ordre j'éprouve cette application".

Dependency-Check est d'une autre nature : c'est un outil, pas un document. Il inventorie les
dépendances d'un projet et vérifie si l'une d'elles correspond à une vulnérabilité connue et
publiquement divulguée. Il identifie chaque dépendance par une référence CPE (Common Platform
Enumeration), puis liste les entrées CVE (Common Vulnerabilities and Exposures) associées. Ce
qui intéresse ici est la chaîne : une dépendance, une référence, une fiche publique.

Ces quatre objets s'enchaînent dans un projet, et l'ordre n'est pas indifférent. L'ASVS fournit
les exigences, la Cheat Sheet Series dit comment les tenir, le WSTG dit comment les éprouver,
Dependency-Check couvre ce que le code ne contient pas : ses dépendances. L'ordre inverse,
partir de l'outil, produit des rapports que personne ne sait lire, parce qu'aucune exigence
n'a été écrite avant.

> 💡 Un document par question. Demander une recette à une liste de sensibilisation, ou une
> preuve de sécurité à un guide de test, revient à demander un devis à un dictionnaire.

<a id="01-iii-comment-naît-une-catégorie"></a>

## III. Comment naît une catégorie

Savoir qu'une catégorie existe ne dit pas ce qu'elle vaut. Cette section explique d'où viennent
les entrées du Top 10, et pourquoi un rang ne se lit jamais comme un ordre de priorité pour
votre propre application.

### A. Collecte, vote, consensus

L'édition 2025 est la huitième du Top 10. Sa page d'introduction remercie celles et ceux qui ont
contribué des données et des points de vue à l'enquête, ce qui décrit la mécanique en une
phrase : des organisations participantes versent des résultats de test, la communauté répond à
une enquête, et l'équipe du projet agrège l'ensemble pour classer dix familles.

Chaque famille est un regroupement de faiblesses, désignées par leur identifiant CWE (Common
Weakness Enumeration). Les dix catégories de 2025 ne pèsent pas le même nombre de faiblesses :
l'introduction en annonce quarante pour A01, seize pour A02, cinq pour A03, trente-deux pour
A04 et trente-huit pour A05. Une catégorie est donc un contenant, et la comparaison de deux
catégories compare deux contenants de tailles différentes.

Le chiffre publié est une part d'échantillon. L'introduction indique que 3,73 pour cent des
applications testées présentaient au moins une des quarante faiblesses de A01, et 3,00 pour cent
pour les seize faiblesses de A02. Ce n'est ni une probabilité pour votre application, ni une
fréquence d'attaque : c'est la part d'un échantillon de test, constitué de contributions
volontaires.

> ℹ️ Des données déclaratives. Les organisations qui versent des résultats ne sont pas un
> tirage au sort, et ce qui n'est pas testé ne remonte pas. Le Top 10 mesure ce que ses
> contributeurs ont bien voulu mesurer.

### B. Un rang n'est pas une gravité

L'exemple le plus net se lit dans l'introduction de l'édition 2025 : A03 Software Supply Chain
Failures est la catégorie qui a le moins d'occurrences dans les données collectées, et elle
arrive pourtant au troisième rang. Deux raisons y mènent, toutes deux explicites : la catégorie
a été votée comme préoccupation majeure par la communauté, et elle obtient les meilleures
moyennes d'exploitabilité et d'impact parmi les CVE associées.

Un rang combine donc au moins trois choses : une fréquence observée, une gravité attendue, et un
poids de consensus. Il ordonne des familles pour l'attention du lecteur. Il ne classe pas les
défauts de votre application, parce que votre application n'est pas dans l'échantillon.

Le même code change de sens d'une édition à l'autre, et c'est le piège de rédaction le plus
coûteux du domaine. A03:2021 désignait Injection ; A03:2025 désigne Software Supply Chain
Failures, une extension de l'ancienne catégorie "composants vulnérables et obsolètes". Dans le
même mouvement, Injection est descendue du troisième au cinquième rang, et porte désormais le
code A05. Citer "A03" sans millésime, c'est citer deux choses à la fois.

Ce que cela change dans le travail réel : un rang ouvre une discussion, il ne la clôt pas. Une
équipe qui dispose de l'inventaire de ses routes, de ses données et de ses dépendances classe
ses propres risques en croisant trois informations qu'aucune liste ne détient : ce que
l'application expose, ce qu'un défaut coûterait ici, et ce qui est déjà couvert par un test. La
liste fournit le vocabulaire de cette discussion, pas sa conclusion.

<a id="01-iv-le-coût-et-les-limites-du-référentiel"></a>

## IV. Le coût, et les limites du référentiel

Une catégorie nomme une cause. Ce que la direction, le client et la justice regardent est
autre chose : la facture. Cette section sépare quatre coûts distincts, puis dit ce qu'une liste
de dix entrées ne remplacera jamais.

### A. Quatre coûts distincts

Un incident coûte de quatre façons, et ces quatre façons ne se réparent pas ensemble.

| Coût | Ce qui est perdu | Comment cela se répare |
| --- | --- | --- |
| Données | des informations qui ne redeviennent jamais privées | jamais ; au mieux, des mesures pour les personnes touchées |
| Service | la disponibilité, pendant la remise en état | par la restauration, et par le temps passé hors ligne |
| Confiance | la réputation, une part de la clientèle | lentement, par la preuve et la durée |
| Obligations | de l'argent, et parfois une responsabilité personnelle | par le paiement, la notification, la mise en conformité |

Une injection n'est pas un coût : c'est une cause. Le coût, c'est la donnée exposée, le service
arrêté, le client parti et l'amende reçue. Confondre les deux fait chercher une correction dans
les mauvais termes, et surtout fait croire qu'un correctif technique solde la facture.

Une asymétrie traverse ces quatre colonnes : le coût de données est le seul qui ne se répare
pas. Le service se rétablit, la confiance se reconstruit lentement, les obligations se paient.
Une information exposée reste exposée, y compris après la correction, la notification et le
remplacement des identifiants des personnes touchées. C'est ce constat, et non la mode, qui
justifie de dépenser avant l'incident plutôt qu'après.

Trois incidents publics donnent à ces quatre colonnes un contenu vérifiable. Aucun n'est
reproduit ici, aucun ne comporte de mode opératoire : la fiche retient le défaut et son effet,
et cite la source primaire.

**Cas 1 - Equifax, 2017.** La plainte de la FTC (Federal Trade Commission, autorité américaine
chargée de la protection des consommateurs) reproche à l'entreprise de ne pas avoir pris les
mesures raisonnables pour sécuriser son réseau, ce qui a conduit à une violation de données
touchant environ cent quarante-sept millions de personnes : noms, dates de naissance, numéros
de sécurité sociale, adresses. Le règlement annoncé le 22 juillet 2019 se monte à au moins
575 millions de dollars, et jusqu'à 700 millions : 300 millions pour un fonds d'indemnisation
des personnes touchées, 175 millions aux États, 100 millions de pénalités civiles. Source :
communiqué de la FTC du 22 juillet 2019,
<https://www.ftc.gov/news-events/news/press-releases/2019/07/equifax-pay-575-million-part-settlement-ftc-cfpb-states-related-2017-data-breach>,
consulté le 10 décembre 2026.

**Cas 2 - MOVEit Transfer, 2023.** Un avis conjoint du FBI (Federal Bureau of Investigation) et
de la CISA (Cybersecurity and Infrastructure Security Agency) décrit l'exploitation, à
partir du 27 mai 2023, d'une vulnérabilité d'injection SQL (Structured Query Language, langage
d'interrogation des bases de données) encore inconnue, référencée CVE-2023-34362, dans le
produit de transfert de fichiers MOVEit Transfer de Progress Software. Les applications web
exposées sur Internet ont été infectées par un programme déposé sur le serveur, qui a ensuite
servi à extraire les données des bases sous-jacentes. Source : avis AA23-158A du 7 juin 2023,
<https://www.cisa.gov/news-events/cybersecurity-advisories/aa23-158a>, consulté le
10 décembre 2026.

**Cas 3 - Uber, 2016.** La plainte révisée de la FTC retient qu'une clé d'accès publiée par un
ingénieur de l'entreprise sur un site de partage de code a donné accès à des données stockées
chez un fournisseur de nuage, dont des fichiers non chiffrés : plus de vingt-cinq millions de
noms et d'adresses électroniques, vingt-deux millions de noms et de numéros de téléphone.
L'entreprise n'a pas signalé cette violation pendant l'enquête de la FTC portant sur une
violation antérieure, ce qui a alourdi le règlement et exposé l'entreprise à des pénalités en
cas de nouvel incident. Source : communiqué de la FTC du 12 avril 2018,
<https://www.ftc.gov/news-events/press-releases/2018/04/uber-agrees-expanded-settlement-ftc-related-privacy-security-claims>,
consulté le 10 décembre 2026.

Les trois fiches se lisent avec la même grille. Le cas 1 paie surtout les données et les
obligations, en fonds d'indemnisation et en pénalités. Le cas 2 paie les données de ses clients :
le produit était installé chez d'autres organisations que son éditeur. Le cas 3 paie les données,
mais aussi les obligations : ce qui a alourdi le règlement n'est pas la faille, c'est le silence
qui l'a suivie. Le coût de service, lui, n'apparaît dans aucun des trois communiqués : il se
paie à la correction, quand le serveur doit être arrêté, et se compte en heures d'indisponibilité.

### B. Ce qu'un Top 10 ne remplace pas

Un Top 10 ne remplace pas un audit. Dix familles décrivent des défauts possibles ; elles ne
disent ni lesquels sont présents dans votre code, ni combien, ni depuis quand. La différence
n'est pas de degré, elle est de nature : une liste énumère, un audit constate.

Il ne remplace pas non plus une couverture. Ce qui reste dehors est considérable, et se répète
d'un référentiel à l'autre : la logique métier propre à l'application, l'organisation et ses
règles internes, la chaîne humaine qui décide et qui oublie, et l'état réel du système à un
instant donné. Aucune de ces quatre choses ne se déduit d'une liste.

Ce qu'une liste fait bien mérite d'être dit, pour ne pas jeter l'outil avec l'illusion. Elle
donne un nom à ce qu'une équipe ne savait pas nommer, elle rend une conversation possible entre
des développeurs et une direction qui ne partagent pas le vocabulaire, et elle évite de
réinventer une taxonomie à chaque projet. Ces trois apports sont réels. Aucun des trois n'est
une preuve de sécurité, et c'est là que la confusion s'installe.

Enfin, il ne dit pas par quoi commencer. Une liste classe pour l'attention d'un lecteur large ;
votre application, elle, a un inventaire, des données à elle, des utilisateurs à elle, et un
projet qui n'avance pas au même rythme que le consensus d'une communauté internationale.

> ⚠️ Une liste n'est pas une preuve. "Nous suivons l'OWASP Top 10" décrit une intention. Ce qui
> se vérifie est un inventaire, une exigence écrite, un test qui échoue quand la protection
> tombe.

<a id="01-exercices"></a>

## Exercices

### Exercice 1 - Relier un incident à deux catégories et à une mesure

Les trois cas de la section IV.A sont documentés par leur source primaire, et cette source ne
donne pas toujours le mécanisme technique exact. C'est une situation normale : on travaille
souvent sur une fiche incomplète.

Pour chacun des trois cas :

1. nommez la catégorie de l'OWASP Top 10 2025 la plus proche, et dites en une phrase ce qui
   vous y conduit ;
2. dites quelle catégorie de l'OWASP API Security Top 10 2023 s'en approche, ou qu'aucune ne
   couvre le cas, et ce que cet écart laisse dehors ;
3. proposez une mesure de prévention vérifiable : l'action, puis le signe observable qui prouve
   qu'elle est réellement en place.

Quand deux lectures se défendent, donnez-les toutes les deux et dites laquelle vous retenez.

<details>
<summary>Corrigé - Exercice 1</summary>

**Cas 1, Equifax.**

**1. La catégorie 2025.** A02 Security Misconfiguration. La plainte ne décrit pas le mécanisme
technique : elle retient l'absence de mesures raisonnables pour sécuriser un réseau qui détenait
des données très sensibles. Un parc non tenu à jour et non surveillé relève de cette catégorie.
Une seconde lecture se défend : si la fiche établissait que le défaut se trouvait dans un
composant tiers non corrigé, A03 Software Supply Chain Failures serait la meilleure réponse.
C'est précisément le fait que la fiche ne le dise pas qui rend la première lecture préférable.

**2. La catégorie API 2023.** API8 Security Misconfiguration décrit la même famille côté API,
avec un angle d'inventaire et de réglages. Elle ne dit rien de la tenue à jour d'un parc : cet
écart reste à la charge du lecteur.

**3. Une mesure vérifiable.** Un inventaire daté des composants, et un délai de correction
écrit, avec un contrôle qui refuse une mise en production au-delà du délai. Le signe observable
est la date du dernier inventaire et le nombre de composants hors délai, tous deux consultables
sans demander à personne.

**Cas 2, MOVEit Transfer.**

**1. La catégorie 2025.** A05 Injection, sans hésitation : l'avis nomme une injection SQL et
donne sa référence CVE. La valeur envoyée par le client a changé la structure de la requête
adressée à la base, et c'est la définition même de la famille.

**2. La catégorie API 2023.** Aucune ne la couvre. L'édition 2019 de l'API Security Top 10
portait une entrée API8 Injection ; l'édition 2023 ne l'a plus, et son API8 est devenue Security
Misconfiguration. La plus proche serait donc API8, et l'écart est réel : sur une API, une
injection se lit dans la liste web, pas dans la liste API. Une équipe qui n'aurait consulté que
la liste API conclurait à tort que le sujet n'existe pas.

**3. Une mesure vérifiable.** Une revue des requêtes construites par assemblage de chaînes, et
un test de non-régression par route qui prouve qu'une valeur reçue ne modifie pas la structure
de la requête. Le signe observable est un test rouge sur la version fautive et vert sur la
version corrigée, dans la campagne du projet.

**Cas 3, Uber.**

**1. La catégorie 2025.** Deux lectures se défendent, et il faut les deux. A02 Security
Misconfiguration pour la clé d'accès publiée hors du dépôt prévu : la configuration et la
gestion des secrets en relèvent. A04 Cryptographic Failures pour les fichiers stockés sans
chiffrement : les données étaient lisibles par qui obtenait l'accès. La première est la cause,
la seconde est ce qui a transformé un accès en exposition de données.

**2. La catégorie API 2023.** API8 Security Misconfiguration, pour la même raison que dans le
cas 1. L'absence de chiffrement au repos n'a pas de répondant dans la liste API.

**3. Une mesure vérifiable.** Un contrôle qui refuse un secret dans le dépôt et dans l'historique
des commits, et un test qui vérifie qu'un fichier déposé n'est pas lisible sans la clé. Le signe
observable est un pipeline qui échoue sur un secret détecté, et la valeur du chiffrement lue
dans le stockage, sans passer par l'application.

**Ce que les trois corrigés ont en commun.** Aucun ne se réduit à une catégorie, et aucun ne se
corrige par un seul geste. Une mesure de prévention qui ne s'observe pas n'est pas une mesure,
c'est une intention.

</details>

### Exercice 2 - Choisir le référentiel

Six demandes arrivent dans la même semaine, formulées par des interlocuteurs différents.

1. "Notre client veut la preuve que l'application est sûre avant de signer."
2. "Un développeur demande la recette pour stocker les mots de passe."
3. "La direction veut savoir quelles menaces regarder en premier."
4. "Un prestataire affirme être certifié OWASP. Que vaut son attestation ?"
5. "L'équipe doit éprouver l'application avant une mise en production, et veut une méthode."
6. "On veut savoir quelles bibliothèques du projet portent une vulnérabilité connue."

Pour chaque demande, dites quel document ou quel outil d'OWASP répond. Deux demandes de la
liste ne reçoivent pas de réponse complète : nommez-les, et dites ce qui manque.

<details>
<summary>Corrigé - Exercice 2</summary>

**1. La preuve qu'une application est sûre : aucun document ne la fournit.** L'ASVS 5.0.0 donne
les exigences à vérifier, pas le verdict. Ce que le client demande est un audit : un tiers
éprouve l'application contre un niveau d'exigences, et rend un rapport. La bonne réponse est
donc de proposer un audit argumenté contre l'ASVS, et de nommer le niveau retenu.

**2. La recette du stockage des mots de passe : la Cheat Sheet Series**, fiche Password Storage.
Le Top 10 nomme la famille sans donner de recette, et c'est normal : il sensibilise, il ne
prescrit pas de code.

**3. Les menaces à regarder en premier : l'OWASP Top 10 2025**, et l'API Security Top 10 2023
pour la partie API. La réponse est partielle, et il faut le dire à la direction : la liste
ordonne des familles pour l'attention d'un public large, elle ne classe pas les risques de cette
application. Le classement propre à l'application se construit sur son inventaire.

**4. L'attestation du prestataire : rien, et c'est la réponse.** OWASP ne certifie ni les
fournisseurs, ni les vérificateurs, ni les logiciels ; l'ASVS 5.0.0 l'écrit dans son chapitre
sur l'évaluation et la certification. Ce qui peut exister est un audit mené par un tiers. La
question à poser devient : qui a vérifié, contre quel niveau, et peut-on lire le rapport ?

**5. La méthode de test : le WSTG**, guide de test des applications web, version 4.2 publiée.
L'ASVS complète la réponse sans la remplacer : il dit quelles exigences viser, le WSTG dit
comment les éprouver.

**6. Les bibliothèques vulnérables : Dependency-Check**, outil d'analyse de composition qui
rapproche chaque dépendance d'une référence CPE, puis des entrées CVE connues. À noter que ce
n'est pas un document : il produit un rapport daté, et c'est le rapport qui se relit.

**Les deux demandes sans réponse OWASP complète sont la première et la troisième.** La première
est la plus fréquente en avant-vente, et c'est celle où un fournisseur cède le plus facilement à
la tentation d'un logo : le verdict de sûreté ne s'obtient que par un audit, et OWASP n'en
délivre aucun. La troisième reçoit une liste ordonnée de familles pour l'attention d'un public
large, pas un classement des risques de cette application : ce classement se construit sur son
inventaire, et aucun document OWASP ne le fera à votre place.

</details>

---

[Sommaire](Readme.md) · [Chapitre suivant →](02-lire-les-top-10.md)
