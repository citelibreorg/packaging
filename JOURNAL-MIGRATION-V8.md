# Journal d'avancement : migration de CiteLibre vers Lutece 8

Complète [MIGRATION-V8.md](MIGRATION-V8.md), qui reste la référence pour le plan, les choix et les
décisions D1 à D7. Ce journal trace ce qui a été fait, quand, et où le reprendre. Entrées les plus
récentes en haut.

## État actuel

| Chantier | Dépôt / branche | État |
|---|---|---|
| Plan de migration et journal | `packaging` / `migration-v8` | ✅ rédigés, poussés (`2c88fdf`) |
| `library-theme-citelibre` | `develop` | ✅ correctifs v7 poussés (`bf26315`) |
| `library-theme-citelibre` | `migration-v8` | 🗑️ migrée (`64ff402`) puis **abandonnée en v8** ; branche inutilisée |
| `theme-citelibre` | `develop_core8` | 🟡 logos, mode sombre lisible et nouvelle mise en page, poussés (`49e0fab`) ; testé avec les trois applications ; mentions de Paris en attente (D7) ; non publié |
| Publication du thème | `theme-citelibre` | ✅ branché sur le Nexus pour publier ses artefacts (11/12, info de Loris) ; dépôt Nexus à confirmer |
| Publication des plugins migrés (D1, D2) | équipe Lutece | ⛔ à demander : droits de release sur dev.lutece.paris.fr |
| `plugin-adminauthenticationoauth2` (D1) | fork `lobtx` / `migration-v8` | 🟡 [LUT-36361](https://dev.lutece.paris.fr/bugtracker/issues/36361), migré, correctifs de revue F1 à F4 appliqués, 78/78, build OK ; poussé sur le fork (`1a74652`), [PR #4](https://github.com/lutece-platform/lutece-auth-plugin-adminauthenticationoauth2/pull/4) ouverte vers `develop` le 11/12, en attente de revue et de publication |
| `module-workflow-forms-carto-unittree` (D2) | fork `lobtx` / `migration-v8` | 🟡 [LUT-36353](https://dev.lutece.paris.fr/bugtracker/issues/36353), migré le 23/12 (2.0.0-SNAPSHOT), 5/5, testé sur un site v8 avec Solr (22/22) ; [PR #1](https://github.com/lutece-platform/lutece-wf-module-workflow-forms-carto-unittree/pull/1) ouverte vers `develop` le 23/12, en attente de revue ; [étude carto](ETUDE-CARTO.md) commencée |
| Pom v8 et runtime Liberty | `packaging` / `migration-v8` | ✅ starters 8.0.0-beta-05 (core 8.1.0-beta-01) depuis le 24/12 ; les trois applications testées avec la plateforme `demo` ; procédure de reprise d'une base v7 poussée (`e288797`) |
| `demo` | `demo` / `migration-v8` | ✅ les trois applications adaptées et testées, Elasticsearch et Kibana compris, nouvelle page d'accueil, poussées (`edd47a1`) |
| `ops` | `ops` / `migration-v8` | 🟡 les trois applications en v8, images locales ; testé sur un minikube jetable, Solr compris ; secrets et mots de passe Keycloak générés au déploiement (`430d92c`, 26/12) ; monitoring facultatif : métriques et alertes (`4e35235`, 29/12), journaux et traces (`cc0b232`, 30/12) ; release Docker Hub v8 à faire |
| Documentation utilisateur | [citelibreorg/doc](https://github.com/citelibreorg/doc) / `main` | ✅ conteneur optionnel pour `demo` et Kubernetes, publiée sur [GitHub Pages](https://citelibreorg.github.io/doc/) ; page d'exploitation Kubernetes (`a33fa72`, 26/12), partie « Surveiller le site » (`849a1ee`, 29/12), journaux et traces (`71ea6cb`, 30/12) ; nouvelle présentation (`9f257f7`, 30/12) ; en français et en anglais depuis le 29/12 |
| WonSaaGa (Accra) | [citelibreorg/wonsaaga](https://github.com/citelibreorg/wonsaaga) / `migration-v8` | 🟡 passé en v8 et testé en local (`94ba5bd`), télémétrie activable (`8e71f60`), **pas poussé** : Loris n'a pas l'accès en écriture au dépôt |
| RendezVous, Particip'EZ, ServiceEZ | `packaging`, `demo`, `ops` | 🟡 Particip'EZ en v8 dans `packaging`, `demo` et `ops`, testé le 23/12 |

## Suivi des PR chez Lutece

État relevé le 25/12/2026, plus la PR #48 du 26/12 et les PR #30 et #1009 du 29/12 : sur quatorze PR vers `develop`, **quatre sont fusionnées** (#94, #11, #1008 et #9), dix sont ouvertes.
Aucune version publiée relevée ne contient encore ces quatre correctifs. `lutece-core` 8.1.0, publié le 29/12, est parti de la 8.1.0-beta-01 :
il ne contient pas la #1008, présente sur `develop` (8.1.1-SNAPSHOT).

| Module | Sujet | Ticket | PR | Ouverte le | Statut du ticket |
|---|---|---|---|---|---|
| `plugin-workflow` | `lock_date` nullable | [LUT-36338](https://dev.lutece.paris.fr/bugtracker/issues/36338) | [#94](https://github.com/lutece-platform/lutece-wf-plugin-workflow/pull/94) | 22/12 | In Review, **PR fusionnée le 24/12** (`1a2a112`), cible 7.1.0 |
| `module-forms-cartography` | installation sur base vide | [LUT-36352](https://dev.lutece.paris.fr/bugtracker/issues/36352) | [#5](https://github.com/lutece-platform/lutece-form-module-forms-cartography/pull/5) | 23/12 | In Review |
| `plugin-carto` | indexation Solr | [LUT-36351](https://dev.lutece.paris.fr/bugtracker/issues/36351) | [#12](https://github.com/lutece-platform/lutece-tech-plugin-carto/pull/12) | 23/12 | In Review |
| `module-workflow-forms-carto-unittree` | migration v8 | [LUT-36353](https://dev.lutece.paris.fr/bugtracker/issues/36353) | [#1](https://github.com/lutece-platform/lutece-wf-module-workflow-forms-carto-unittree/pull/1) | 23/12 | In Progress (pas de statut de revue dans ce projet) |
| `plugin-adminauthenticationoauth2` | migration v8 | [LUT-36361](https://dev.lutece.paris.fr/bugtracker/issues/36361), lié à [LUT-29257](https://dev.lutece.paris.fr/bugtracker/issues/29257) | [#4](https://github.com/lutece-platform/lutece-auth-plugin-adminauthenticationoauth2/pull/4) | 11/12 | In Progress (pas de statut de revue dans ce projet) |
| `lutece-core` | mails de workflow retardés | [LUT-36362](https://dev.lutece.paris.fr/bugtracker/issues/36362) | [#1008](https://github.com/lutece-platform/lutece-core/pull/1008) | 23/12 | **PR fusionnée le 25/12** (`6b909b4`), cible 8.1.0 |
| `module-cartography-solr` | page carte : indexation du seul objet créé | [LUT-36363](https://dev.lutece.paris.fr/bugtracker/issues/36363) | [#14](https://github.com/lutece-platform/lutece-carto-module-cartography-solr/pull/14) | 23/12 | In Review |
| `module-cartography-solr` | infobulles : une requête Solr par couche | [LUT-36365](https://dev.lutece.paris.fr/bugtracker/issues/36365) | [#15](https://github.com/lutece-platform/lutece-carto-module-cartography-solr/pull/15) | 23/12 | In Review |
| `module-cartography-solr` | carte sans jQuery : recherche d'adresse, messages, bouton | [LUT-36366](https://dev.lutece.paris.fr/bugtracker/issues/36366) | [#16](https://github.com/lutece-platform/lutece-carto-module-cartography-solr/pull/16) | 23/12 | In Review |
| `module-mylutece-oauth2` | bouton de connexion absent après un redémarrage | [LUT-36368](https://dev.lutece.paris.fr/bugtracker/issues/36368) | [#11](https://github.com/lutece-platform/lutece-auth-module-mylutece-oauth2/pull/11) | 23/12 | In Review, **PR fusionnée le 24/12** (`605a128`), cible 3.1.0 |
| `module-elasticdata-appointment` | envoi automatique des rendez-vous vers Elasticsearch | [LUT-36374](https://dev.lutece.paris.fr/bugtracker/issues/36374) | [#9](https://github.com/lutece-secteur-public/gru-module-elasticdata-appointment/pull/9) | 23/12 | **PR fusionnée le 25/12** (`734a438`), cible 4.0.1 |
| `plugin-mylutece` | lien du bouton « S'authentifier » mal formé | [LUT-36413](https://dev.lutece.paris.fr/bugtracker/issues/36413) | [#48](https://github.com/lutece-platform/lutece-auth-plugin-mylutece/pull/48) | 26/12 | Recorded |
| `plugin-oauth2` | langue de l'application envoyée à Keycloak (`ui_locales`) | [LUT-36674](https://dev.lutece.paris.fr/bugtracker/issues/36674) | [#30](https://github.com/lutece-platform/lutece-auth-plugin-oauth2/pull/30) | 29/12 | In Review |
| `lutece-core` | traduction Google : rien n'est envoyé sans le choix du visiteur | [LUT-36897](https://dev.lutece.paris.fr/bugtracker/issues/36897) | [#1009](https://github.com/lutece-platform/lutece-core/pull/1009) | 29/12 | In Review |

Versions attendues de l'équipe Lutece, pas encore publiées le 24/12 : `module-cartography-solr` 2.0.1
([LUT-33273](https://dev.lutece.paris.fr/bugtracker/issues/33273) fermé, [LUT-31568](https://dev.lutece.paris.fr/bugtracker/issues/31568) « Approved » le 24/12), `module-workflow-formstopdf` 2.1.0-beta-02 et
`plugin-liquibase` 2.0.3-beta-02 ([LUT-36018](https://dev.lutece.paris.fr/bugtracker/issues/36018) fermé).

## Points ouverts

- **Parcours de compte en français et en anglais** : réglé dans les realms le 29/12 (voir le journal). Restent la fusion et la publication de
  la [PR #30](https://github.com/lutece-platform/lutece-auth-plugin-oauth2/pull/30) sur `plugin-oauth2` (`ui_locales`, [LUT-36674](https://dev.lutece.paris.fr/bugtracker/issues/36674)), utile surtout pour un site limité à une seule langue ; et la langue du back office d'un nouvel agent,
  toujours le français à la création du compte (`plugin-adminauthenticationoauth2` ne reprend pas la langue de la connexion).
- **Comptes des agents, pistes** (l'invitation par mail depuis Keycloak suffit pour l'instant, avis de Loris) : profils métier prêts à l'emploi
  pour donner les droits en une fois ; double authentification avant une production ; annuaire de la ville (LDAP, Entra ID) ou ProConnect ;
  parcours de création depuis le back office, qui demande un développement.
- **Monitoring d'`ops`, suite** : métriques, alertes, journaux et traces faits (29 et 30/12). À voir avec la ville : la durée de conservation des
  journaux (14 jours par défaut) et qui peut les lire, ils peuvent contenir des données personnelles. Pour aller plus loin, l'agent Java
  d'OpenTelemetry donnerait les requêtes SQL et relierait une page à son passage par Keycloak : pas essayé. Les alveoli de monitoring fournis par Bundlebee (`prometheus-simple`,
  `grafana-simple`, `loki-simple`) sont des installations de développement ; une mise à jour chez Yupiik serait utile, à décider.
- **Open Liberty perd la trace des pages en erreur 500** (26.0.0.11, vu le 30/12) : son filtre de télémétrie ne termine pas la trace quand la page finit par une
  exception. Contourné dans `ops` : ces pages sont lues dans les journaux. À signaler au projet Open Liberty, à décider.
- **`ops` avant une production** : HTTPS à essayer, volumes à adapter (disque d'un nœud, 512 Mo pour MariaDB), sauvegardes à planifier.
- **Mots de passe d'`ops` encore par défaut** : MariaDB (`root` / `citelibre`), à surcharger au déploiement. À générer aussi, comme ceux de Keycloak ?

- **WonSaaGa, accès au dépôt** : le push de `migration-v8` est refusé (« Write access to repository not granted »). Accès en écriture à
  demander à Philippe Bareille ou à un administrateur de `citelibreorg`. Pas de PR par un fork en attendant : elle ne pourrait viser que `main` (v7).
  Refusé deux fois le 26/12, puis le 29/12. Trois commits attendent en local, à pousser dès que l'accès est ouvert : `27254d9` (passage en v8),
  `94ba5bd` (bouton « S'authentifier ») et `8e71f60` (télémétrie activable, 29/12 ; image à reconstruire).
- **WonSaaGa, à voir avec Philippe Bareille** : données de test à retirer de la base v7 de `main` (la branche v8 ne les contient plus) ;
  thèmes Keycloak de la ville (`keycloak_themes/`) gardés mais pas encore essayés avec Keycloak 26.8.4 ; adresse de contact de `SECURITY.md`.
- **WonSaaGa, reprise de la base v7** : la branche v8 part de la base de démonstration de Particip'EZ, pas des données du site v7. Si un site v7
  est en service, suivre [REPRISE-BASE-V7.md](REPRISE-BASE-V7.md).

- **Bouton « S'authentifier » cassé quand il s'affiche (`plugin-mylutece`)** : contourné chez nous par une surcharge du gabarit (voir
  [dependencies.md](dependencies.md)). Correctif proposé à Lutece ([LUT-36413](https://dev.lutece.paris.fr/bugtracker/issues/36413)),
  [PR #48](https://github.com/lutece-platform/lutece-auth-plugin-mylutece/pull/48) ouverte le 26/12. Retirer la surcharge quand le BOM embarquera la version corrigée.
- **Déconnexion : un clic de confirmation** depuis Keycloak 26.8.4 (« Do you want to log out? »), faute d'`id_token_hint` dans l'adresse de
  déconnexion. Côté usager, `module-mylutece-oauth2` sait l'envoyer (`page=oauth2&action=dologout`) : à essayer. Rien de tel vu côté agent.

- **`ops`, page d'accueil provisoire** : c'est la page de `demo` sans les comptes ni les outils. À revoir avant une production : langue,
  nom de la ville, lien Keycloak visible par tous.
- **`ops`, nouvelle version de Bundlebee à venir** : une PR y est en attente (info de Loris) pour passer à la nouvelle version de Fusion, qui
  corrige un problème important sur k3s. Mettre `ops` à jour dès sa publication (aujourd'hui 2.0.0).
- **Modules de carte et core 8.1, à proposer chez Lutece** : les gabarits de `plugin-carto` (réglages des couches) et de
  `module-cartography-solr` (page carte) échouent avec le core 8.1, sur `develop` comme en 2.0.0. Corrigés en local, branches
  `core-8.1-templates`, à transformer en tickets et PR. `module-workflow-forms-carto-unittree` : même correction, à ajouter à la PR #1.
- **`plugin-carto`, réglages dans le BO** : la création et la modification d'un modèle de carte utilisent encore jQuery, absent du BO
  depuis la v8 (déjà le cas en beta-04). La recherche d'adresse n'y marche pas, l'enregistrement oui.
- **`plugin-blog`** : ses titres stockés avec des entités HTML (`&#39;`) ne sont pas décodés par les scripts de mise à jour. À signaler.
- **Particip'EZ : un point placé sur la carte ne remplit pas l'adresse** (vu par Loris). Le module ne le prévoit pas : l'adresse place le point,
  pas l'inverse. La position est bien enregistrée. À ajouter chez Lutece, avec un service qui trouve une adresse à partir d'une position.
  À décider avec le choix du service d'adresse ci-dessous.
- **Fournisseur de fond de carte pour la production** : les serveurs d'OpenStreetMap sont tenus par des bénévoles et leur usage est limité.
  Une ville en production doit prévoir un autre fournisseur de tuiles.
- **Menu de langue des pages usager (Google Traduction)** : corrigé dans `theme-citelibre` le 29/12 (voir le journal). Restent les images à reconstruire, et le
  même changement à proposer dans `lutece-core` : le défaut y est encore sur `develop` (`translation.ftl`), avec neuf langues activées par défaut sur toute
  nouvelle base. Retirer notre copie du fichier quand le core l'aura.
- **Textes de Lutece encore en français avec un navigateur anglais** (vus le 29/12 sans Google) : jours et mois du calendrier de prise de rendez-vous,
  message de fin d'un formulaire, titre de la liste des rendez-vous à la première visite, « Fil d'ariane horizontal » dans le BO. À signaler chez Lutece.
- **Vu dans la console du navigateur, non corrigé** : `site.webmanifest` répond 404.
- **Base v7 reprise** : elle garde `Referrer-Policy: no-referrer`, donc une carte bloquée. À changer à la main après la reprise
  (table `core_admin_security_header`, valeur `strict-origin-when-cross-origin`).
- **Bouton « S'authentifier » absent après un redémarrage (`module-mylutece-oauth2` v8)** : le mode de connexion ne s'enregistre
  qu'à la première connexion réussie. D'ici là, aucun visiteur ne voit le bouton. La v7 l'enregistrait au démarrage
  (`MyluteceOauth2Plugin.init`), l'appel a disparu dans la v8. Prouvé sur Particip'EZ. Les pages qui exigent un compte mènent
  toujours à Keycloak. Dans RendezVous, le cache de pages peut en plus garder l'accueil sans bouton.
  Corrigé et prouvé sur un site : [LUT-36368](https://dev.lutece.paris.fr/bugtracker/issues/36368),
  [PR #11](https://github.com/lutece-platform/lutece-auth-module-mylutece-oauth2/pull/11) fusionnée le 24/12. À avoir avant la production : attendre la version qui suit
  `3.1.0-beta-01`, qui demande le core 8.1.

- **À aborder au prochain point : recherche d'adresse de Particip'EZ hors de France.** La carte propose de chercher une
  adresse. Le service configuré est l'annuaire français (`api-adresse.data.gouv.fr`) : il ne trouve rien à Accra (Ghana),
  la ville des données de démo. Une ville française n'est pas concernée, et l'usager peut toujours placer son point.
  - **À décider** : garder le champ, le masquer (comme en v7) ou choisir un autre service. Pour quelle ville, avec quel budget ?
  - **Pistes**, regardées le 23/12/2026 :

    | Service | Couvre Accra | Pour | Contre |
    |---|---|---|---|
    | [Photon](https://github.com/komoot/photon), service public de Komoot | oui, 5 recherches sur 5 | gratuit, sans clé, données OpenStreetMap | sans garantie, ralenti en cas d'usage intensif |
    | Photon hébergé par nous | oui, mêmes données | les recherches des usagers restent chez nous | un serveur de plus à exploiter (Java 21) ; extrait du Ghana léger (30 Mo) mais daté de juillet 2025 |
    | [Geoapify](https://www.geoapify.com/pricing) | non essayé | 3 000 requêtes par jour gratuites, usage commercial permis | clé visible dans la page, mention obligatoire, conservation des positions à vérifier |
    | [Nominatim](https://operations.osmfoundation.org/policies/nominatim/) public | - | - | **écarté** : interdit la recherche pendant la saisie |
    | Google Places | - | - | **écarté** : [ses règles](https://developers.google.com/maps/documentation/geocoding/policies) limitent la conservation des positions à 30 jours et interdisent de tester si un point est dans une zone |
    | [GhanaPostGPS](https://ghanapostgps.com/) (adresses officielles du Ghana) | - | adresses connues des habitants | pas d'API publique documentée trouvée, à demander à Ghana Post |

  - **Avis** : Photon public pour la démo, Photon hébergé par nous pour une ville en production.
  - **Travail à prévoir** : `module-address-autocomplete` ne lit que trois formats (annuaire français et deux services de
    Paris). Il faudra lui ajouter celui de Photon, donc une PR chez Lutece.
  - **Données personnelles** : le texte saisi par l'usager part chez le service choisi. À mentionner aux usagers.

- **Mails de workflow retardés (core, v7 et v8)** : `MailService` réveille le démon `mailSender` dès la mise en file,
  parfois avant la validation de la transaction du workflow. Le démon trouve alors une file vide, et le mail attend le prochain
  passage (24 h par défaut) ou le mail suivant. Constaté deux fois sur Particip'EZ. Contourné dans le dump de `demo`
  (démon toutes les 60 s), et dans le dump RendezVous d'`ops`. Sur une base vide, le core insère 24 h en SQL, une
  variable d'environnement n'y change rien : à régler dans le BO après l'installation (README d'`ops`). Ticket
  [LUT-36362](https://dev.lutece.paris.fr/bugtracker/issues/36362), v8 seulement,
  [PR #1008](https://github.com/lutece-platform/lutece-core/pull/1008) fusionnée le 25/12. Contournement gardé jusqu'à la version du core qui suit 8.1.0-beta-01.
- **LUT-36018 (formstopdf)** : ticket **fermé** le 17/12 (cible 2.1.0). Correctif poussé sur `develop`
  le 16/12 (`plugin-liquibase` `985824d`, `module-workflow-formstopdf` `f9faf31`), validé sur MariaDB 11.8.
  Pas encore dans une beta publiée (formstopdf 2.1.0-beta-01 du 14/12, liquibase 2.0.3-beta-01 du 15/12) :
  attendre formstopdf 2.1.0-beta-02 et liquibase 2.0.3-beta-02 (ou plus) avant de réintégrer le module et
  `htmltopdf` dans ServiceEZ. Contournement toujours en place.
- **D1 à D4, D6, D7** : voir [MIGRATION-V8.md](MIGRATION-V8.md) §9.
- **D7 (mentions de Paris dans le thème v8)** : question prévue au point du vendredi 04/12/2026 ; la
  décision n'est pas encore reportée ici. Rien n'est modifié dans le thème d'ici là.
- **Nexus du thème** : dev.lutece.paris.fr ou un autre dépôt ? S'il s'agit d'un autre dépôt, le pom de
  `packaging` devra le déclarer (en v7 comme en v8).
- **Demande à l'équipe Lutece** : publication des plugins qu'on migre dans `lutece-platform` (D1, D2).
  Le thème n'en dépend plus.
- **Reprise d'une base v7 (Liquibase)** : documentée dans [REPRISE-BASE-V7.md](REPRISE-BASE-V7.md).
  Jouée sur Particip'EZ le 23/12 (126 changesets, aucun échec). À référencer depuis `ops` et à jouer sur ServiceEZ.
- **plugin-workflow v8, `lock_date`** : `create_db_workflow.sql` et `update_db_workflow-7.0.1-7.0.2.sql`
  déclarent `lock_date TIMESTAMP DEFAULT NULL`. Sur MariaDB < 10.10 (`explicit_defaults_for_timestamp=OFF`),
  la colonne devient `NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()` : toute ressource
  créée ou modifiée reste verrouillée 5 minutes, et la première action de workflow échoue
  (`ResourceWorkflowLockedException`). Correctif à proposer : `TIMESTAMP NULL DEFAULT NULL`. Contourné dans
  `demo` (option MariaDB, colonne corrigée dans le dump). Le 22/12 : correctif
  testé (MariaDB 10.6 et 11.8, MySQL 5.7) et poussé sur le fork `lobtx`, branche `LUT-36338-lock-date-nullable` ; ticket
  [LUT-36338](https://dev.lutece.paris.fr/bugtracker/issues/36338),
  PR [lutece-wf-plugin-workflow#94](https://github.com/lutece-platform/lutece-wf-plugin-workflow/pull/94)
  fusionnée le 24/12.
  Garder le contournement MariaDB tant que le BOM n'embarque pas une version corrigée (`7.1.0-beta-01`, du 15/12, ne l'est pas).
- **module-elasticdata-appointment v8** : les trois DataSources n'ont plus de réglage `fullIndexingDaemon` (v7 : `true` dans la surcharge
  Spring). Conséquence vérifiée le 23/12 : rien ne part vers Elasticsearch tant qu'un agent ne lance pas « Indexation complète ». Toujours
  absent de la branche `develop` du module. Correctif prêt et prouvé
  sur un site séparé (39, 46 et 3 182 documents envoyés au démarrage) : [LUT-36374](https://dev.lutece.paris.fr/bugtracker/issues/36374),
  [PR #9](https://github.com/lutece-secteur-public/gru-module-elasticdata-appointment/pull/9) fusionnée le 25/12. Une fois publié (après 4.0.1-beta-01), mettre les trois réglages à `true`
  dans `elasticdata-appointment.properties` de RendezVous.
- **`js/util/actb`** (RendezVous, ServiceEZ) : aucun usage trouvé dans le core v8 ni dans les sources de
  référence ; gardé pour l'instant.
- **Non testé sur un site qui tourne** : les correctifs v7 de `library-theme-citelibre` (libellés de la page « Propriétés du site » du BO).
- **Hors périmètre, noté** : `theme-citelibre` (v7, `develop`) utilise
  `themecitelibre.site_property.theme.checkbox` mais ne l'insère pas dans son SQL d'init ; le réglage
  n'apparaît donc pas dans le BO.

## Journal

### 2026-12-30 : aide publique, nouvelle navigation et nouvelle présentation (`doc` `9f257f7`)

- **Barre fixe** en haut : le menu, la langue et le mode clair ou sombre restent visibles. La langue et le mode sont deux bascules qui montrent les deux choix
  et mettent en valeur celui en cours. Sur téléphone, le menu s'ouvre avec un bouton.
- **Plan de la page sur le côté**, avec un repère qui suit la lecture ; sur téléphone et tablette, une ligne sous la barre donne la section en cours et ouvre le plan.
  Changer de langue garde la section lue.
- **Une ville illustrée**, en perspective comme celle du logo, sert de menu sur l'accueil : la mairie pour les rendez-vous, la rue pour les signalements, le guichet pour
  les démarches, les maisons pour le compte. Chaque service a sa couleur et son lieu, repris sur ses pages. En mode sombre, la nuit tombe et les fenêtres s'allument.
  Le dessin est produit par `scripts/ville.py`, sans image achetée ni outil à installer.
- **Accueil par public** : habitants, agents, équipe technique.
- **Images** agrandies sans quitter la page, bouton « Copier » sur les commandes. Toujours sans rien charger d'un autre site, et complet sans JavaScript.
- **Vérifié** sur les 16 pages : tous les liens, sept largeurs d'écran, dans Chrome, Firefox et le moteur de Safari ; modes clair et sombre, menu et plan sur téléphone.

### 2026-12-30 : contrôles de santé de MariaDB et Elasticsearch dans `ops` (`97e440c`)

- **`readinessProbe`** sur les deux : Kubernetes ne leur envoie personne tant qu'elles ne répondent pas, et les signale quand elles ne répondent plus.
  Pas de relance automatique, volontairement : couper une base pendant une réparation peut abîmer les données.
- **Testé** sur un minikube jetable, supprimé : installation, redéploiement par-dessus, bases figées exprès (écartées en 15 secondes environ, de retour en 1 seconde, sans
  redémarrage), Elasticsearch avec mot de passe. Pas testé : Elasticsearch en HTTPS.

### 2026-12-30 : monitoring d'`ops`, étape 2, journaux et traces (`ops` `59610e0` `cc0b232`, `doc` `71ea6cb`)

- **Ajoutés à `citelibre-monitoring`** : Loki (journaux, 14 jours), Tempo (traces, 3 jours) et Alloy, qui reçoit tout et le trie. Outils open source
  uniquement, envoi de statistiques à leurs éditeurs coupé. Loki et Tempo ne sont joignables que par le monitoring (NetworkPolicy).
- **Le lien entre les trois** : une ligne de journal mène à la page demandée et aux autres messages de la même demande, une page à ses messages, un point
  d'une courbe à sa page. Rien à changer dans le code de Lutece : Open Liberty écrit déjà le numéro de la demande.
- **Nouveau tableau de bord « journaux et traces »** : erreurs, mails non envoyés, pages en erreur avec leur cause, pages de plus d'une seconde.
  Nouvelle alerte quand une application n'arrive plus à envoyer ses mails.
- **Toujours désactivé par défaut** : `citelibre.telemetry.disabled=false` l'active pour les applications et pour Keycloak.
- **Données personnelles** : retirées des traces (paramètres des adresses, IP, comptes, sessions). Les journaux peuvent en garder : IP et compte d'une
  connexion ratée, texte saisi par un visiteur.
- **Coût mesuré** pendant l'essai : environ 200 Mo de mémoire au repos et 320 Mo en charge pour les trois outils, 0,5 à 1,3 ms de plus par page.

Bilan des essais, sur un minikube jetable (supprimé) avec des visites simulées. Quatre défauts trouvés, trois corrigés et un contourné :

1. **Le monitoring pouvait bloquer Solr, corrigé** (`59610e0`). Il venait de l'étape 1, déjà poussée. Si l'exporteur demande ses mesures pendant que Solr 9.1.1
   charge son index, les deux s'attendent : la recherche reste en panne jusqu'au prochain redémarrage et Kubernetes ne voit rien. Vu une fois lors d'un
   redéploiement et confirmé par l'état des fils d'exécution de Solr, mais pas reproduit en 16 redémarrages. Solr a maintenant un contrôle de démarrage
   (`startupProbe`) : aucune demande ne lui parvient avant que l'index soit prêt, et il est relancé s'il se fige. Vérifié dans les deux cas.
2. **Données personnelles dans les traces de Keycloak, corrigé** : l'identifiant, l'adresse IP et la session se trouvaient dans les événements joints aux
   traces, que le filtre ne regardait pas. Plus rien dans les 300 traces relues après la correction.
3. **Pas de trace pour une page en erreur 500, contourné** : bug d'Open Liberty (voir les points ouverts). « Pages en erreur » lit donc les journaux, et le lien
   « Loki » montre tous les messages de la même demande.
4. **Avertissement de Keycloak à chaque démarrage, corrigé** : les réglages des traces lui étaient transmis même télémétrie coupée.

- **Vérifié** : installation, redéploiement, tableaux de bord en français et en anglais, liens entre journaux, traces et courbes, alerte reçue par mail puis levée,
  coupure de MariaDB, télémétrie désactivée (plus aucune trace envoyée).
- **Pas testé** : HTTPS, plusieurs serveurs, un vrai serveur de mail.
- **À décider** : signaler le bug à Open Liberty (voir les points ouverts).
- **Documentation publique** : partie « Journaux et traces » dans la page d'exploitation, en français et en anglais, avec sa capture.

### 2026-12-29 : correction de la traduction Google proposée à `lutece-core` (LUT-36897, PR #1009)

- **Même correction que dans `theme-citelibre`**, pour le thème par défaut du core : rien ne part chez Google sans un choix du visiteur. La traduction
  automatique reste possible par une propriété du site, désactivée par défaut.
  Ticket [LUT-36897](https://dev.lutece.paris.fr/bugtracker/issues/36897), [PR #1009](https://github.com/lutece-platform/lutece-core/pull/1009) ouverte par Loris.
- **Testé** : suite complète du core (1557 tests, 0 échec, 1 ignoré) et site jetable avec le thème par défaut, option désactivée puis activée depuis le
  back office. Après un changement de l'option, il faut vider le cache des pages : l'accueil gardait l'ancien réglage.
- Une fois la correction publiée dans le core, retirer la copie de `translation.ftl` dans `theme-citelibre`.
- **Aide publique** : Chrome affiche « Site dangereux » (hameçonnage) sur les pages de GitHub Pages, pas Firefox. Les fichiers en ligne sont identiques à
  ceux du dépôt. Faux positif signalé à Google, réponse attendue.

### 2026-12-29 : plus rien chez Google sans l'accord du visiteur (`theme-citelibre` `a93f155`, `doc` `6c80ba8`)

- **Avant** : le menu de langue du core chargeait Google Traduction sur chaque page, pour tous. Avec un navigateur dans une autre langue que le français,
  la traduction démarrait seule : le nom, le prénom et l'adresse mail d'un récapitulatif partaient chez Google, et la première page restait blanche 3 secondes.
- **Maintenant** (`theme-citelibre`, `macros/components/javascript/translation.ftl`, qui remplace celui du core) : rien n'est chargé depuis Google tant que le
  visiteur n'a pas choisi une langue. Le menu prévient avant le choix. Choisir de nouveau « Français » arrête tout. Google injoignable : la page s'affiche
  tout de suite, sans traduction.
- **Conséquence** : un visiteur anglophone voit les textes de Lutece en anglais, et ceux de la ville dans leur langue d'origine tant qu'il n'a pas choisi « English ».
- **Testé** sur une copie jetable de la démo, supprimée : aucune requête vers Google sans clic (navigateurs anglais, allemand et français, prise de rendez-vous
  jusqu'au récapitulatif), traduction au premier clic, choix gardé d'une page et d'une application à l'autre, retour au français, téléphone, mode sombre.
- Aide publique mise à jour (« Changer de langue »).

### 2026-12-29 : aide publique en français et en anglais (`doc` `0e3a08c`)

- **Huit pages en anglais** dans `doc/site/en/`, mêmes noms de fichiers et mêmes ancres que les pages françaises. Un bouton « EN » / « FR », à côté du
  soleil / lune, ouvre la même page à la même partie. C'est un simple lien : il marche aussi sans JavaScript.
- **Captures refaites en anglais**, sur une copie jetable de la démo (données fictives traduites) et sur un minikube jetable pour le monitoring. Les libellés
  cités sont ceux des applications en anglais.
- **Complété dans les deux langues** : changer de langue (et ce que fait Google), langue des pages de connexion et des mails du compte, langue de l'espace agent
  (« Gestion des utilisateurs », crayon, langue ; réglage propre à chaque application).
- **Vérifié** dans un navigateur, avec l'image nginx de l'aide : liens, ancres, images, bascule, mode sombre gardé, téléphone, sans JavaScript.

### 2026-12-29 : monitoring d'`ops`, étape 1

- **Alveolus `citelibre-monitoring`**, déployé à part dans son propre namespace : Prometheus (15 jours de métriques), Alertmanager (alertes par
  mail), Grafana (quatre tableaux de bord, non publié, mot de passe généré) et les exporteurs (pods, serveur, adresses publiques, MariaDB,
  Elasticsearch, Solr). Droits en lecture seule. Textes en français ou en anglais (`citelibre-monitoring.language`).
- **`packaging`** : `OTEL_SDK_DISABLED=true` retiré du `server.env` de Liberty, il écrasait le réglage du conteneur. La télémétrie reste désactivée
  par défaut dans `ops` (`citelibre.telemetry.disabled`). Les trois images ont été reconstruites en local le
  29/12, et l'envoi des métriques vérifié sur chacune ; publication sur Docker Hub à faire.
- **Défauts d'`ops` trouvés grâce au monitoring, corrigés** : Solr occupait 95 % de sa mémoire autorisée au repos (limite passée de 768 Mo à 1 Go)
  et MariaDB 84 % (de 256 à 512 Mo) ; le job d'initialisation restait bloqué si MariaDB redémarrait pendant un redéploiement.
- **Testé** sur un minikube jetable : installation, redéploiement par-dessus, 14 tests des règles, arrêt réel des trois bases (deux mails clairs,
  les alertes qui en découlent sont retenues). Pas testé : HTTPS, plusieurs serveurs, un vrai serveur de mail.
- **Documentation publique** : partie « Surveiller le site » dans la page d'exploitation.

### 2026-12-29 : parcours de compte en français et en anglais

- **Realm des agents** (`ops` et `demo`) : anglais et français activés, français par défaut, comme pour les usagers. Une démo déjà installée garde
  son ancien réglage : le dump n'est lu qu'à la création de la base.
- **`plugin-oauth2`** : `CallbackHandler` envoie la langue de l'application à Keycloak (`ui_locales`), sauf si l'adresse de connexion la donne
  déjà (`complementary_parameter`) : Keycloak refuse un paramètre envoyé deux fois. Un seul changement pour les usagers et les agents. 53 tests sur 53.
  Ticket [LUT-36674](https://dev.lutece.paris.fr/bugtracker/issues/36674) posté par Loris le 29/12, [PR #30](https://github.com/lutece-platform/lutece-auth-plugin-oauth2/pull/30) ouverte le même jour (`47a57d9`).
- **Ce que la PR apporte** : les applications suivent déjà la langue du navigateur (le menu de langue des usagers ne fait que traduire la page affichée, avec Google), donc Keycloak et
  l'application sont en général d'accord sans elle. Elle compte quand le site est limité à une langue : site en français seul et navigateur en
  anglais, la connexion s'affichait en anglais.
- **Mails** : l'inscription enregistre la langue du compte, qui sert ensuite pour tous ses mails, même si le site est affiché dans une autre langue.
  L'invitation d'un agent suit la langue choisie à la création de son compte dans Keycloak, le français sinon (ajouté à l'aide).
- **Testé** sur un banc jetable, supprimé : realms d'`ops` importés, dump de `demo`, RendezVous avec le plugin corrigé ; connexion d'un usager, d'un
  nouvel agent et de l'administrateur dans les deux langues, inscription, mot de passe oublié, invitation. Thème de connexion : rien à changer.

### 2026-12-26 : page d'exploitation dans la documentation publique

- Nouvelle page `exploitation.html` dans `doc`, pour l'équipe informatique : prévoir, déployer sur Kubernetes, lire les mots de passe, premiers réglages,
  sauvegarder, mettre à jour, préparer une production. Un lien sur l'accueil de l'aide, pas dans le menu des habitants et des agents.
- Vérifiée dans le navigateur (ordinateur, téléphone) ; commande de sauvegarde essayée sur une base MariaDB 10.6 jetable, restauration non essayée.
- README de `ops`, `packaging`, `demo` et `doc` à jour. `AGENTS.md` de `demo` : les royaumes Keycloak ne sont plus partagés avec `ops`.
- Écrit dans la page car non réglé dans `ops` : pas de certificat dans l'Ingress (déploiement en HTTPS pas encore essayé), volumes sur le disque d'un nœud
  (512 Mo pour MariaDB), sauvegardes non automatiques.

### 2026-12-26 : secrets et mots de passe Keycloak générés au déploiement d'`ops`

- **Avant** : `ops` importait une base Keycloak publique, avec les clés privées des royaumes, le secret `moncompte` des deux clients et quatre comptes connus.
- **Maintenant** : base vide. Keycloak crée ses tables et ses clés, puis importe deux royaumes minimaux (`resources/keycloak/realms/`).
  Un Job crée le Secret `citelibre-keycloak-credentials` (deux secrets de clients, deux mots de passe d'administrateur) et ne change jamais une clé existante.
- **Comptes** : plus de compte usager de test. `admin@citelibre.org` reste le premier agent, avec un mot de passe généré à changer à la première connexion.
- **Données conservées, Secret perdu** : au démarrage, Keycloak reprend les nouveaux secrets des clients. Les mots de passe des comptes, eux, ne changent pas.
- **Testé** sur un minikube jetable, supprimé ensuite : installation, réapplication du Job (Secret inchangé), clé supprimée puis recréée, destruction et
  réinstallation sur les données conservées ; connexion agent et usager sur les trois applications avant et après. Envoi de mails non testé cette fois.
- **Pièges** : `kubernetes.default.svc` n'est pas résolu avec `ndots: 2` (utiliser `kubernetes.default`) ; l'import de Keycloak ignore `temporary` sur un
  mot de passe (utiliser `requiredActions`) ; l'attribut `$bundlebeeIgnoredLintingRules` d'un descripteur n'a pas d'effet sur le lint de Bundlebee 2.0.0,
  la règle `read-secret-from-env-var` est donc ignorée dans tout `manifest.json`.
- `demo` garde sa base publique et ses comptes connus : les royaumes d'`ops` n'en sont plus une copie.

### 2026-12-26 : création de compte des usagers, `ops` testé sur un cluster

- **Pourquoi** : Lutece reconnaît un usager par son adresse mail, et Keycloak ne la vérifiait pas. Chacun pouvait s'inscrire avec l'adresse d'un autre.
- **Usagers** (`demo` et `ops`) : adresse vérifiée par mail, mot de passe choisi après la vérification (12 caractères au moins), mot de passe oublié,
  blocage temporaire après 10 erreurs, pages et mails en français (anglais au choix).
- **`ops`, serveur mail** : les applications envoyaient vers `mailpit`, absent hors de la démo. Variables `citelibre.mail.*`, lues au déploiement
  par les applications et par Keycloak.
- **`ops` testé** sur un minikube jetable, deux installations à partir de rien (2 min 15 la première) : page d'accueil, connexion et déconnexion
  usager et agent, bouton « S'authentifier », sur les trois applications. Inscription, mot de passe oublié et invitation d'un agent joués avec un serveur
  mail de test. Pas vérifié : un mail envoyé par une application dans le cluster, un redéploiement par-dessus une installation existante.
- **Aide** (`doc`) : « Créer un compte », « Mot de passe oublié » et, pour l'administrateur, « Créer le compte d'un agent ».
  Pages « Compte » et « Affichage » à part, et bouton soleil / lune dans l'aide : thème du système par défaut, choix partagé avec les applications.

### 2026-12-26 : bouton « S'authentifier » corrigé

- **Cause** : `plugin-mylutece` ajoute `?auth_provider=...` à l'adresse de connexion, qui contient déjà un `?` avec `module-mylutece-oauth2`.
  Le clic menait à `ERROR_UNKNOWN_DATA_CLIENT`. Même défaut dans la portlet de connexion.
- **Chez Lutece** : les deux gabarits corrigés sur `develop`, avec un test qui échoue sans le correctif. Ticket
  [LUT-36413](https://dev.lutece.paris.fr/bugtracker/issues/36413), [PR #48](https://github.com/lutece-platform/lutece-auth-plugin-mylutece/pull/48) ouverte vers `develop`.
- **Chez nous, en attendant** : gabarit du bouton surchargé dans les trois applications et dans `wonsaaga`. Images reconstruites, démo mise à
  jour. Vérifié sur les quatre sites : clic, connexion, retour sur la page de départ.
- Le bouton reste absent après un redémarrage jusqu'à la première connexion (LUT-36368, corrigé chez Lutece, version attendue).

### 2026-12-26 : Keycloak 26.8.4 (failles de sécurité) et branche v8 de WonSaaGa

- **Keycloak 26.3.3 → 26.8.4** dans `demo` et `ops`. Trois points à corriger pour que la mise à jour passe :
  - une seule collation pour la base et ses tables, sinon la migration de la base échoue ;
  - adresse de retour `/*` pour les deux clients : toute adresse du site où Keycloak est servi (`http://localhost*` est refusé depuis 26.6.3).
    Rien à déclarer pour une nouvelle adresse publique ;
  - httpd de `demo` : il envoyait `//realms/...`, que Keycloak refuse désormais (400).
- La ligne « started in » du journal ne prouve rien, elle sort avant la migration de la base : vérifier que le royaume répond 200.
- **Démo mise à jour** avec sa base (4 comptes conservés). Les deux premiers essais avaient échoué et ont été annulés. Vérifié sur RendezVous,
  ServiceEZ, Particip'EZ et WonSaaGa : connexion usager et agent. Vérifié sur RendezVous et ServiceEZ : connexion unique ; sur RendezVous :
  déconnexion complète.
- **Bases initiales régénérées en 26.8.4** (`ops` et `demo`) : aucune migration au premier démarrage. Vérifié avec le vrai script d'init et une
  adresse publique inventée : connexion et retour de déconnexion acceptés, adresses étrangères refusées. Rien n'étant déployé ailleurs
  (info de Loris), pas de procédure pour une base existante. `ops` pas encore déployé sur un cluster.
- **`wonsaaga`** : branche locale `migration-v8`, site d'Accra repris sur la base de Particip'EZ v8, avec son logo et ses images.
  Testé : accueil clair et sombre, formulaire avec carte, connexion usager et agent.

### 2026-12-25 : corrections dans `demo`, `ops` et la documentation

- **`demo`** : mails de RendezVous envoyés toutes les 60 s au lieu d'une fois par jour, logo de Particip'EZ dans les messages du back office
  (il désignait une image retirée du thème v8). Corrigé dans les dumps et dans la démo en marche. ServiceEZ part d'une base vide : son
  intervalle est à régler dans le back office après l'installation, tant que LUT-36362 n'est pas publié.
- **`ops`** : page d'accueil à la racine du site, demandée par Loris « comme pour la démo, pour l'instant ». Page statique servie par un petit
  nginx (`citelibre-home`), sans droits root. Un service qui ne répond pas est signalé comme indisponible.
  Vérifié : `lint` et `process` de Bundlebee, puis la page générée dans un conteneur avec les mêmes restrictions, clair, sombre et mobile.
  Pas encore déployée sur un cluster.
- **`packaging`** : `AGENTS.md` et `dependencies.md` réécrits pour la v8 (BOM, starters, Liberty). Le workflow de publication accepte les
  versions beta (`rendezvous-3.0.0-beta-01`), qu'il refusait.

### 2026-12-25 : Maven 3.9 demandé par `packaging`

- Maven 3.6.3 ne construit plus la v8 : `lutece-maven-plugin` 7.2.1 échoue (`NoSuchMethodError`). La CI et le README le demandaient encore.
- CI (`maven.yml`, `docker.yml`) en 3.9.12, README et `AGENTS.md` corrigés. Le `pom.xml` exige `[3.9,4.0.0)`, comme le parent de Lutece.
- Vérifié sur RendezVous : 3.9.12 construit, 3.6.3 est refusé dès le début avec un message clair. Java reste en 21.

### 2026-12-25 : bouton clair / sombre pour les usagers

Demandé par Loris, pour `demo` et `ops`.

- Le core 8.1 fournit ce bouton, il était seulement éteint (`portal.theme.site_property.menu.user.themes.switch.checkbox`). Choix proposés :
  clair, sombre, auto. Le choix est gardé dans le navigateur ; sans choix, le site suit le réglage de l'appareil.
- **`theme-citelibre`** : un changeset l'allume sur les bases neuves. Script du thème aligné sur celui du core 8.1, l'ancien bouton qu'il
  contenait ne servait plus. Dans le menu, le choix actif était écrit en blanc sur blanc : corrigé, avec la règle du core.
- **Dumps** : allumé dans `demo` (RendezVous, Particip'EZ) et `ops` (RendezVous). Le README d'`ops` dit comment le retirer dans le back office.
- **Documentation utilisateur** : nouvelle rubrique « Passer en mode clair ou sombre », deux captures refaites.
- **Vérifié** : trois applications, ordinateur et téléphone, appareil en clair et en sombre, choix gardé après rechargement, aucune erreur
  JavaScript. Bases neuves de ServiceEZ et Particip'EZ : bouton allumé. Démo mise à jour, données gardées.
- **Pas testé** : `ops` sur un cluster.

### 2026-12-25 : démo passée en beta-05, documentation vérifiée

- Démo mise à jour sur place, avec ses données : sauvegarde des trois bases, scripts de rattrapage de RendezVous et Particip'EZ, puis images
  beta-05. Liquibase est passé sans échec ; même nombre de lignes dans toutes les tables métier.
- Au démarrage, Liquibase signale des scripts non joués parce qu'ils visent la version déjà installée. Vérifié : colonnes et tables présentes,
  aucun ancien code HTML à nettoyer dans les données. Avertissements sans conséquence ici, à revérifier sur chaque base existante.
- Vérifié à l'écran : accueil des usagers, connexion des agents et liste des formulaires dans les trois applications.
- Aide `/aide/` reconstruite (elle datait d'avant les nouvelles captures). Le site public est identique aux sources.
- README de `demo` : ServiceEZ n'est plus noté comme incomplet.
- Reste : le logo de Particip'EZ dans la base de démo désigne une image retirée du thème v8 (`ama-logo-min.png`), visible sur les messages
  du back office ; `AGENTS.md` et `dependencies.md` de `packaging` décrivent encore la v7.

### 2026-12-25 : deux autres PR fusionnées chez Lutece

- Fusionnées dans la nuit du 24 au 25 : mails de workflow (LUT-36362, `lutece-core` #1008) et envoi automatique des rendez-vous vers
  Elasticsearch (LUT-36374, `module-elasticdata-appointment` #9). Quatre PR sur onze le sont maintenant.
- Pas encore publiées : rien à changer dans CiteLibre, les contournements restent (démon des mails toutes les 60 s, indexation
  complète à la main).

### 2026-12-24 : passage aux starters 8.0.0-beta-05 (core 8.1)

Demandé par Loris, directement sur les branches v8.

- **`packaging`** : BOM et starters 8.0.0-beta-05, parent 8.1.0. Le BOM gère la version des starters, deux déclarations en moins.
  - `config.properties` : nouveaux réglages du core 8.1 (vidéos autorisées, contrôle des macros, TLS du serveur de mail). Invitations de
    calendrier en `method=REQUEST`, valeur du core, au lieu de `CREATE`.
  - Surcharges retirées, devenues inutiles : `page_template4.html` (RendezVous) et `conf/plugins/search-solr.properties` (Particip'EZ).
  - `plugin-carto` 2.0.1-SNAPSHOT, construit en local : la 2.0.0 ne marche pas avec le core 8.1.
- **`theme-citelibre`** : le core 8.1 échappe les valeurs dans les gabarits. Variables, pied de page, étapes et Matomo réécrits comme dans le
  thème du core ; icônes Tabler à leur nouvelle place. Le thème demande maintenant le core 8.1. Aspect inchangé.
- **Dumps de `demo` et d'`ops`** : celui de RendezVous avait des retards hérités de la v7, tolérés par la beta-04 et refusés par la beta-05.
  150 tables MyISAM converties en InnoDB, colonnes `file_key` et `file_store`, deux tables ajoutées. Avec la beta-04, une question
  personnalisée dans un formulaire de rendez-vous aurait échoué à l'enregistrement (la démo n'en a pas).
  Particip'EZ : deux couches désignaient un pictogramme absent du dump, références vidées ; titres décodés.
- **Documentation utilisateur** : 20 captures refaites, les écrans des agents ayant changé (liste des réponses, fiche, création d'un formulaire).
  Deux consignes corrigées : le planning s'ouvre en cliquant sur le nom du motif, l'historique est sous les actions.
- **Vérifié** :
  - mise à jour des trois bases de la démo (copies, avec leurs données) : aucun échec, mêmes tables et colonnes qu'une base neuve ;
  - trois bases vides (334, 506 et 412 changesets) et les trois dumps corrigés : aucun échec ;
  - rendez-vous de bout en bout avec son mail, signalement avec carte et photo, traitement par l'agent, tableau de bord Kibana ;
  - toutes les rubriques du BO des trois applications, environ 520 écrans, sans erreur d'affichage ;
  - aspect comparé à la beta-04 : clair, sombre, mobile.
- **Pas testé** : déploiement sur un cluster avec `ops`, question personnalisée dans un formulaire de rendez-vous, démarche ServiceEZ
  remplie par un usager.
- La beta-05 ne contient pas les correctifs fusionnés le 24/12 (`lock_date`, bouton de connexion) : contournements gardés.
  L'export PDF reste exclu (LUT-36018 corrigé après la 2.1.0-beta-01 de formstopdf).

### 2026-12-24 : premières PR fusionnées chez Lutece

- Fusionnées par l'équipe Lutece après relecture (correctif confirmé, tests unitaires OK) : `lock_date` (LUT-36338) et bouton de connexion (LUT-36368).
  Les tickets restent « In Review » : l'équipe doit encore les vérifier sur son banc de test.
- Versions cibles posées sur quatre tickets : 36338, 36362, 36368 et 36374.
- L'équipe a ouvert deux tickets voisins des nôtres : [LUT-36405](https://dev.lutece.paris.fr/bugtracker/issues/36405), même défaut d'indexation que LUT-36374 dans
  `module-elasticdata-forms` (utilisé par Particip'EZ), et [LUT-36367](https://dev.lutece.paris.fr/bugtracker/issues/36367), mails en attente
  quand le serveur SMTP est injoignable.
- Rien à changer dans CiteLibre pour l'instant : les contournements restent jusqu'à la publication.

### 2026-12-23 : page d'accueil de la démo

- Demande de Loris : l'aligner sur le thème CiteLibre. Mêmes couleurs, police et bandeau, clair et sombre, plus aucun fichier chargé d'Internet.
- Les services d'abord, avec un accès usager et un accès agent ; ServiceEZ, qui manquait, est ajouté ; comptes de démo affichés.
- Un service arrêté est signalé avec la commande pour le lancer. Avant, la page annonçait toujours « All systems operational ».

### 2026-12-23 : documentation utilisateur dans un conteneur optionnel

- Demande de Loris : une doc pour les utilisateurs, déployée au choix, dans son propre dépôt : [citelibreorg/doc](https://github.com/citelibreorg/doc).
- Cinq pages HTML (rendez-vous, signalements, démarches, espace agent), captures prises sur la démo, image nginx sans droits root,
  servie sur `/aide/`. Scripts : aperçu, construction, démo, Kubernetes.
- Dans `demo`, le httpd garde le chemin `/aide` et la carte du portail, affichée seulement si la doc répond.
- Publiée aussi sur https://citelibreorg.github.io/doc/. Chrome l'a signalée comme dangereuse le soir même, sans doute à tort : capture de la
  page de connexion retirée, signalement à faire à Google.
- Vérifié : pages en clair, sombre et mobile, liens, aucun appel externe, ajout et retrait dans la démo, déploiement et retrait sur un
  minikube jetable (règles de sécurité `restricted`).

### 2026-12-23 : Elasticsearch et Kibana dans `demo`

Démo complète lancée avec les trois applications.

- RendezVous : 39 rendez-vous, 46 étapes, 3 182 créneaux envoyés ; tableau de bord affiché dans le BO, chiffres justes (32 à venir, 6 passés, 1 annulé).
  Particip'EZ : réponses envoyées. ServiceEZ n'embarque pas ce module.
- Corrigé dans `demo` :
  - `kibana/init.sh` n'était lancé par rien et appelait une mauvaise adresse : service `init-kibana` ;
  - `KIBANA_URL` sans le préfixe `/kibana` ;
  - tableau de bord préimporté dans RendezVous (`04-demo-kibana.sql`) ;
  - période par défaut de 15 minutes, portée à un an avant et après ; plus de statistiques envoyées à Elastic ;
  - cadre vide dans le BO : la v8 exige l'en-tête `Cross-Origin-Embedder-Policy`, ajouté par le httpd.
- Corrigé dans `packaging` : **rôles du premier administrateur**. La v8 n'en gardait que trois sur dix. Sans `workflow_manager`, un agent
  ne pouvait pas traiter un rendez-vous ; sans `kibana_dashboards_manager`, il ne voyait aucun tableau de bord.
- Icônes ajoutées aux actions de rendez-vous de la démo : la v8 n'affiche que l'icône, les boutons étaient vides. Traitement vérifié jusqu'au
  bout : « Rendez-vous honoré », état changé, mail reçu. Sur la fiche, le nom de l'action n'apparaît pas au survol (il apparaît dans la liste).

### 2026-12-23 : mise en page du thème CiteLibre

- Demande de Loris : rendre le thème plus agréable **sans changer la charte des couleurs**. Police inchangée aussi.
- Tout est dans `css/_citelibre.css` (`theme-citelibre`), chargé en dernier. Il n'utilise que les variables de couleur du thème.
- Bandeau plus court avec les immeubles du logo au trait, article d'accueil en colonne lisible, titre et libellés de formulaire lisibles,
  zone de photo unique, bouton principal plein, pied de page aligné, messages d'erreur en 14 px au lieu de 10.
- Vérifié en clair : accueil et formulaire de Particip'EZ (erreur, récapitulatif), parcours RendezVous jusqu'à la validation, accueil ServiceEZ.
  Vérifié aussi en sombre et sur mobile pour l'accueil et un formulaire.
- Mode sombre : le thème n'y définit pas de couleur principale, les boutons principaux restent en contour. Laissé tel quel.
- Corrigé au passage : barre de défilement horizontale dans le formulaire de RendezVous,
  et loupe de la recherche d'adresse, qui était un carré blanc en mode sombre.
- Ajout d'une photo essayé par Loris dans Chrome avec la nouvelle zone : fonctionne.

### 2026-12-23 : fond de carte bloqué par OpenStreetMap

- Vu par Loris dans Chrome : « Access blocked » (403). OpenStreetMap exige l'en-tête `Referer`, et le core envoie `Referrer-Policy: no-referrer`.
- Corrigé avec `strict-origin-when-cross-origin`, qui ne transmet aux autres sites que l'adresse du site, pas la page :
  - dumps de `demo` (RendezVous, Particip'EZ) et d'`ops` (RendezVous) ;
  - `init_db_carto_osm.sql` dans `citelibre-participez`, pour une base créée par Liquibase, comme dans `ops`.
- Adresse des tuiles passée en `https` au même endroit.
- Vérifié avec le dump de `demo` (Chrome et Firefox : carte affichée) et sur une base vide (script exécuté, bon en-tête).
- ServiceEZ non modifié : pas de carte utilisée aujourd'hui.

### 2026-12-23 : envoi de photo dans Particip'EZ

Site v8 jetable avec le dump de `demo` et son Keycloak, signalement déposé par requêtes HTTP.

- Photo de 1600 x 1200 : signalement enregistré, fichier stocké identique, affichée en taille réelle à l'agent dans le détail de la réponse.
- Refusés par le serveur, avec un message : un texte, un faux PNG, une image de plus de 3 Mo, une deuxième photo.
- La position GPS contenue dans la photo est conservée : l'agent qui la télécharge peut la lire.
- **Défaut** : deux usagers qui envoient une photo à moins de 2 s d'écart, le second reçoit une erreur 500. Le core limite les envois
  par adresse IP (`lutece.upload.dosguard.minInterval`), et Liberty donne l'adresse du proxy, la même pour tous.
  Corrigé : `<remoteIp/>` dans le `httpEndpoint` de `runtime/liberty/server.xml`, commun aux trois applications.
  Vérifié derrière un vrai nginx : deux machines envoient en même temps, une même machine reste freinée, même si elle annonce
  une fausse adresse. Reste une limite : des usagers qui partagent une adresse publique (mairie, opérateur mobile) peuvent encore se gêner.
- Zone de dépôt testée par Loris dans Chrome : photo ajoutée avec sa vignette, message quand la limite d'un fichier est atteinte.
- Pas testé : « Post-fix photo » côté agent.

### 2026-12-23 : déploiement complet d'`ops` avec les dernières corrections

- Alvéole `citelibre` entière sur un minikube jetable : 80 s, trois applications démarrées, 284 changesets sans échec. Cache du
  datastore, thème sombre, index Solr et correctifs de la carte présents.
- Usager (`citelibre_frontoffice`) : connexion, retour à l'accueil, passage entre les trois applications sans nouvelle
  connexion, déconnexion partout. La première page après la déconnexion affiche encore le nom de l'usager, pas les suivantes.
- Agent (`citelibre_backoffice`) : connexion au BO de RendezVous, puis des deux autres sans nouvelle saisie.
- Trouvé : bouton de connexion absent après un redémarrage (voir les points ouverts).
- Toujours pas de serveur de mail : `mailpit` est introuvable dans `ops`.
- Le cluster ne démarrait pas au début : limite `fs.inotify.max_user_instances` atteinte. Ajouté au README d'`ops`.

### 2026-12-23 : thème sombre lisible (`theme-citelibre`, `develop_core8`)

- Alertes, notifications et badges avaient un contraste de 1,0 à 1,1 en thème sombre, dont la confirmation d'envoi d'un
  formulaire. Fonds foncés et accents plus clairs : 5,9 au minimum (seuil : 4,5). Statuts et étiquettes de recherche aussi.
- Vérifié sur une page d'essai et sur deux vraies pages de Particip'EZ. Le thème clair n'est pas modifié.
- Images de RendezVous et ServiceEZ reconstruites avec ce thème et ouvertes en sombre. Trouvé et corrigé sur le calendrier de
  RendezVous : texte presque noir sur les badges verts et bleus (3,4), blanc maintenant (4,5).
- À décider : en thème **clair**, titres d'alertes, statuts et badge principal sont entre 2,9 et 4,3, sous le seuil
  d'accessibilité. Cela touche aux couleurs de la charte.

### 2026-12-23 : recherche d'adresse de la carte

- `module-cartography-solr`, LUT-36366, PR #16 : la recherche d'adresse, les messages d'erreur et le bouton de la carte
  marchent sans jQuery. Les 7 fichiers introuvables ne sont plus demandés. Testé dans un navigateur.
- Le service d'adresses configuré ne couvre que la France : sans effet utile sur la démo (Accra), suffisant pour une ville
  française. À choisir le jour où une ville hors de France utilisera Particip'EZ.
- L'image Particip'EZ se construit avec les PR #14, #15 et #16 réunies. Tests rejoués sur un site jetable : bulles, page
  carte, recherche d'adresse au navigateur, 20 demandes sur 20 bien affectées, plus aucun fichier en 404.
- Trouvé en passant : en thème sombre, les alertes de `theme-citelibre` étaient illisibles (texte blanc sur fond clair).
  Corrigé le même jour, voir l'entrée suivante.

### 2026-12-23 : infobulles de la carte

- `module-cartography-solr`, LUT-36365, PR #15 : une requête Solr par couche au lieu de deux par signet et par point.
  Bulle à 3 signets : 100 points en 0,2 s au lieu de 2,0 s ; 1 000 points en 0,3 s au lieu de 7,1 s.
- Corrigé en même temps : signets vides quand le nom du site contient un espace (cas de Particip'EZ), carte cassée par un
  guillemet dans une bulle.
- L'image Particip'EZ se construit avec les PR #14 et #15 réunies. Sur un site jetable : bulles, création d'un objet depuis
  la page carte et 20 demandes sur 20 bien affectées.

### 2026-12-23 : mesures de performance de la carte

- Mesures sur Particip'EZ v8, banc jetable supprimé ensuite. Résultats et priorités dans [ETUDE-CARTO.md](ETUDE-CARTO.md).
- Première cause de lenteur, hors carte : le cache du datastore est désactivé dans les dumps de RendezVous et de
  Particip'EZ. L'activer divise le temps des pages par 4 à 5. Activé dans les trois dumps v8 (`demo`, `ops`), testé sur les
  deux applications. À vérifier chez le client.
- Pour la carte : les bulles à signets (2 requêtes Solr par signet et par point) et la réindexation complète à chaque
  objet créé.

### 2026-12-23 : Particip'EZ, demandes hors zone

- Un point hors des zones, ou l'absence de point, donnait une erreur 500 et la demande n'aboutissait pas.
- Cause : en v7, l'affectation automatique sans unité trouvée écrivait une erreur dans les logs et continuait. En v8, elle
  refuse l'action, choix de l'équipe Lutece (LUT-36138). Pas de correctif à demander.
- Correction dans le dump de `demo`, sans code : 22 règles ajoutées à la fin de la tâche 8, une par type de problème, vers
  « Client Service Unit ». La question « Entity assigned » reste vide dans ce cas, comme en v7.
- Un nouveau type de problème demandera sa règle. `ops` démarre sur une base vide : rien à changer, mais prévoir cette
  unité par défaut en créant le workflow. Même point ajouté à [REPRISE-BASE-V7.md](REPRISE-BASE-V7.md).
- Essai écarté : poser l'unité par défaut avant les tâches carto (tâche « valeurs liées »). Les deux valeurs s'ajoutent et
  l'unité par défaut l'emporte, même en zone.
- Tests sur un banc jetable supprimé ensuite, ancien et nouveau dump côte à côte : 22 types en zone et hors zone (44/44),
  22 types sans position (22/22), 20 zones (20/20). Écran de configuration de la tâche non ouvert dans le navigateur.

### 2026-12-23 : Solr d'`ops`

- L'index `citelibre` n'était jamais créé : il l'est au premier démarrage, avec la configuration de `demo`.
- Le volume était monté sur `/usr/share/solr/data` : il l'est sur `/var/solr`, l'index survit à un redémarrage.
- Solr et Elasticsearch utilisaient le même dossier de la machine hôte : Solr a le sien. Un cluster déjà déployé doit
  supprimer l'ancien volume Solr avant de redéployer (procédure testée, dans le README d'`ops`).
- Test sur minikube jetable, avec les données de démo chargées pour l'occasion : 20 zones indexées, toujours là après la
  suppression du pod Solr, 22 demandes Particip'EZ sur 22 bien affectées. Tout a été supprimé ensuite.

### 2026-12-23 : Particip'EZ en v8 dans `ops`, surcharge des paramètres

- Particip'EZ : image `2.0.0-beta-01-SNAPSHOT`, sondes `/health`, base **vide** comme ServiceEZ. Le dump v7
  (`00-init.sql.gz`, données de démo d'Accra) est retiré : `ops` est la production.
- Surcharge : `-D<paramètre>=…`, documenté dans le README, ne marchait pour aucune valeur de `default.properties`
  (adresse publique, mots de passe, secrets, namespace) : le plugin Bundlebee donne la priorité au fichier importé. Les
  valeurs par défaut sont maintenant des propriétés du `pom.xml`. Rendu par défaut identique, surcharge vérifiée.
- Test sur minikube jetable (kubeconfig séparé) : 218 tables, aucun échec Liquibase, connexion BO Keycloak, écrans
  formulaires, workflow, carte et entités. RendezVous et ServiceEZ pas redéployés. Tout a été supprimé ensuite.

### 2026-12-23 : Particip'EZ en v8 dans `demo`

- Image `2.0.0-beta-01-SNAPSHOT`, variables et compose alignés sur RendezVous. `sql/00-init.sql` est la base v7 reprise en
  v8 (images en hexadécimal), avec les droits v8, la carte centrée sur Accra et le démon de mail à 60 s.
  `01-auth-database.sql` et `02-auth-keycloak.sql` supprimés.
- Lanceurs `citelibre.sh` et `citelibre.ps1` : `--lite` garde Solr pour Particip'EZ (zones de la carte).
- `packaging` corrigé : le BO utilisait le serveur Keycloak des usagers. Conf OAuth2 BO alignée sur RendezVous.
- Tests avec `./citelibre.sh start participez --lite` : connexion FO (nom, prénom et e-mail préremplis), demande envoyée,
  unité affectée, accusé de réception dans Mailpit, passage automatique à l'état suivant ; connexion BO, 12 écrans sans
  erreur, demande traitée par un agent et mail de clôture. Tout a été supprimé ensuite.
- Pas testé : `citelibre.ps1`, Elasticsearch et Kibana, envoi de photo, déconnexion.

### 2026-12-23 : Particip'EZ en v8 (`packaging`)

- Profil `participez` : `forms-starter`, 13 extras du BOM, modules carto en versions fixées. Core du BOM
  (8.0.2-beta-05). Image `packaging-participez:2.0.0-beta-01-SNAPSHOT`. `plugin-archive` n'est plus nécessaire.
- Avant de construire, installer en local (`mvn install`) : `module-cartography-solr` (fork `lobtx`,
  branches `LUT-36363-map-page-index-created-object`, `LUT-36365-map-popup-one-request` et
  `LUT-36366-map-without-jquery` fusionnées en local, sans conflit, tant que les PR #14, #15 et #16 ne sont pas intégrées),
  `module-forms-cartography` (branche `LUT-36352-sql-runafter` du fork) et `module-workflow-forms-carto-unittree`
  (`migration-v8` du fork), en plus du thème et de `plugin-adminauthenticationoauth2`.
- Conf reprise de ServiceEZ, avec trois différences : `conf/plugins/search-solr.properties` complet (contourne
  LUT-36351), `solr.indexer.page.enable=true` et indexation complète (sinon les zones ne sont pas indexées).
- Supprimés : runtime Tomcat, contextes Spring, XSL et gabarits v7 (menu, pied de page, logo AMA, fil d'Ariane, couleurs
  vertes, carte centrée sur Accra). Le site prend le thème CiteLibre v8. À décider : refaire ou non cet habillage.
- Tests, sur un banc jetable supprimé ensuite (MariaDB 10.6, Solr 9.1.1) :
  - base vide : 218 tables, 117 changesets, aucune erreur ;
  - reprise du dump v7 : 126 changesets, aucun échec, rien de rejoué au redémarrage, données gardées ;
  - formulaire réel avec le workflow complet : 20 zones sur 20 affectées à la bonne unité, et parcours fait au
    navigateur (point placé sur la carte, récapitulatif, envoi).
- Pas testé à ce stade : Keycloak, champs du compte usager, mails (voir l'entrée `demo` du même jour), Elasticsearch.
- Constats :
  - hors de toute zone, l'usager a une erreur 500 (corrigé dans le dump, voir l'entrée « demandes hors zone ») ;
  - (corrigé, LUT-36366) la carte v8 utilise encore jQuery, absent du core v8 : recherche d'adresse et bouton de réduction inactifs (la v7
    de Particip'EZ les masquait) ;
  - bugs à signaler : 7 fichiers JS et CSS en 404 demandés par la page de la carte et l'autocomplétion d'adresse.

### 2026-12-23 : correctifs de `plugin-carto` et `module-forms-cartography` (D4)

- `module-forms-cartography` : script SQL déplacé dans le dossier du module, `runAfter:forms` (règles de LUT-33257),
  `logicalFilePath` et précondition. Ticket
  [LUT-36352](https://dev.lutece.paris.fr/bugtracker/issues/36352), [PR #5](https://github.com/lutece-platform/lutece-form-module-forms-cartography/pull/5) ouverte.
- `plugin-carto` : suppression de `search-solr.properties`. Ticket
  [LUT-36351](https://dev.lutece.paris.fr/bugtracker/issues/36351), [PR #12](https://github.com/lutece-platform/lutece-tech-plugin-carto/pull/12) ouverte.
- Testés ensemble sur un site v8 jetable (BOM 8.0.0-beta-04) : installation sur base vide, redémarrage, base existante,
  indexation Solr des 20 zones, 22 demandes sur 22 bien affectées. Rien n'a été retouché à la main dans le site.
- Les mêmes défauts
  existent en v7 (`develop_core7`), non traités.
- Reste à demander à l'équipe Lutece : publier `module-cartography-solr` 2.0.1 (LUT-33273) et les deux correctifs.

### 2026-12-23 : `module-workflow-forms-carto-unittree` migré en v8 (D2)

- D2 tranchée : le module est migré (contribution à `lutece-platform`), le workflow de Particip'EZ ne change pas.
- Fork `lobtx`, branche `migration-v8`, version 2.0.0-SNAPSHOT : CDI, jakarta, Liquibase, gabarit BO. Pas de changement
  de schéma. Copies inutilisées de classes de `module-workflow-forms` supprimées.
- Bugs corrigés : configuration partagée entre administrateurs, suppression de la configuration en erreur, position d'un
  autre dossier utilisée quand il n'y en a pas, seul le dernier polygone d'une couche testé.
- Tests : 5/5 (HSQLDB), script SQL joué sur MariaDB 10.11, `verify-migration` 77/78 sans échec.
- Test réel sur un site v8 jetable (BOM 8.0.0-beta-04, MariaDB 10.6, Solr 9.1.1) avec le formulaire, le workflow et les 20
  zones de Particip'EZ : 22 demandes envoyées par le FO, unité attendue dans les 22 cas ; écran de configuration vérifié.
- Hors de toute zone, la tâche n'affecte rien et la tâche suivante du workflow de Particip'EZ (affectation automatique
  d'une unité) échoue : « The target unit does not exist », l'usager voit une erreur 500. Corrigé dans le dump le même jour.
- D4 : trois défauts des modules carto 2.0.0 empêchent de les reprendre tels quels, voir [ETUDE-CARTO.md](ETUDE-CARTO.md).
- La performance (une requête Solr par zone) reste dans [ETUDE-CARTO.md](ETUDE-CARTO.md).

### 2026-12-23 : étude cartographie (D2, D4), première lecture du code

- Six dépôts carto de `lutece-platform` clonés dans `~/temp/carto`, lus en v7 et en v8. Constats, défauts et suite dans
  [ETUDE-CARTO.md](ETUDE-CARTO.md). Rien n'est mesuré à ce stade.
- La 2.0.0 (v8) garde les mêmes causes de lenteur que la 1.0.1 : la reprendre telle quelle ne règle rien.
- Attendu de Loris : écrans lents selon le client et volumes de données.

### 2026-12-18 : LUT-36018 fermé

- [LUT-36018](https://dev.lutece.paris.fr/bugtracker/issues/36018) (Liquibase rejoue
  `update_db_workflow-formspdf-2.0.1-2.0.2.sql` au deuxième démarrage, colonne en double) : reproduit,
  corrigé sur `develop` le 16/12 (`plugin-liquibase` `985824d`, `module-workflow-formstopdf` `f9faf31`),
  validé le 17/12 sur MariaDB 11.8, fermé, version cible 2.1.0. Suite : LUT-36179 pour les gardes
  `information_schema` sous HSQLDB (sans effet sur MariaDB).
- Le correctif n'est pas encore dans une beta publiée : on garde le contournement (module exclu de
  ServiceEZ) jusqu'aux prochaines betas.

### 2026-12-18 : PR de migration v8 de `plugin-adminauthenticationoauth2`

- [PR #4](https://github.com/lutece-platform/lutece-auth-plugin-adminauthenticationoauth2/pull/4)
  « [v8] migrate to Lutece 8 », ouverte le 11/12 de `lobtx:migration-v8` vers `develop` du dépôt
  officiel ; elle pointe sur `1a74652` (dernier commit local). Reste : revue, fusion et publication.

### 2026-12-12 (nuit) : `ops` complet avec des images locales

Décision de Loris : `ops` déploie des images construites en local ; les releases v8 sur Docker Hub
viendront après.

- **ServiceEZ** ajouté (image v8 `2.0.0-beta-01-SNAPSHOT`) : ConfigMap reprise de `demo` (serveur et
  client OAuth2 du BO, attributs Keycloak, compte `admin@citelibre.org` administrateur à la première
  connexion), base vide créée par Liquibase (`00-init.sql` réduit à un commentaire, un fichier `.sql`
  étant requis par dossier), sondes `/health`, chemin `/citelibre-serviceez` dans l'ingress ;
- **Particip'EZ** reste en v7 (`1.0.0`, construite depuis `main` de `packaging`) ;
- **`3_deploy.sh`** charge par défaut les trois images locales dans minikube et s'arrête si l'une
  manque, en rappelant la commande de build ; `CITELIBRE_IMAGES` remplace la liste (vide : rien) ;
- README, `AGENTS.md`, `4_expose.sh` et descriptions de placeholders à jour.

Test sur un profil minikube jetable, par `3_deploy.sh` lui-même (`MINIKUBE_PROFILE=citelibre-v8-test`) :
les trois images chargées, `bundlebee:apply@k8s` OK, trois pods prêts sans redémarrage (RendezVous
10 s, ServiceEZ 14 s, Particip'EZ 13 s ; 161, 182 et 257 tables). Connexion BO Keycloak sur les trois
applications (SSO), connexion FO sur ServiceEZ. Profil, images et `target/` supprimés ensuite ; Docker
revenu à l'état d'avant.

Vu en passant : après une connexion FO lancée directement par
`servlet/plugins/oauth2/callback?data_client=authData`, ServiceEZ redirige vers `servlet/Portal.jsp` (404) ;
l'utilisateur est pourtant connecté. Sans page d'origine, la redirection est relative au servlet.

### 2026-12-12 (soir, fin) : `ops` en v8 pour RendezVous, testé sur minikube

Sur `ops` / `migration-v8`, RendezVous passe à l'image v8 (repris de `demo`) :

- ConfigMap : `PORTAL_SERVERNAME` / `PORTAL_DBNAME` au lieu de `PORTAL_URL`, adresses userinfo en
  `..._DATACLIENT_ADMINAUTHDATA_...` et `..._DATACLIENT_AUTHDATA_...`, variables
  `MYLUTECE_OAUTH2_SERVER_*` / `CLIENT_*` supprimées, `&amp;` → `&` ; les adresses Keycloak gardent
  le préfixe `/keycloak` d'`ops` ;
- image `3.0.0-beta-01-SNAPSHOT` par défaut, sondes `/health/ready` et `/health/live` ;
- SQL : dump v8 de `demo` (sans données de démo), `02-auth-keycloak.sql` supprimé ;
- MariaDB partagée avec `--explicit-defaults-for-timestamp=ON`, par un nouveau placeholder
  `database.args` du modèle de base de données ;
- `AGENTS.md` et l'exemple de `3_deploy.sh` à jour.

Incident de branche : le commit de réparation de `main` (`6509608`, fichiers Particip'EZ oubliés dans
`56487ed`) a aussi pris ces modifications, alors non commitées. `main` les annule par `88873f9`, qui
remet les fichiers de `56487ed` et garde ceux de Particip'EZ ; `migration-v8` est rebasée dessus.

Test : profil minikube jetable `citelibre-v8-test` (le profil `minikube` de Loris contient un
déploiement v7 avec ses données : un déploiement v8 dessus aurait démarré sur la base v7 sans reprise).
Image chargée, `bundlebee:apply@k8s` OK. RendezVous démarre en 9 s ; 161 tables, 93 changesets
enregistrés, `lock_date` nullable, option MariaDB active. BO : connexion Keycloak `admin@citelibre.org`,
43 plugins, aucun formulaire (pas de données de démo). FO : connexion Keycloak `test@citelibre.org`
par `servlet/plugins/oauth2/callback?data_client=authData`. Profil supprimé ensuite, image et `target/`
retirés.

Constats, sans lien avec ces modifications :

- Particip'EZ ne démarre pas : l'image `citelibre/packaging-participez:1.0.0` (défaut sur `main`)
  n'existe pas sur Docker Hub (`pull access denied`) ;
- les mails partent vers `mailpit:1025` (`config.properties` de `packaging`, déjà en v7), absent d'`ops` ;
- la page de connexion FO (`page=mylutece&action=login`) n'affiche pas de bouton Keycloak (non vérifié
  en v7) ;
- Solr renvoie une erreur de type MIME à l'indexation.

### 2026-12-12 (soir, fin) : branche `migration-v8` dans `ops`

Branche créée depuis `main` (`56487ed`, avec l'upgrade Bundlebee 2.0.0 et le déploiement Particip'EZ v7)
et poussée par Loris. Seul commit pour l'instant : `e0eb92f`, lien du `README.adoc` vers
[REPRISE-BASE-V7.md](REPRISE-BASE-V7.md). Ce lien n'est pas sur `main` : `main` reste aligné sur
`origin/main`.

### 2026-12-12 (soir) : procédure de reprise d'une base v7 documentée

[REPRISE-BASE-V7.md](REPRISE-BASE-V7.md) décrit la reprise pour un site en production : relever les
versions v7, premier démarrage v8, remise des versions v7, second démarrage, vérifications. Les versions
v7 ne sont écrites nulle part dans la base : un script les lit dans le webapp v7 (descripteurs de plugins,
jar du core) et produit le SQL. Il remplace la liste écrite à la main pour le test de RendezVous.

Vérifié en construisant hors ligne les trois webapps v7 (branche `main`, worktree jetable dans `~/temp`,
supprimé ensuite) : pour RendezVous, le SQL produit donne les mêmes versions que celui du test (core
`7.1.7-beta-01`, appointment `3.0.8`, workflow `6.0.9-beta-01`…), et sa suppression des clés v8 absentes
du webapp v7 vise les mêmes composants (`appointment-importer`, thème `citelibre`), `xmltransformer` étant
gardé. La reprise elle-même n'a pas été rejouée. Pas de doc dans `ops` pour l'instant : le dépôt a des
modifications en cours d'une autre session.

### 2026-12-12 (fin) : logos d'en-tête et de pied de page du thème v8

`_theme.ftl` (`develop_core8`) testait `dskey(...)!'défaut'`, mais `dskey` renvoie « DS Value Missing »
et non null : en-tête `<img src="DS Value Missing">`, pied de page vide (clé présente mais vide). Le
thème teste maintenant la clé comme le thème `lutece` du core (vide ou absente → défaut) :

- en-tête : logo CiteLibre `images/logo-pack-dark.min.svg`, bleu marine sur l'en-tête blanc, blanc en
  mode sombre (règle existante de `dark-theme.css`). Le fond blanc opaque du SVG est retiré, sans quoi
  le mode sombre affichait un rectangle blanc ; ce fichier ne sert qu'ici dans le thème (Keycloak a sa
  propre copie dans `demo` et `ops`) ;
- pied de page : logo Lutece `themes/skin/citelibre/images/logo.png`, celui du lien « - LUTECE » du pied
  de page du core.

Testé sur la plateforme `demo` (RendezVous, modes clair et sombre). Touche aussi les installations
neuves (ServiceEZ).

### 2026-12-12 (fin) : dump de démo RendezVous v8, testé sur la plateforme `demo`

- **Dump** : `demo/citelibre-rendezvous/sql/00-init.sql` est désormais une base Lutece 8. Produit par la
  procédure de reprise à partir du dump v7 et de `02-auth-keycloak.sql`, mais sans les rendez-vous de
  démo : `03-demo-appointments.sql` reste généré à part et se charge tel quel sur le schéma v8.
  `01-auth-database.sql` (module absent en v8) et `02-auth-keycloak.sql` (inclus dans le dump) sont
  supprimés. Au démarrage, Liquibase ne joue rien.
- **`demo` (branche `migration-v8`)** : image `packaging-rendezvous:3.0.0-beta-01-SNAPSHOT`, variables v8
  (`PORTAL_SERVERNAME`/`PORTAL_DBNAME`, data clients, `&` au lieu de `&amp;`, variables `MYLUTECE_OAUTH2_*`
  v7 retirées), plus de volume de logs Tomcat. MariaDB de RendezVous et de ServiceEZ lancées avec
  `--explicit-defaults-for-timestamp=ON` (bug `lock_date` de plugin-workflow, voir Points ouverts).
- **Tests** (`./citelibre.sh start rendezvous --lite`, puis `reset` et nouveau départ) : connexion BO
  admin (3 formulaires, workflow, liste des rendez-vous de démo), connexion FO usager, prise de rendez-vous
  anonyme avec mail de confirmation dans Mailpit. Avant le correctif `lock_date`, le rendez-vous était
  créé mais la confirmation échouait (`ResourceWorkflowLockedException`). Seules erreurs restantes : Solr
  (absent en mode lite) et un mail « Votre compte a expiré » envoyé à `admin@lutece.fr`, compte du dump v7.
  Logo d'en-tête cassé (bug du thème, voir Points ouverts). Plateforme, images et volumes supprimés.

### 2026-12-12 (suite) : reprise d'une base v7 par Liquibase, testée sur le dump de démo RendezVous

plugin-liquibase (code de `TestIncludeAllFilter`) : sur une base sans `DATABASECHANGELOG`, le premier
démarrage ne joue rien et enregistre les versions v8, car une base v7 n'enregistre aucune version. La
reprise consiste à remettre ensuite les versions v7 dans le datastore : au démarrage suivant, les scripts
dont la version cible dépasse la version v7 sont joués.

Procédure testée (dump `demo` 00 à 03, image v8 de RendezVous, MariaDB jetable, tout supprimé ensuite) :

1. charger le dump v7, démarrer une fois la v8, puis l'arrêter ;
2. dans `core_datastore`, remettre `core.plugins.status.<plugin>.version` aux versions v7 du pom de `main`
   (image 2.0.1) : core `7.1.7-beta-01`, appointment `3.0.8`, workflow `6.0.9-beta-01`, etc. ;
   **supprimer** la clé des composants nouveaux en v8 (`appointment-importer`, thème `citelibre`), pour
   que leurs scripts de création tournent ; **garder** la version v8 de `xmltransformer` : ses tables
   `core_style*` venaient du core v7, et son script de création les supprimerait ;
3. redémarrer : 31 changesets sont joués (core 7.1.8 → 8.0.2, appointment, workflow, genericattributes,
   solr, profiles, mydashboard…), sans erreur. Le schéma est alors en v8 (`core_mode` supprimé,
   `core_portlet.id_template` présent, `longitude` en double). Les données sont gardées : 3 formulaires
   et 39 rendez-vous. Le thème global est `citelibre` ;
4. un troisième démarrage ne rejoue rien.

Les anciens styles XSL (`core_style`, ids 3 à 8) sont supprimés par les scripts du core 7.1.9 et 8.0.2 :
c'est voulu par le core. Le dump n'a aucun portlet.

### 2026-12-12 : RendezVous en v8 (en cours, non commité)

- **pom** : profil `rendezvous` (`appointment-starter` et, depuis le BOM, appointment-leaflet,
  appointment-mydashboard, mydashboard, appointment-solr, appointment-solrsearchapp,
  elasticdata-appointment, address, address-autocomplete, genericattributes-address, profiles,
  regularexpression, sitelabels), image `packaging-rendezvous:3.0.0-beta-01-SNAPSHOT`. Abandonnés :
  googlemaps, swaggerui, library-image, notifygru-alert, jcaptcha.
- **Conf** : comme ServiceEZ (DataSource JNDI, `config.properties` du core v8, Liquibase, `plugins.dat`
  avec les 45 plugins de la webapp). Le BO garde son serveur OAuth2 dédié (realm
  `citelibre_backoffice`, client `monadmin`) en propriétés `adminauthenticationoauth2.server/client.*`,
  data client `adminAuthData` par défaut ; l'admin reçoit les 50 droits v8 (25 du core, 25 des plugins).
  Index elasticdata préfixés `citelibre_` dans `elasticdata-appointment.properties`. Supprimés : runtime
  Tomcat, les six contextes Spring, mylutece-database (propriétés et 27 templates, module absent).
- **Surcharges supprimées** : les cinq templates BO d'appointment (corrections v7 de locale, d'onglets et
  de `?c` déjà dans le plugin v8) ; `skin/site/plugins/htmlpage/page_htmlpage.html` (mauvais chemin, déjà
  inopérant en v7) ; `css/admin/plugins/appointment` (plus chargé en v8) ;
  `leaflet-appointmentsearch.js` (le v8 est réécrit sans jQuery ni esri) ; `images/` (logos identiques à
  ceux du thème, `none.svg` déplacé dans le core v8). `page_template4.html` gardé (macros v8, sans
  `hasHeader`).
- **Tests** (image Jib + MariaDB jetable, tout supprimé ensuite) : base vide, Liberty démarre l'appli en
  11 s, 149 tables, `/health` UP, second démarrage sans erreur ; FO et BO redirigent vers les bons
  clients OAuth2. Seule erreur : Solr absent (attendu sans la plateforme). Sur le dump de démo v7 :
  démarrage sans erreur mais aucun script de montée joué (voir Points ouverts). Pas encore testé avec la
  plateforme `demo` (connexions FO/BO, prise de rendez-vous).

### 2026-12-11 (nuit, fin) : bug de `module-workflow-formstopdf` signalé (LUT-36018)

- Ticket [LUT-36018](https://dev.lutece.paris.fr/bugtracker/issues/36018) : au redémarrage après une
  installation sur base vide, Liquibase rejoue le premier changeset de
  `update_db_workflow-formspdf-2.0.1-2.0.2.sql` (signé `workflow-formspdf`, sans précondition) et le
  démarrage échoue (colonne `is_replace_empty_response` en double). Suite de LUT-33341 (v8, PR #46) et
  LUT-33342 (v7, PR #47), fermés : la v7 a corrigé le script équivalent, la v8 a protégé les nouveaux
  changesets mais pas celui-ci. Correction proposée : une `precondition-sql-check` sur la colonne (sans
  effet sur le checksum). Aucune PR ni branche en cours sur le dépôt au 11/12.
- Le pom référence le ticket dans le commentaire de l'exclusion de formstopdf / htmltopdf.
- **Décision** : on attend que le ticket soit accepté, sans proposer de PR de notre côté. En attendant, on
  garde le contournement : formstopdf et htmltopdf exclus de ServiceEZ (pas d'export PDF).

### 2026-12-11 (nuit, fin) : fichiers de l'image datés au build

- `packaging` (non commité), profil `docker` : propriété `citelibre.build.time` (date ISO du build, en UTC,
  par `build-helper-maven-plugin` : le parent Lutece formate `maven.build.timestamp` en `yyyy`) utilisée
  pour `filesModificationTime` de Jib et pour le label `org.opencontainers.image.created` (il valait
  « 2026 »). Liberty envoie cette date en `Last-Modified` : les navigateurs voient que les CSS et JS ont
  changé d'une image à l'autre. Contrepartie : les couches de l'image changent à chaque build.
- Vérifié : fichiers de l'image et label datés de l'heure du build. Image supprimée ensuite.

### 2026-12-11 (nuit, fin) : formulaire lisible en mode sombre

- `theme-citelibre` (`develop_core8`, non commité) : en mode sombre, `dark-theme.css` laissait
  `--lutece-ds-neutral-100` en gris clair (`#f0f0f0`), fond du panneau `.step-current`, alors que le
  texte passe en blanc. Règles sombres ajoutées (fichier source et version minifiée importée par
  `theme.css`) : `.step-current`, `.step-current .step-content .step-group` et la barre d'actions du
  récapitulatif prennent les surfaces sombres du thème (voiles blancs translucides, comme le menu).
- Vérifié avec la démo (formulaire recréé dans le BO) : en mode sombre le formulaire est lisible, le mode
  clair est inchangé. Nettoyé.
- Constat (`packaging`) : Jib date les fichiers de l'image au 1er janvier 1970 ; Liberty renvoie donc le
  même `Last-Modified` à chaque version et un navigateur qui revalide son cache garde l'ancienne CSS
  (constaté pendant ce test). À régler dans le profil `docker` (`filesModificationTime` de Jib) ou par
  un numéro de version dans les URL des CSS du thème.

### 2026-12-11 (nuit, fin) : surcharge `step_view.html` de ServiceEZ supprimée

- La surcharge v7 de `skin/plugins/forms/step_view.html` ne faisait qu'envelopper le formulaire dans une
  grille Bootstrap (`container` / `row` / `col-12`), sur la base d'un template `plugin-forms` antérieur à la
  v7. En v8, le template de `plugin-forms` est réécrit avec les macros FO du thème (`@cTpl`, `@cContainer`,
  `@cForm`…), qui gèrent cette mise en page : la surcharge est supprimée (non commité). ServiceEZ n'a plus
  de surcharge de template.
- Vérifié avec la démo : formulaire « Test v8 » créé dans le BO (publication, étape initiale et finale,
  question texte), puis ouvert côté FO : fil d'Ariane, titre d'étape, champ, mention des champs
  obligatoires et bouton « Voir le récapitulatif » s'affichent avec le thème CiteLibre. Nettoyé.
- Constat (thème) : en mode sombre, le panneau de l'étape reste gris clair avec un texte blanc, illisible.
  Le mode clair est correct. À corriger dans les styles sombres de `theme-citelibre` (`develop_core8`).

### 2026-12-11 (nuit, fin) : déconnexion BO sans confirmation

- `plugin-adminauthenticationoauth2` (fork, `migration-v8`, non commité) : `Oauth2AuthenticationJspBean`
  construit l'URL de déconnexion avec le bon séparateur (`&` quand l'URL a déjà des paramètres, au lieu d'un
  second `?`), n'ajoute pas de paramètre de retour quand l'URL a déjà `redirect_uri=` ou
  `post_logout_redirect_uri=` (nom configurable : `adminauthenticationoauth2.logout.redirectParameter`,
  `redirect_uri` par défaut comme en v7) et ajoute `id_token_hint` (jeton d'identité de l'utilisateur).
  78/78 contrôles, build OK.
- Vérifié avec la démo : après la déconnexion BO, Keycloak ferme la session sans demander de
  confirmation et renvoie vers la page de connexion. Nettoyé.

### 2026-12-11 (nuit, fin) : droits de l'administrateur ServiceEZ

- `packaging` (non commité) : la surcharge `adminauthenticationoauth2.properties` de ServiceEZ définit
  l'administrateur créé à sa première connexion BO (`admin@citelibre.org`, niveau 0) avec les 49 droits
  v8 du core et des plugins de ServiceEZ (relevés dans `core_admin_right` et les descripteurs des
  plugins) et les rôles `all_site_manager`, `super_admin`, `theme_manager` ; les autres comptes n'ont
  aucun droit. Correspondance des attributs Keycloak (`email`, `given_name`, `family_name`) dans le même
  fichier.
- Vérifié avec `./citelibre.sh start serviceez --lite` : après connexion, BO complet (menus Site,
  Applications, Utilisateurs, Gestionnaires, Charte, Système ; 45 plugins ; formulaires et workflows),
  49 droits et 3 rôles en base. Nettoyé (`reset`, images supprimées).

### 2026-12-11 (nuit, suite) : `demo` sur la branche `migration-v8`

- `main` de `demo` : les quatre sujets v7 en attente depuis octobre sont commités (signés) et poussés :
  upsert des statuts de plugins dans `02-auth-keycloak.sql`, anonymisation du dump Particip'EZ, section
  README Particip'EZ, version de l'image ServiceEZ (1.0.2). `migration-v8` part de ce `main`.
- `migration-v8` (non commité) :
  - `citelibre-serviceez/.env` : image `2.0.0-beta-01-SNAPSHOT` ; `PORTAL_SERVERNAME` / `PORTAL_DBNAME`
    au lieu de `PORTAL_URL` ; les deux variables de data client renommées ; BO sur le realm
    `citelibre_backoffice` (`ADMINAUTHENTICATIONOAUTH2_CALLBACKHANDLER_*`, `_AUTHSERVERCONF` /
    `_AUTHCLIENTCONF`), attributs Keycloak et premier administrateur ; `&amp;` → `&` dans les URL de
    déconnexion ; variables v7 de mylutece-oauth2 sans propriété v8 retirées ;
  - `citelibre-serviceez/docker-compose.yml` : mêmes variables ; plus de fichiers SQL montés (ils
    n'existaient pas : base vide, Liquibase) ; plus de volume de logs Tomcat ;
  - `citelibre.sh` et `citelibre.ps1` : `logs` suit la sortie du conteneur quand l'appli n'a pas de logs
    Tomcat (v8) ; `citelibre.ps1` non testé (pas de `pwsh` sur le poste) ;
  - `citelibre-common/sql/init_db.sh` : ignore l'absence de fichier SQL au lieu d'afficher une erreur.
- Test : `./citelibre.sh start serviceez --lite --no-browser` avec l'image v8 construite en local : base
  créée, Liquibase OK, connexion BO `admin@citelibre.org` OK, `./citelibre.sh logs serviceez` OK. Nettoyé
  avec `./citelibre.sh reset` puis suppression des images ; état Docker identique à avant.
- Constat : la déconnexion BO n'a plus de `&amp;` mais Keycloak demande toujours une confirmation : le
  plugin ajoute un second `?redirect_uri=` à `post_logout_redirect_uri` et n'envoie pas de
  `id_token_hint` (à corriger dans `plugin-adminauthenticationoauth2`).

### 2026-12-11 (nuit) : ServiceEZ v8 avec la plateforme `demo`

Test avec la plateforme démo réduite (MariaDB, Keycloak, httpd, Mailpit, lancés depuis
`demo/citelibre-platform` sans modifier ses fichiers) et un compose jetable dans `~/temp` qui reprend
le `.env` de ServiceEZ de la démo. Tout a été supprimé ensuite (stacks `down -v`, images téléchargées,
image ServiceEZ) ; état Docker identique à avant.

- `packaging` (non commité) : le chemin de l'appli passe de `/serviceEZ` à `/citelibre-serviceez`, comme
  httpd, la démo et `ops` (le `/serviceEZ` des fichiers v7 n'était qu'une valeur par défaut).
- Résultat :
  - démarrage et Liquibase OK sur base vide, derrière httpd ;
  - **connexion BO** sur le realm `citelibre_backoffice` (`admin@citelibre.org`) : OK, l'admin est créé
    au niveau 0 ;
  - **connexion FO** sur le realm `citelibre_frontoffice` (`test@citelibre.org`) : OK ;
  - les variables d'environnement de la démo v7 s'appliquent aux propriétés v8 (MicroProfile Config :
    environnement > surcharges > fichiers), et `PORTAL_*` à la datasource Liberty.
- À reporter dans `demo` et `ops` pour la v8 :
  - variables renommées : `MYLUTECE_OAUTH2_DATACLIENT_AUTHDATA_DATASERVERURI` et
    `ADMINAUTHENTICATIONOAUTH2_DATACLIENT_ADMINAUTHDATA_DATASERVERURI` (noms v7 : `..._AUTHDATACLIENT_...`) ;
  - nouvelles variables : `PORTAL_SERVERNAME`, `PORTAL_DBNAME` (au lieu de `PORTAL_URL`),
    `ADMINAUTHENTICATIONOAUTH2_CALLBACKHANDLER_SERVER/_CLIENT` et `ADMINAUTHENTICATIONOAUTH2_AUTHSERVERCONF/
    _AUTHCLIENTCONF` = `adminauthenticationoauth2.server/.client` (BO sur le realm dédié),
    `ADMINAUTHENTICATIONOAUTH2_DEFAULT_ADMIN_USERNAME`, attributs `ADMINAUTHENTICATIONOAUTH2_ATTRIBUTE...` ;
  - les URL de déconnexion du `.env` contiennent `&amp;` (échappement XML des surcharges Spring v7) : en
    propriété ou variable il faut `&`. La déconnexion BO aboutit mais Keycloak demande une confirmation ;
  - la démo monte `citelibre-serviceez/sql/00-init.sql` et `02-auth-keycloak.sql`, qui n'existent pas (D6).
- Restent à traiter :
  - droits de l'admin ServiceEZ : seuls les 4 droits par défaut du plugin (liste à définir, comme
    `default.admin.rights.list` de RendezVous v7) ;
  - l'URL de déconnexion BO reçoit un second `?redirect_uri=` (à vérifier dans le plugin) ;
  - la page de connexion mylutece (`page=mylutece&action=login`) affiche un formulaire base de données
    au lieu de la connexion OAuth2.

### 2026-12-11 (soir) : CiteLibre thème global par défaut

- `theme-citelibre` (`develop_core8`, commit `47c2cdd`, signé) : nouveau changeset
  `init_db_theme_citelibre.sql-global-theme` à la fin de `init_db_theme_citelibre.sql`, qui met
  `theme.globalThemeCode` à `citelibre` et `theme.globalThemeVersion` à `2.0.0`. Le changeset existant
  n'est pas modifié (son checksum Liquibase reste le même) ; le nouveau s'appliquera aussi aux bases déjà
  initialisées.
- Vérifié au démarrage de ServiceEZ sur une base neuve (MariaDB jetable, tout supprimé ensuite) : les deux
  changesets sont exécutés, `theme.globalThemeCode` vaut `citelibre` sans intervention manuelle, et la
  page charge `themes/skin/citelibre/css/theme.min.css`.

### 2026-12-11 (fin) : premier démarrage de ServiceEZ en v8

Test local de l'image `citelibre/packaging-serviceez:2.0.0-beta-01-SNAPSHOT` avec un MariaDB 10.11 jetable
(données en tmpfs), sur un réseau Docker dédié ; tout a été supprimé ensuite (conteneurs, réseau, images).

- Résultat :
  - Liberty démarre en 8 s, l'application en 10 s ; `/health` répond `UP` (application et base) ;
  - Liquibase crée le schéma sur la base vide (184 tables, 605 lignes) et le deuxième démarrage passe ;
  - la page d'accueil s'affiche avec le thème CiteLibre v8 ; le FO et le BO redirigent vers les callbacks
    OAuth2 attendus (`authData` ; `adminAuthData` + `adminOauth2Handler`). Keycloak non testé.
- Corrections faites pendant le test :
  - Jib remplaçait le lien `/config` de l'image Open Liberty par un dossier (le script de démarrage ne
    trouvait plus `configDropins`) : la configuration et l'application vont dans le chemin réel
    `/opt/ol/wlp/usr/servers/defaultServer` ;
  - `config.properties` de ServiceEZ rebasé sur celui du core 8.0.2-beta-05 : le fichier v7 remplaçait
    celui du core et les clés v8 `lutece.defaultFileServiceProvider.*` manquaient (échec CDI au déploiement) ;
  - `module-workflow-formstopdf` et `plugin-htmltopdf` exclus de `forms-starter` : les scripts d'upgrade
    de formstopdf 2.0.2-beta-04 portent l'auteur `workflow-formspdf` au lieu de `workflow-formstopdf`, ne
    sont pas marqués à la première installation, et le deuxième démarrage échoue (colonne en double).
    **Bug à signaler en amont** ;
  - ServiceEZ n'a pas de serveur OAuth2 BO dédié : `adminauthenticationoauth2.authServerConf/authClientConf`
    = `oauth2.server/oauth2.client` (le BO utilise ceux du FO, comme le handler).
- Restent à traiter :
  - **le thème global** : le core initialise `theme.globalThemeCode` à `lutece` et le SQL du thème ne le
    changeait pas ; pour le test, la valeur a été changée à la main en base. Corrigé le soir même dans le
    SQL du thème (voir l'entrée suivante) ;
  - l'index Lucene de forms est dans un chemin relatif propre à la JVM (`forms.internalIndexer.lucene.indexPath`) :
    à mettre sur un volume ;
  - le conteneur tourne en root ; la surcharge `step_view.html` (v7) ; l'avertissement de licence du build
    (fichiers non nommés) ; le cache Jib a grossi d'environ 500 Mo (couches de l'image Open Liberty).

### 2026-12-11 (suite) : pom v8 de `packaging` avec ServiceEZ

- Pom réécrit pour la v8 (non commité) :
  - parent `lutece-site-pom` 8.0.4, version `3.0.0-SNAPSHOT`, dépôt release seul ;
  - import du BOM `8.0.0-beta-04` (propriété `lutece.bom.version`), starters en `8.0.0-beta-04`
    (propriété `lutece.starters.version`, le BOM beta-04 ne les gère pas) ;
  - socle commun sans version (mylutece, oauth2, mylutece-oauth2, rest, leaflet, matomo, solr,
    elastic, elasticdata, kibana, health, xmltransformer) ; hors BOM : `site-theme-citelibre` et
    `plugin-adminauthenticationoauth2` 2.0.0-SNAPSHOT, construits en local ;
  - pas de captcha (D3) ; le pilote MariaDB vient de `lutece-core` ;
  - profil `serviceez` = `forms-starter` seul ; profils `rendezvous` et `participez` retirés (TODO, ils
    restent sur `main`) ; image `packaging-serviceez:2.0.0-beta-01-SNAPSHOT`.
- Runtime : Tomcat remplacé par Open Liberty (`runtime/liberty/server.xml`, commun aux applis, datasource
  JNDI `jdbc/portal` vers MariaDB, mêmes valeurs par défaut que les images v7 : hôte `db`, base
  `lutece`) ; image Jib sur `icr.io/appcafe/open-liberty:full-java21-openj9-ubi-minimal`, webapp déployée
  en application dépliée `/config/apps/serviceEZ.war`, conteneur lancé en root (fichiers Jib en root).
- ServiceEZ :
  - `db.properties` sur `ManagedConnectionService` ; configuration Tomcat supprimée ;
  - surcharges Spring `oauth2_context.xml` et `mylutece-oauth2_context.xml` converties en propriétés
    (mêmes valeurs) ; `workflow-notifygru_context.xml` (inutilisé) supprimé ;
  - `oauth2.callbackHandler.server=oauth2.server` : le défaut v8 est `oauth2.oIDCServer` ;
  - Liquibase activé au démarrage, versions beta et SNAPSHOT acceptées (à remettre à `false` à
    l'alignement) ;
  - `plugins.dat` : 46 plugins installés (en v8, un plugin absent n'est pas installé), sauf htmltopdf.
- Vérifications : build `-Passembly,serviceez` OK, contrôle de licence OK ; seuls le thème et le plugin
  d'authentification BO sont en SNAPSHOT, 48 artefacts en beta. Image et démarrage non testés.
- À revoir : la surcharge de template `skin/plugins/forms/step_view.html` (v7) ; les `_context.xml`
  livrés par `plugin-oauth2` et `library-lucene` v8 sont ignorés par le core.

### 2026-12-11 : correctifs de revue de `plugin-adminauthenticationoauth2`, thème publiable

- **Thème** : `theme-citelibre` est branché sur le Nexus pour publier ses artefacts (information de
  Loris). Le prérequis « rebrancher Jenkins et site-release » ne vaut plus pour le thème ; il reste pour
  les plugins migrés dans `lutece-platform`.
- **`plugin-adminauthenticationoauth2`**, commité sur `migration-v8` (`b69f78b`, signé) :
  - F1 : `adminAuthData` n'est plus le data client par défaut. Sinon, il traiterait aussi les
    callbacks FO qui ne nomment pas de data client, et pourrait créer des utilisateurs BO ;
  - F2 : `AdminOauth2Authentication` utilise son propre data client (bean
    `adminauthenticationoauth2.authDataClient`), au lieu de chercher par nom `"authData"`, qui est
    celui de mylutece-oauth2 (NPE ou ClassCastException, défaut hérité de la v7) ;
  - F3 : le callback handler retrouve les défauts v7, `oauth2.server` / `oauth2.client` ; les sites qui
    ont un serveur BO dédié (CiteLibre) le choisissent par propriété ;
  - F4 : erreur dans les logs quand le serveur ou le client BO est utilisé sans endpoint ou sans
    client id.
  - Vérifications : 78/78 contrôles lutecepowers, build OK. Pas de connexion BO réelle testée.

### 2026-12-02 (suite) : `plugin-adminauthenticationoauth2`

- Dépôt cloné dans `~/projets/citelibre/lutece-auth-plugin-adminauthenticationoauth2` : `origin` = fork
  `lobtx`, `upstream` = dépôt officiel `lutece-platform`. Fork et officiel identiques (`bf04bed`). Les
  correctifs LUT-29228 et LUT-29257 (PR 1 et 3, fusionnées en janvier 2025) sont déjà dans `develop`.
- Dépendance `plugin-oauth2` disponible en v8 (3.0.x), rien de bloquant.
- Migration sur la branche locale `migration-v8` (depuis `develop`, v7 1.0.1-SNAPSHOT) :
  - pom : parent 8.0.4, version 2.0.0-SNAPSHOT, `lutece-core [8.0.0,)`, `plugin-oauth2 [3.0.0,)` ;
  - `AdminOauth2Authentication` remplace l'authentification BO par défaut du core (`@Alternative` +
    `@LutecePriority`, modèle `adminauthenticationwsso`) ;
  - beans Spring → producers CDI : `CallbackHandler` `adminOauth2Handler`, data clients `adminAuthData`
    et `adminAuthDataJson`, et (ajout) serveur et client OAuth2 propres au BO
    (`adminauthenticationoauth2.server` / `.client`, configurés par propriétés) : ils remplacent
    l'override `adminauthenticationoauth2_context.xml` de CiteLibre ;
  - filtre BO conservé dans `plugin.xml`, `@WebListener` conservé, JSP de déconnexion en EL.
- Vérifications : 78/78 contrôles lutecepowers, build OK, compile aussi avec core 8.0.2 et
  `plugin-oauth2` 3.0.1, revue de conformité v8 sans échec. Aucun test dans le plugin. Pas de
  connexion BO réelle testée.
- Avertissements de la revue (à trancher) : `adminAuthData.default=true` (risque qu'une connexion FO
  crée un utilisateur BO), recherche du data client `"authData"` (NPE ou ClassCastException, hérité de
  v7), serveur et client par défaut du handler différents de la v7, endpoints vides sans trace.

### 2026-12-02

**Étude et plan**
- Inventaire v7 des 3 applis à partir du pom `packaging` et du graphe Maven effectif
  (`mvn dependency:list`), confronté aux starters et au BOM v8.
- Starters publiés : la dernière release est **8.0.0-beta-04** (25/11/2026), et non RC-01 (15/09/2026),
  qui est plus ancienne et dont l'`appointment-starter` ne contient pas `plugin-appointment`. Les
  SNAPSHOT du BOM et des starters ne sont pas téléchargeables.
- Décisions prises :
  - starters ciblés + BOM (RendezVous → `appointment-starter`, Particip'EZ et ServiceEZ →
    `forms-starter`) ;
  - on démarre sur la beta-04 sans attendre la release de la plateforme (prévue fin 2026), et nos
    artefacts sortent aussi en beta (D5).
- Plan `MIGRATION-V8.md` rédigé, relu deux fois et commité sur `packaging` / `migration-v8`, avec en
  annexe le comparatif v7 / v8 par appli.
- Constat : les thèmes n'ont rien publié sur dev.lutece.paris.fr depuis le passage à `citelibreorg`
  (dernières publications en juin 2026, poms pointant vers l'ancien dépôt).

**`library-theme-citelibre`**
- Correctifs v7 commités sur `develop` (`bf26315`) :
  - messages : libellés, aides et groupes manquants pour les clés datastore du thème, clés `.order`
    corrigées, libellés français traduits dans le fichier anglais, faute « CitleLibre » ;
  - `plugin.xml` : clés de description et de fournisseur, URL et copyright sans marque Paris ;
  - pom : dépôts en https (le build v7 ne passait plus) et `lutece-core` borné à `[7.0.0,7.9.9)`
    (il se résolvait en core 8.1.0-SNAPSHOT) ;
  - suppression du fichier de propriétés d'XPage inutilisé et des fichiers vides.
- Migration v8 commitée sur `migration-v8` (`64ff402`) : parent 8.0.4, classe CDI
  `ThemeCitelibreSitePropertiesGroup` à la place du bean Spring, `beans.xml`. 78/78 contrôles
  lutecepowers, build OK, revue v8 sans échec.
- **Décision : librairie abandonnée en v8.** Le thème v8 (`develop_core8`) utilise le mécanisme de
  thèmes du core (`portal.theme.*` pour l'i18n et les propriétés du site) et n'en dépend plus.

**`theme-citelibre`**
- `develop_core8` reste la branche v8 : c'est une réécriture v8 du thème (juin à septembre 2026).
- Commit `94baebf` :
  - parent `lutece-global-pom` 8.0.4 au lieu de 8.0.1-SNAPSHOT, dépôts snapshot retirés ;
  - `dskey('theme.site_property.*')` → `dskey('portal.theme.site_property.*')` dans 3 templates :
    sans le préfixe, les clés n'existaient pas et les réglages du BO étaient ignorés.
- Mentions de Paris laissées en l'état en attendant D7.

**Divers**
- Tous les commits de la migration sont signés GPG ; les commits déjà poussés non signés ont été
  re-signés puis poussés en force (`packaging` et `library-theme-citelibre`).

## Prochaines étapes

1. Proposer chez Lutece la correction des gabarits de carte pour le core 8.1, suivre les dix PR restantes (tableau « Suivi des PR chez Lutece ») et demander la publication des modules à l'équipe Lutece.
2. Reporter la décision D7 et confirmer le Nexus du thème ; publier `site-theme-citelibre` 2.0.0-beta-01.
3. `ops` : release Docker Hub des images v8 des trois applications.
4. Réintégrer `module-workflow-formstopdf` et `htmltopdf` dans ServiceEZ dès les betas corrigées
   (LUT-36018 fermé : formstopdf 2.1.0-beta-02, liquibase 2.0.3-beta-02 ou plus).
5. Carte : vérifier le cache du datastore chez le client, puis chiffrer les priorités de [ETUDE-CARTO.md](ETUDE-CARTO.md).
