[← Chapitre précédent](10-journalisation-exceptions.md) · [Sommaire](Readme.md)

# A - Glossaire et ressources

> **Nature :** annexe de référence · **Usage :** tout au long du cours

Les termes sont définis ici dans le sens que leur donne ce module. Le chapitre
entre parenthèses est celui qui les travaille.

## Glossaire

- **Actif** : ce dont la perte ou l'altération change quelque chose pour l'organisation, nommé par le service rendu et non par le composant qui l'héberge. Les actifs se hiérarchisent par irréparabilité, pas par valeur. *(chapitre 05)*
- **Alerte** : règle qui transforme un événement de journal en action, par un motif reconnaissable, un seuil posé sur une fenêtre et un destinataire nommé. Une ligne que personne ne lit n'est pas une alerte. *(chapitre 10)*
- **ASVS** (Application Security Verification Standard) : référentiel de l'OWASP (Open Worldwide Application Security Project) qui numérote des exigences de sécurité, pour concevoir, développer et tester une application web ou un service web, en version 5.0.0 depuis le 30 mai 2025. Il dit quelles exigences satisfaire et comment les vérifier. *(chapitre 01)*
- **Chaîne d'approvisionnement** : ensemble des dépendances directes et transitives, des outils et des artefacts qui entrent dans un livrable sans avoir été écrits par l'équipe. Une version fautive ou un composant abandonné y entrent sans que le code de l'application change. *(chapitre 07)*
- **Cheat Sheet Series** : recueil OWASP de fiches courtes qui répondent à "comment faire" sur un sujet précis, et non à "faut-il le faire". C'est une bibliothèque de recettes de prévention. *(chapitre 01)*
- **Chiffrement** : transformation réversible d'une donnée, illisible sans la clé, qui garantit la confidentialité tant que la clé reste secrète. Symétrique avec une seule clé, asymétrique avec une paire. *(chapitre 08)*
- **Condition exceptionnelle** : situation qu'un programme n'a pas prévue dans son flux nominal, et le comportement qu'il adopte alors. Trop taire comme trop montrer produisent deux défauts symétriques : un incident invisible, ou une cause livrée au client. *(chapitre 10)*
- **Contrôle** : mesure qui réduit la probabilité ou l'impact d'un défaut, et qui se prouve par un test échouant quand la protection tombe. Une intention ne vaut pas un contrôle. *(chapitre 01)*
- **CORS** (Cross-Origin Resource Sharing) : règle par laquelle un navigateur demande à un serveur quels sites ont le droit de lire ses réponses. Une politique en étoile désarme cette protection pour tout site. *(chapitre 07)*
- **Coût de calcul** : paramètre d'une fonction de hachage lente, qui règle le temps d'une vérification et donc le nombre d'essais qu'un attaquant muni de la base peut se payer. Il se mesure sur la machine de production, il ne se recopie pas. *(chapitre 06)*
- **Défense en profondeur** : empilement de contrôles indépendants, pour qu'un seul défaut ne suffise pas à atteindre l'actif. Deux protections qui se cumulent ne se remplacent pas. *(chapitre 05)*
- **Écriture de masse** (*mass assignment*) : accepter comme schéma d'entrée le modèle de table, si bien que le client choisit les colonnes qu'il remplit, y compris celles qui devraient venir de son identité. Le correctif est un schéma d'entrée séparé. *(chapitre 03)*
- **Encodage** : autre écriture des mêmes octets, réversible sans clé, donc sans aucune garantie ; le Base64 et l'encodage de pourcentage en sont deux formes. Une chaîne encodée ressemble à une chaîne protégée sans l'être. *(chapitre 08)*
- **Fichier de verrouillage** : fichier qui fixe la version exacte de chaque paquet de l'arbre résolu, transitives comprises, et qui rend une mise à jour lisible en différence. Il est régénéré à la demande et versionné avec le code. *(chapitre 07)*
- **Hachage** : transformation à sens unique, qui produit une empreinte de taille fixe et ne se déchiffre pas. On vérifie en recalculant, ce qui le rend bon pour comparer sans stocker et mauvais pour retrouver une valeur perdue. *(chapitre 06)*
- **Identifiant de corrélation** : valeur tirée à l'entrée de la requête puis propagée, qui relie toutes les lignes de journal d'un même appel. Court et non devinable, il est aussi le seul élément rendu au client pour citer un incident. *(chapitre 10)*
- **Impact** : ce qu'un incident coûte à l'organisation, en données, en service, en confiance et en obligations. Le coût des données est le seul qui ne se répare pas. *(chapitre 01)*
- **Injection** : défaut par lequel un texte écrit par un appelant est lu comme une instruction par la couche qui le reçoit. SQL, commande système, chemin de fichier et gabarit en sont quatre familles, corrigées par le même principe. *(chapitre 04)*
- **Inventaire d'API** (Application Programming Interface) : relevé daté des hôtes, versions, environnements, routes et documentations réellement exposés. Une route retirée du code mais encore servie reste une route. *(chapitre 09)*
- **Journalisation de sécurité** : trace des événements qui disent ce que quelqu'un a tenté, avec un niveau choisi pour rester lisible quand on ne lit que les avertissements. La valeur refusée, le mot de passe et le jeton n'y entrent jamais. *(chapitre 10)*
- **Liste d'autorisation** : ensemble fermé de valeurs acceptées, vérifié avant usage, et non liste de ce qu'on interdit. Sur une adresse, elle contrôle le schéma, l'hôte, le port, puis chaque redirection. *(chapitre 09)*
- **Menace** : ce qui peut exploiter une faiblesse, décrit par ce qu'un acteur peut faire avec les droits qu'il détient et non par une adresse réseau. Une menace n'est pas une vulnérabilité. *(chapitre 01)*
- **Moindre privilège** : donner le droit minimum, pour la durée minimum. En pratique, une route est fermée tant que quelqu'un n'a pas écrit qu'elle est ouverte. *(chapitre 03)*
- **Requête paramétrée** : requête dont les valeurs sont liées à des marqueurs, après l'analyse du texte, et jamais concaténées dedans. Une valeur liée reste une valeur comparée, elle ne peut pas devenir de la syntaxe. *(chapitre 04)*
- **Risque** : croisement de ce que l'application expose, de ce qu'un défaut y coûterait et de ce qui est déjà couvert par un test. Un rang de Top 10 ordonne des familles pour l'attention d'un lecteur, il ne classe pas les risques d'une application. *(chapitre 01)*
- **Sel** : valeur tirée au hasard pour chaque compte et jointe au mot de passe avant hachage, si bien que deux comptes de même mot de passe donnent deux empreintes. Ce n'est pas un secret, son unicité suffit. *(chapitre 06)*
- **Signature** : valeur calculée avec une clé privée et vérifiée par la clé publique correspondante, qui établit l'origine et l'intégrité. Elle ne dit rien de l'innocuité de ce qui est signé. *(chapitre 07)*
- **SSRF** (Server Side Request Forgery) : situation où une API récupère une ressource à l'adresse fournie par le client sans la contrôler, et parle donc depuis l'intérieur du réseau. Le pare-feu ne la voit pas : la requête sortante est légitime de son point de vue. *(chapitre 09)*
- **Surface d'attaque** : ensemble des points d'entrée qu'une application expose réellement, documentation publiée comprise. Elle se réduit par la validation et par la fermeture de ce qui n'a pas à répondre. *(chapitre 02)*
- **Vulnérabilité** : faiblesse d'un code ou d'un composant qui laisse un acteur produire un effet non prévu. Elle porte un identifiant de faiblesse CWE (Common Weakness Enumeration) et, une fois publiée, une fiche CVE (Common Vulnerabilities and Exposures). *(chapitre 01)*
- **WSTG** (Web Security Testing Guide) : guide OWASP de méthode de test de sécurité applicative, qui répond à "dans quel ordre j'éprouve cette application" ; version 4.2 publiée, 5.0 en préparation. *(chapitre 01)*

## Ressources officielles

### Référentiels OWASP

- OWASP Top 10 2025, les dix familles de défauts des applications web : <https://owasp.org/Top10/2025/> (consulté le 10 décembre 2026)
- OWASP API Security Top 10 2023, les dix familles propres aux API : <https://owasp.org/API-Security/editions/2023/en/0x11-t10/> (consulté le 10 décembre 2026)
- OWASP Cheat Sheet Series, les fiches de prévention par sujet : <https://cheatsheetseries.owasp.org/> (consulté le 10 décembre 2026)

### Outils du socle

- Documentation de FastAPI, le cadre applicatif du parcours : <https://fastapi.tiangolo.com/> (consulté le 10 décembre 2026)
- Documentation de SQLModel, les modèles et les requêtes liées : <https://sqlmodel.tiangolo.com/> (consulté le 10 décembre 2026)
- Documentation de bcrypt, le hachage lent des mots de passe : <https://github.com/pyca/bcrypt> (consulté le 10 décembre 2026)
- Documentation de PyJWT, la lecture et la vérification des jetons : <https://pyjwt.readthedocs.io/en/stable/> (consulté le 10 décembre 2026)

---

[← Chapitre précédent](10-journalisation-exceptions.md) · [Sommaire](Readme.md)
