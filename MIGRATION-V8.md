# Migration de CiteLibre vers Lutece 8 : plan

État au 2026-12-02, branche `migration-v8`. Document de travail : rien n'est encore généré. Les poms, la configuration
et les dépôts ne seront modifiés qu'après validation de ce plan.

L'avancement (ce qui est fait, où, et la suite) est tenu dans [JOURNAL-MIGRATION-V8.md](JOURNAL-MIGRATION-V8.md).

## 1. Décisions prises

- **Starters ciblés + BOM** (pas `lutece-starter`) :
  - `citelibre-rendezvous` → `appointment-starter`
  - `citelibre-participez` → `forms-starter` (pas `editorial-starter` : sur les 23 artefacts qu'il
    ajouterait à `forms-starter`, 5 seulement sont utilisés : html, blog, contact, rest, systeminfo ;
    on les prend dans le BOM)
  - `citelibre-serviceez` → `forms-starter`
- Les plugins absents des starters mais gérés par le BOM sont déclarés **sans version**.
- Seuls les artefacts hors BOM portent une version explicite, regroupée dans un bloc commenté.
- **Calendrier** : on démarre maintenant sur la beta-04, sans attendre la release de la plateforme
  (prévue fin 2026). Nos propres artefacts sortent aussi en beta, et tout bascule en release finale
  au moment de l'alignement (voir §3).

## 2. Version cible

| Artefact | Version | Remarque |
|---|---|---|
| `lutece-site-pom` (parent) | 8.0.4 | dernière release |
| `lutece-bom` | 8.0.0-beta-04 | release du 25/11/2026, core 8.0.2-beta-05, 128 artefacts gérés |
| starters | 8.0.0-beta-04 | le BOM beta-04 ne gère pas encore la version des starters : à indiquer |

À écarter :
- `8.0.0-RC-01` (15/09/2026) : plus ancienne que beta-04 malgré son nom ; son `appointment-starter` ne contient pas `plugin-appointment`.
- `8.0.0-SNAPSHOT` : les poms du BOM et des starters ne sont pas téléchargeables sur
  `snapshot_repository` (404, dernière publication le 15/09/2026).
- La branche `develop` du dépôt [lutece-platform/lutece](https://github.com/lutece-platform/lutece) vise déjà le core
  8.1.0-SNAPSHOT : à suivre pour la 8.0.0 finale.

`lutece-core` 8.0.2 existe en release finale, alors que le BOM beta-04 impose 8.0.2-beta-05. On garde
la version du BOM, pour rester cohérent avec les plugins qu'il a été testé avec.

## 3. Travailler avant la release de la plateforme

Les starters et le BOM sont publiés en beta. La release de la plateforme est prévue pour la fin
d'année 2026. On commence quand même maintenant, en s'organisant pour que l'alignement sur le BOM
final se réduise à un changement de version suivi de tests.

Le risque est mesuré :
- `lutece-core` existe déjà en release finale (8.0.0, 8.0.1, 8.0.2) ; le BOM beta-04 vise
  8.0.2-beta-05, très proche. Les API utilisées (CDI, jakarta, MicroProfile Config, macros FO/BO)
  sont stables.
- Le BOM beta-04 est une release, donc les builds sont reproductibles. On n'utilise pas les
  SNAPSHOT (BOM cassé, contenu changeant).
- D'ici la release, les changements porteront surtout sur les versions des plugins (beta → finale), et
  éventuellement sur quelques scripts SQL et templates.

### Règles

1. **Branche `migration-v8`** dans `packaging`, `demo` et `ops` ; `main` continue de produire les
   images v7 sans changement. Les thèmes (dépôts Lutece) suivent la convention Lutece déjà en place
   dans `theme-citelibre` : `develop_core8`.
2. **Une seule propriété porte la version de la plateforme** : `lutece.bom.version` (et la version des
   starters tant que le BOM ne la gère pas). Aucune version de plugin géré par le BOM n'est écrite
   en dur.
3. **Versions explicites isolées** : les artefacts hors BOM (archive, cartographie, plugins migrés par
   nous) sont regroupés dans un bloc commenté du `dependencyManagement`, placé avant l'import du BOM.
4. **Aucune publication finale sur une base beta** : pas d'image v8 « stable » sur Docker Hub, pas de
   release finale de nos plugins. Nos artefacts v8 (thèmes, plugins migrés, images) sortent en
   `-beta-XX` pendant toute la phase beta, comme la plateforme. Le passage à la release finale se fait
   en même temps que l'alignement sur le BOM final.

### Ce qui avance dès maintenant (indépendant de la version finale)

- Migration v8 de `plugin-adminauthenticationoauth2` (D1) et de `module-workflow-forms-carto-unittree` (D2).
- Thème : alignement de `theme-citelibre` (`develop_core8`).
- Runtime Liberty et image Jib.
- Conversion des `*_context.xml` Spring en MicroProfile Config.
- Templates FO/BO avec les macros v8.
- Pom v8 avec ServiceEZ comme premier profil, pour valider la chaîne de build.
- Procédure de migration des dumps SQL (outillage et tests).

### Checklist d'alignement sur le BOM final

- [ ] Passer `lutece.bom.version` (et la version des starters) à la version finale ; passer le parent
      `lutece-site-pom` à la dernière release.
- [ ] Vérifier que le BOM final gère la version des starters ; si oui, retirer leur version explicite.
- [ ] Revoir le bloc des versions explicites : retirer ce que le BOM gère désormais (cartographie ?
      captcha ?), monter le reste en release.
- [ ] `mvn dependency:tree -Dverbose -Passembly,<profil>` sur les 3 profils : aucune beta, aucun SNAPSHOT.
- [ ] Rejouer la migration des dumps SQL (les scripts Liquibase des plugins peuvent avoir changé).
- [ ] Revoir les templates surchargés qui divergent des templates des plugins en version finale.
- [ ] Rejouer les tests Cypress des 3 applis.
- [ ] Revoir D3 et D4 au vu du contenu du BOM final.

## 4. Squelette du pom cible

Le profil par appli est conservé. Les 3 blocs `dependencyManagement` qui épinglaient à la main les
plages ouvertes, profil par profil (428 lignes sur les 1 856 du pom v7), disparaissent : c'est le rôle du BOM.

```xml
<parent>
  <groupId>fr.paris.lutece.tools</groupId>
  <artifactId>lutece-site-pom</artifactId>
  <version>8.0.4</version>
</parent>

<dependencyManagement>
  <dependencies>
    <!-- versions hors BOM ou surchargées : AVANT l'import pour être prioritaires -->
    <!-- starters : version ${lutece.starters.version} tant que le BOM ne la gère pas -->
    <dependency>
      <groupId>fr.paris.lutece.starters</groupId>
      <artifactId>lutece-bom</artifactId>
      <version>${lutece.bom.version}</version>
      <type>pom</type>
      <scope>import</scope>
    </dependency>
  </dependencies>
</dependencyManagement>

<dependencies>
  <!-- socle commun aux 3 applis : dans le BOM, sans version, sauf le thème -->
  site-theme-citelibre (version explicite CiteLibre)
  plugin-mylutece, plugin-oauth2, module-mylutece-oauth2
  plugin-captcha (+ module de captcha : décision D3)
  plugin-rest, plugin-leaflet, plugin-matomo
  plugin-solr, library-elastic, plugin-elasticdata, plugin-kibana
  + authentification BO : décision D1
</dependencies>

<profile id="rendezvous">  appointment-starter + extras </profile>
<profile id="participez">  forms-starter + extras </profile>
<profile id="serviceez">   forms-starter </profile>
```

Attention : surcharger une propriété `lutece.xxx.version` dans notre pom (comme le suggère le
README des starters) **n'a pas d'effet** sur un BOM importé. Pour surcharger une version, on la
déclare dans notre `dependencyManagement` avant l'import.

## 5. Contenu par appli

Le détail artefact par artefact (v7 déclaré et transitif, v8, source, statut) est en annexe (§11).

### RendezVous : `appointment-starter` (couvre 18 artefacts déclarés en v7)

Extras du BOM (sans version) :
- module-appointment-leaflet, module-appointment-mydashboard, plugin-mydashboard
- module-appointment-solr, module-appointment-solrsearchapp, module-elasticdata-appointment
- plugin-address, module-address-autocomplete, module-genericattributes-address
- plugin-profiles, plugin-regularexpression, plugin-sitelabels

Abandonnés (déclarés mais pas utilisés dans le dump de démo) :
- module-genericattributes-googlemaps
- plugin-swaggerui
- library-image (déclarée directement dans le profil ; aucun des poms v7 et v8 vérifiés ne la
  réclame ; à confirmer au premier build)
- module-workflow-notifygru-alert

Dépendances transitives v7 qui disparaissent : le build v7 embarque aussi `plugin-crmclient`,
`library-crmclient` et `library-identitystore`, tirés par `module-appointmentgru` 2.x. La version v8
(`module-appointmentgru` 3.0.0) n'en dépend plus.

### Particip'EZ : `forms-starter` (couvre 45 artefacts déclarés en v7)

Extras du BOM (sans version) :
- plugin-html, plugin-blog, plugin-contact, plugin-systeminfo, plugin-seo
- module-forms-breadcrumbaccordion, module-forms-solr, module-elasticdata-forms
- plugin-myluteceaccessrules, module-mylutece-cacheuserattribute, plugin-automaticroleprovider
- plugin-termofservice, plugin-verifybackurl

Hors BOM, **réellement utilisés** dans le dump de démo :

| Artefact | Usage constaté | v8 | Action proposée |
|---|---|---|---|
| plugin-archive | tâche `taskTypeArchive` ×7 | 2.0.0 publiée | **inutile** : la tâche est intégrée à `plugin-workflow` 7 |
| library-archive | tirée par `plugin-archive` 2.0.0 (plage `[1.0.0-SNAPSHOT,1.9.9)`) | 1.0.0 (Java pur, ni javax ni Spring) ; v8 2.0.0 seulement en SNAPSHOT | inutile, comme `plugin-archive` |
| plugin-carto | tables `carto_*` remplies | 2.0.0 publiée, commenté dans le BOM | version explicite (D4) |
| module-genericattributes-cartography | type d'entrée `entryTypeCartography` | 2.0.0 publiée, commenté dans le BOM | version explicite (D4) |
| module-forms-cartography | présumé (va avec les précédents), à confirmer | 2.0.0 publiée, commenté dans le BOM | version explicite (D4) |
| module-cartography-solr | présumé (`cartography-solr.properties` surchargé), à confirmer | 2.0.0 publiée, commenté dans le BOM | version explicite (D4) |
| module-workflow-forms-carto-unittree | tâche `formsCartoTask` ×5 | **aucune** (develop en v7) | **à migrer** (D2) |

Hors BOM, déclarés mais pas utilisés → abandon :
- module-workflow-alertforms, module-workflow-notifygru-alert (retirés de la plateforme le
  14/09/2026, commit `50a038a`)
- module-forms-documentproducer (déclaré obsolète)
- module-forms-template, module-forms-multiviewmapleaflet (v8 seulement en SNAPSHOT)
- library-jmx-api (absente du BOM et des starters beta-04 ; à retirer, puis vérifier au build
  qu'aucun plugin ne la réclame)

### ServiceEZ : `forms-starter`

Le profil v7 est vide : le starter lui apporte d'un coup tout ce qui lui manquait (forms, workflow, unittree…).
Il n'existe pas de SQL de démo : les données et le paramétrage sont à construire (point ouvert depuis
octobre, qui s'en charge ?).

### Dépendances techniques v7 à supprimer

- `ical4j` : apporté par `module-workflow-appointment` 4.0.0 ; la déclaration explicite disparaît.
- `jaxb-api` (javax), `commons-beanutils`, `build-config` 2.0.0 (le BOM beta-04 référence 3.0.3) : à
  supprimer, puis vérifier au premier build que rien ne les réclame.

## 6. Dépôts à migrer

| Dépôt | État | Travail |
|---|---|---|
| `library-theme-citelibre` | **abandonnée en v8** (décision du 02/12/2026) | le thème v8 utilise le mécanisme de thèmes du core (`portal.theme.*` pour l'i18n et les propriétés du site) et n'en dépend plus. Ses correctifs v7 sont sur `develop` (`f87bbef`) ; la branche `migration-v8` poussée n'est pas utilisée |
| `theme-citelibre` | `develop_core8` (2.0.0-SNAPSHOT), parent 8.0.1-SNAPSHOT | aligner `lutece-core` (encore `[7.0.0,)`) et le parent sur une release, publier 2.0.0-beta-01, puis 2.0.0 à l'alignement |
| `lutece-auth-plugin-adminauthenticationoauth2` (lutece-platform) | v7 seulement | migrer en v8 (D1) |
| `lutece-wf-module-workflow-forms-carto-unittree` (lutece-platform) | v7 seulement | migrer en v8 (D2) |
| `packaging` | v7 | nouveau pom, runtime, configuration (§7) |
| `demo`, `ops` | v7 | dumps et images (§8) |

**Publication des thèmes (prérequis)** : depuis le déménagement des deux dépôts vers `citelibreorg`
(28/10/2026), rien n'a été publié sur dev.lutece.paris.fr. Les dernières publications datent de juin 2026
(releases 1.1.2 le 05/06, SNAPSHOT `site-theme-citelibre` 2.0.0 le 23/06), et leurs poms pointent
encore vers `github.com/citelibre/*`. Jenkins Lutece n'est pas consultable (403), donc impossible de
vérifier sa configuration. Il faut demander à l'équipe Lutece (droits de release, ex. Philippe) de
rebrancher Jenkins (SNAPSHOT) et l'outil site-release (commits `[site-release]`) sur les dépôts
`citelibreorg`. C'est nécessaire avant toute publication, y compris des betas (1.1.3, 2.0.0-beta-XX). En attendant,
on travaille en local avec `mvn install` sur `develop_core8`.

Les deux migrations de plugins dans lutece-platform suivent le skill `lutece-migration-v8-agent-teams`, puis le skill
`lutece-v8-review`. Elles passent par une PR upstream, ou un fork en attendant la publication. Leur
publication sur dev.lutece.paris.fr dépend elle aussi de l'équipe Lutece (droits de release) : à prévoir
dans la même demande que pour les thèmes.

## 7. Impacts dans `packaging` (hors pom)

- **Runtime** : Tomcat 9 (javax) → **Open Liberty** (Jakarta EE 10, cible documentée des
  starters, `mvn liberty:dev`). Il faut refaire :
  - `runtime/descriptors/tomcat.xml` (descripteur d'assemblage) et l'unpack Tomcat du pom ;
  - l'entrypoint Jib (`catalina.sh`) ;
  - `runtime/conf/context.xml` et `server.xml` (datasource), qui passent dans le `server.xml` Liberty ;
  - `WEB-INF/conf/db.properties` et `config.properties`, à revoir.
- **Configuration Spring** : 15 fichiers `*_context.xml` (7 noms distincts) sont surchargés dans
  `webapp/WEB-INF/conf/override` :
  - RendezVous (6) : oauth2, mylutece-oauth2, adminauthenticationoauth2, workflow-notifygru, elasticdata-appointment, core.
  - Particip'EZ (6) : oauth2, mylutece-oauth2, adminauthenticationoauth2, workflow-notifygru, module-workflow-alertgru, core.
  - ServiceEZ (3) : oauth2, mylutece-oauth2, workflow-notifygru.

  En v8, plus de Spring : ces réglages passent en propriétés MicroProfile Config (`.properties` ou
  variables d'environnement). `module-workflow-alertgru_context.xml` disparaît avec le module.
  `workflow-notifygru_context.xml` est déjà mort pour ServiceEZ.
- **Fichiers `.properties` surchargés** : 12 pour RendezVous, 13 pour Particip'EZ, 8 pour ServiceEZ, à
  reprendre avec les clés v8. `mylutece-database.properties` (RendezVous, Particip'EZ) vise un module
  absent du build : à supprimer.
- **Surcharges i18n** :
  - RendezVous : `appointment_messages*.properties`, à rebaser sur les clés de `plugin-appointment` 4.
  - Particip'EZ : `forms_messages_fr.properties` est rangé sous `override/fr/paris/lutece/plugin/forms/`
    (« plugin » au singulier, sans `classes/`). Il n'est probablement jamais pris en compte : à vérifier.
- **XSL** : `WEB-INF/xsl/normal/site_map.xsl` (Particip'EZ). Le core v8 n'a plus de répertoire `xsl` :
  à refaire autrement (template du plan du site), ou à supprimer.
- **Tables `core_style*`** : selon la documentation lutecepowers, `plugin-xmltransformer` (présent dans le
  BOM) fournit ces tables, absentes du core v8. Le SQL de certains plugins, dont `plugin-mylutece`,
  y insère des lignes. Sans lui, une installation Liquibase sur base vide échoue. À ajouter au socle si
  on installe sur base vide.
- **Templates** :
  - BO surchargés (RendezVous : `appointment/slots`, `portlet`, `mylutece/modules/database`) → à refaire avec les macros BO v8 (skill `lutece-update-template-bo`).
  - FO (`skin/site`, `forms`, `carto`, `htmlpage`) → macros FO v8 (skill `lutece-update-template-fo`).
  - Les surcharges `mylutece/modules/database` de RendezVous visent un module absent du pom : à vérifier, sans doute à supprimer.
  - Surcharges des templates du thème (`skin/site/themecitelibre_*`, `skin/themes/citelibre/layout/*`,
    `skin/themes/citelibre/forms/steps`) : à rebaser sur le thème 2.0.0, qui ne livre plus de templates
    skin de plugins.
  - Surcharges de templates du core (`skin/site/page_template4.html` pour RendezVous,
    `site_message.html` et `minimal_header.html` pour Particip'EZ) : à rebaser sur le core v8.
- **Ressources statiques** : `js/util/actb` (RendezVous, ServiceEZ), `css/admin/plugins/appointment`,
  `themes/skin/citelibre/css` (Particip'EZ). Vérifier si elles servent encore avec les templates v8.
- **Activation des plugins** : en v8, un plugin n'est pas installé par défaut (`plugins.dat`) ; un
  starter installe donc plus de plugins qu'on n'en active.
- **CI GitHub** : `maven.yml` ne construit que `rendezvous`, et `docker.yml` est cassé (pas de `./mvnw`).
  Il faut les adapter à `migration-v8` (Java 21, Liberty, 3 profils). La CI ne pourra pas construire
  tant que le thème v8 n'est pas publié.
- **Documentation du dépôt** : `AGENTS.md` et `dependencies.md` décrivent Tomcat et l'épinglage manuel
  des plages. Ils sont à réécrire, ainsi que `README.adoc` et le minisite `citelibre-documentation`
  pour la partie technique.

## 8. Impacts dans `demo` et `ops`

- **Schéma** : les dumps v7 doivent être migrés vers le schéma v8, via `plugin-liquibase` (fourni par les
  starters) au démarrage, ou via des scripts d'upgrade. Il faut tester sur une copie du dump de chaque appli.
- La tâche `formsCartoTask` et les données `carto_*` de Particip'EZ dépendent de D2 et D4.
- **Images** : nouveau runtime Liberty, donc nouvelles variables d'environnement et nouveaux healthchecks
  (`plugin-health`).
- **Keycloak** : FO via mylutece-oauth2 v8 (dans le BOM), BO via D1.
- **Services de la plateforme** : vérifier que les versions de Solr, Elasticsearch/Kibana, MariaDB et
  Keycloak de `citelibre-platform` sont compatibles avec les plugins v8 (`plugin-solr` 5,
  `plugin-elasticdata` 3, `plugin-kibana` 3, `plugin-oauth2` 3).
- **SQL d'authentification** : `01-auth-database.sql` (RendezVous, Particip'EZ) alimente
  mylutece-database, qui n'est pas embarqué dans le build v7 : à vérifier, sans doute à supprimer.
- **Versions d'images** : nouvelles versions dans les `.env` de `demo` et les descripteurs `ops`
  (rappel : le `.env` ServiceEZ est déjà désynchronisé, 1.0.9 contre 1.0.2).
- Les tests Cypress sont à rejouer.

## 9. Décisions ouvertes

- **D1 – Authentification BO Keycloak** : `plugin-adminauthenticationoauth2` n'a pas de v8, et il
  sert aux 3 applis. Deux options : le migrer (contribution à lutece-platform), ou trouver une autre
  solution BO compatible avec la v8. **Bloquant.**
- **D2 – `module-workflow-forms-carto-unittree`** : pas de v8, et il est utilisé par Particip'EZ (5 tâches).
  **Tranchée le 23/12/2026** : migré en v8 (LUT-36353, PR ouverte), version construite en local en attendant.
- **D3 – Captcha** : `module-captcha-jcaptcha` n'a pas de v8. Le BOM propose
  `module-captcha-captchetat`, qui dépend d'un service de l'État avec identifiants. Option à étudier :
  `plugin-captcha` seul, ou pas de captcha en démo.
- **D4 – Cartographie** : les modules existent en 2.0.0 mais sont commentés dans le BOM et les starters.
  Faut-il les garder avec une version fixée (en vérifiant qu'ils démarrent avec le core du BOM), ou attendre
  leur retour dans le BOM ? **Tranchée le 23/12/2026** : versions fixées dans le pom. `plugin-carto` reste en 2.0.0
  (la 2.0.1 demande un core 8.1), `module-cartography-solr` et `module-forms-cartography` en 2.0.1-SNAPSHOT construites
  en local. Voir [ETUDE-CARTO.md](ETUDE-CARTO.md).
- **D5 – Calendrier** : tranchée (voir §1).
- **D6 – ServiceEZ** : qui construit son paramétrage et ses données de démo ?
- **D7 – Mentions de Paris dans le thème v8** (`theme-citelibre`, `develop_core8`) : à poser au point
  d'avancement du vendredi 04/12/2026. Rien n'est modifié d'ici là. Occurrences :
  - liens sociaux de `_theme.ftl` : Facebook `paris`, Bluesky `paris.fr`, Instagram `paris_maville`,
    LinkedIn `villedeparis` (X et GitHub pointent déjà vers Lutece) ;
  - pied de page `cMainFooter.ftl` : « Propulsé par Lutèce · Ville de Paris », « LUTECE - Copyright ©
    2025 Ville de Paris » (et la faute « CiteLIbre ») ;
  - auteur du thème « Ville de Paris » dans `conf/themes/citelibre.properties` et la ligne `core_theme`
    de `init_db_theme_citelibre.sql`.

## 10. Ordre de migration proposé

0. Demander à l'équipe Lutece de rebrancher Jenkins et site-release sur les dépôts `citelibreorg` (§6).
   Cette demande est à lancer tout de suite, car elle bloque toute publication.
1. Thème : `theme-citelibre` (`develop_core8`), puis publication de 2.0.0-beta-01.
2. `plugin-adminauthenticationoauth2` v8 (D1), prérequis des 3 applis.
3. Pom `packaging` v8 et runtime Liberty, avec ServiceEZ comme premier profil (le plus simple)
   pour valider la chaîne de build et l'image.
4. RendezVous : pom, configuration, templates, migration du dump, tests Cypress.
5. `module-workflow-forms-carto-unittree` v8 (D2), puis Particip'EZ.
6. `demo` et `ops` : images, variables d'environnement, dumps migrés.

La branche `main` actuelle continue de produire les images v7 pendant toute la migration. Le travail v8 se
fait sur la branche `migration-v8` (ou `develop_core8` pour les thèmes, voir §3).

## 11. Annexe : comparatif v7 / v8 par application

Base v7 : graphe effectif résolu par `mvn dependency:list -Passembly,<profil>` sur `main` (déclarés et
transitifs). Base v8 : BOM et starters `8.0.0-beta-04`. Le socle commun v7, déclaré hors profil, est inclus
dans chaque appli.

Colonnes :
- **v7** : version résolue ; *(t)* signale une dépendance transitive (non déclarée dans le pom).
- **v8** : version que Maven résoudra (le BOM l'emporte sur la version écrite dans le starter).
- **Source v8** : `starter` (rien à déclarer), `BOM` (à déclarer sans version), `explicite` (hors BOM,
  version dans notre pom), `transitif` / `plateforme` (rien à déclarer), `—` (rien en v8).

Statuts :
- ✅ migré et utilisable
- ⚠️ migré mais hors BOM : version fixée par nous, à revoir au BOM final
- ❌ non migré : **à migrer** ou à remplacer
- 🛠️ dépôt CiteLibre à migrer par nous
- 🗑️ abandonné, supprimé ou plus tiré en v8
- 🔁 transitif, ou géré par la plateforme
- ➕ nouveau en v8 : apporté par le starter, absent du graphe v7

### Synthèse

| Appli | Starter | Artefacts v7 (dont transitifs) | ✅ | ⚠️ | ❌ | 🛠️ | 🗑️ | 🔁 | ➕ nouveaux |
|---|---|---|---|---|---|---|---|---|---|
| RendezVous | `appointment-starter` | 67 (15) | 51 | 0 | 2 | 1 | 11 | 2 | 8 |
| Particip'EZ | `forms-starter` | 89 (1) | 71 | 4 | 3 | 1 | 9 | 1 | 7 |
| ServiceEZ | `forms-starter` | 33 (14) | 24 | 0 | 2 | 1 | 5 | 1 | 39 |

À migrer, bloquant : `plugin-adminauthenticationoauth2` (3 applis, D1) et `module-workflow-forms-carto-unittree`
(Particip'EZ, D2). À remplacer : `module-captcha-jcaptcha` (D3). Dépôt CiteLibre : `site-theme-citelibre`
(`library-theme-citelibre` est abandonnée en v8).

### RendezVous : `appointment-starter`

| Type | Artefact | v7 | v8 | Source v8 | Statut | Remarque |
|---|---|---|---|---|---|---|
| core | `lutece-core` | 7.1.7-beta-01 | 8.0.2-beta-05 | starter | ✅ Migré |  |
| thème | `site-theme-citelibre` | 1.1.2 | 2.0.0-beta-01 | explicite | 🛠️ CiteLibre : à migrer et publier | develop_core8 à aligner sur le core 8 |
| plugin | `plugin-address` | 1.1.0 | 2.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-adminauthenticationoauth2` | 1.0.0-SNAPSHOT | — | — | ❌ Non migré : **à migrer** | D1 ; connexion BO Keycloak ; develop encore en v7 |
| plugin | `plugin-appointment` | 3.0.8 | 4.0.0-beta-03 | starter | ✅ Migré |  |
| plugin | `plugin-asynchronousupload` | 1.1.13 *(t)* | 2.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-captcha` | 2.2.0 | 3.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-crmclient` | 2.1.3 *(t)* | — | — | 🗑️ Disparaît | plus tiré en v8 (`module-appointmentgru` 3.0.0 ne dépend que de core, appointment et notifygru-mapping-manager) |
| plugin | `plugin-elasticdata` | 2.1.1 | 3.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-filegenerator` | 2.1.6 | 3.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-genericattributes` | 2.4.8 | 3.1.0-beta-01 | starter | ✅ Migré |  |
| plugin | `plugin-kibana` | 2.1.0 | 3.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-leaflet` | 1.0.4 | 2.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-matomo` | 1.0.0 | 2.0.1-beta-02 | BOM | ✅ Migré |  |
| plugin | `plugin-mermaidjs` | 1.0.1 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-modulenotifygrumappingmanager` | 2.0.3 | 3.0.1-beta-01 | starter | ✅ Migré |  |
| plugin | `plugin-mydashboard` | 1.3.0 | 2.0.0-beta-03 | BOM | ✅ Migré |  |
| plugin | `plugin-mylutece` | 4.0.5 | 5.0.1-beta-03 | BOM | ✅ Migré |  |
| plugin | `plugin-oauth2` | 1.1.2 | 3.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-profiles` | 4.0.2-beta-01 | 5.0.1-beta-03 | BOM | ✅ Migré |  |
| plugin | `plugin-referencelist` | 1.1.5-beta-01 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-regularexpression` | 4.0.3 | 5.0.1-beta-02 | BOM | ✅ Migré |  |
| plugin | `plugin-rest` | 3.2.0 | 4.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-sitelabels` | 2.0.2-beta-01 | 3.0.2-beta-03 | BOM | ✅ Migré |  |
| plugin | `plugin-solr` | 4.0.5 | 5.0.2-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-swaggerui` | 1.0.2 | 2.0.0-SNAPSHOT | — | 🗑️ Abandonné | migré mais non publié ; inutilisé |
| plugin | `plugin-workflow` | 6.0.9-beta-01 | 7.0.2-beta-03 | starter | ✅ Migré |  |
| module | `module-address-autocomplete` | 1.1.4 | 2.0.1-beta-02 | BOM | ✅ Migré |  |
| module | `module-appointment-alert` | 3.0.0 | 4.0.0-beta-03 | starter | ✅ Migré |  |
| module | `module-appointment-desk` | 1.0.3 | 2.0.0-beta-02 | starter | ✅ Migré |  |
| module | `module-appointment-filling` | 3.0.0 | 4.0.0-beta-01 | starter | ✅ Migré |  |
| module | `module-appointment-leaflet` | 3.0.1 | 4.0.0-beta-02 | BOM | ✅ Migré |  |
| module | `module-appointment-management` | 1.0.4 | 2.0.0-beta-02 | starter | ✅ Migré |  |
| module | `module-appointment-mydashboard` | 3.0.1 | 4.0.0-beta-02 | BOM | ✅ Migré |  |
| module | `module-appointment-solr` | 3.0.2 | 4.0.0-beta-02 | BOM | ✅ Migré |  |
| module | `module-appointment-solrsearchapp` | 3.0.4 | 4.0.0-beta-02 | BOM | ✅ Migré |  |
| module | `module-appointmentgru` | 2.0.6 | 3.0.0-beta-01 | starter | ✅ Migré |  |
| module | `module-captcha-jcaptcha` | 2.2.1 | — | — | ❌ Non migré : à remplacer | D3 ; le BOM propose module-captcha-captchetat |
| module | `module-elasticdata-appointment` | 3.0.2 | 4.0.0-beta-02 | BOM | ✅ Migré |  |
| module | `module-genericattributes-address` | 2.0.3 | 3.0.1-beta-01 | BOM | ✅ Migré |  |
| module | `module-genericattributes-googlemaps` | 2.0.1 | 3.0.0-SNAPSHOT | — | 🗑️ Abandonné | migré mais non publié ; inutilisé |
| module | `module-mylutece-oauth2` | 2.1.2 | 3.0.3-beta-01 | BOM | ✅ Migré |  |
| module | `module-notifygru-appointment` | 3.0.2 | 4.0.0-beta-02 | starter | ✅ Migré |  |
| module | `module-workflow-appointment` | 3.0.3 | 4.0.0-beta-02 | starter | ✅ Migré |  |
| module | `module-workflow-notifygru` | 2.1.11-beta-01 | 3.0.1-beta-03 | starter | ✅ Migré |  |
| module | `module-workflow-notifygru-alert` | 2.3.0-SNAPSHOT | 3.0.0 (hors BOM) | — | 🗑️ Abandonné | retiré de la plateforme le 14/09/2026 ; inutilisé |
| library | `build-config` | 2.0.0 | 3.0.3 | plateforme | 🔁 Géré par la plateforme | plus de déclaration explicite |
| library | `commons-beanutils` | 1.9.4 | — | — | 🗑️ Supprimé | à confirmer au build |
| library | `ical4j` | 3.1.3 | transitif | plateforme | 🔁 Transitif | apporté par module-workflow-appointment 4.0.0 |
| library | `jaxb-api` | 2.3.1 | — | — | 🗑️ Supprimé | API javax, sans objet en jakarta ; à confirmer au build |
| library | `library-crmclient` | 2.0.4 *(t)* | — | — | 🗑️ Disparaît | plus tiré en v8 (`module-appointmentgru` 3.0.0 ne dépend que de core, appointment et notifygru-mapping-manager) |
| library | `library-elastic` | 1.1.2 | 2.0.0 | BOM | ✅ Migré |  |
| library | `library-freemarker` | 1.3.5 | 2.1.1-beta-01 | starter | ✅ Migré |  |
| library | `library-grubusiness` | 1.1.20 *(t)* | 2.0.0 | starter | ✅ Migré |  |
| library | `library-httpaccess` | 3.0.4-beta-02 *(t)* | 4.0.1-beta-01 | starter | ✅ Migré |  |
| library | `library-identitystore` | 2.0.6 *(t)* | — | — | 🗑️ Disparaît | plus tiré en v8 (`module-appointmentgru` 3.0.0 ne dépend que de core, appointment et notifygru-mapping-manager) |
| library | `library-image` | 1.0.4 | 2.0.0-SNAPSHOT | — | 🗑️ Abandonné | aucun plugin v8 vérifié ne la réclame ; à confirmer au build |
| library | `library-jmx-api` | 1.0.0 *(t)* | 2.0.0-SNAPSHOT | — | 🗑️ Abandonné | absente du BOM et des starters ; à confirmer au build |
| library | `library-jwt` | 2.0.2 *(t)* | 3.0.0 | starter | ✅ Migré |  |
| library | `library-lucene` | 5.0.3 *(t)* | 6.0.0 | starter | ✅ Migré |  |
| library | `library-notifygru` | 1.3.0 *(t)* | 2.0.1-beta-02 | starter | ✅ Migré |  |
| library | `library-rbac-api` | 1.0.0 *(t)* | 2.0.0 | starter | ✅ Migré |  |
| library | `library-signrequest` | 3.0.1 | 4.0.0 | starter | ✅ Migré |  |
| library | `library-theme-citelibre` | 1.1.2 *(t)* | — | — | 🗑️ Abandonnée | le thème v8 n'en dépend plus (décision du 02/12/2026) |
| library | `library-user-api` | 1.0.1 *(t)* | 2.0.0 | starter | ✅ Migré |  |
| library | `library-workflow-core` | 3.0.6 *(t)* | 4.0.2-beta-03 | starter | ✅ Migré |  |
| library | `library-workgroup-api` | 1.0.0 *(t)* | 2.0.0 | starter | ✅ Migré |  |

Nouveaux en v8, apportés par `appointment-starter` (installés, pas forcément activés) :

| Type | Artefact | v7 | v8 | Source v8 | Statut | Remarque |
|---|---|---|---|---|---|---|
| plugin | `plugin-liquibase` | — | 2.0.2-beta-03 | starter | ➕ Nouveau |  |
| module | `module-appointment-importer` | — | 2.0.0-beta-01 | starter | ➕ Nouveau |  |
| library | `library-core-utils` | — | 1.0.1-beta-01 | starter | ➕ Nouveau |  |
| library | `library-lutece-resources` | — | 1.0.0 | starter | ➕ Nouveau |  |
| library | `library-lutece-unit-testing-common` | — | 1.0.0 | starter | ➕ Nouveau |  |
| library | `library-priority-extension` | — | 1.0.0 | starter | ➕ Nouveau |  |
| library | `library-sql-utils` | — | 2.1.0 | starter | ➕ Nouveau |  |
| library | `library-utils` | — | 2.0.0 | starter | ➕ Nouveau |  |

### Particip'EZ : `forms-starter`

| Type | Artefact | v7 | v8 | Source v8 | Statut | Remarque |
|---|---|---|---|---|---|---|
| core | `lutece-core` | 7.1.7-beta-01 | 8.0.2-beta-05 | starter | ✅ Migré |  |
| thème | `site-theme-citelibre` | 1.1.2 | 2.0.0-beta-01 | explicite | 🛠️ CiteLibre : à migrer et publier | develop_core8 à aligner sur le core 8 |
| plugin | `plugin-address` | 1.1.0 | 2.0.1-beta-01 | starter | ✅ Migré |  |
| plugin | `plugin-adminauthenticationoauth2` | 1.0.0-SNAPSHOT | — | — | ❌ Non migré : **à migrer** | D1 ; connexion BO Keycloak ; develop encore en v7 |
| plugin | `plugin-archive` | 1.0.5 | 2.0.0 | explicite | ✅ Migré, hors BOM | tâche `taskTypeArchive` ×7 |
| plugin | `plugin-asynchronousupload` | 1.1.13 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-automaticroleprovider` | 1.0.1 | 2.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-blog` | 3.0.6-beta-01 | 4.0.1-beta-03 | BOM | ✅ Migré |  |
| plugin | `plugin-captcha` | 2.2.0 | 3.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-carto` | 1.0.1 | 2.0.0 | explicite | ⚠️ Migré, commenté dans le BOM | D4 ; tables `carto_*` utilisées |
| plugin | `plugin-contact` | 5.1.2 | 6.0.2 | BOM | ✅ Migré |  |
| plugin | `plugin-elasticdata` | 2.1.1 | 3.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-filegenerator` | 2.1.6 | 3.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-forms` | 3.1.4-beta-02 | 4.0.2-beta-05 | starter | ✅ Migré |  |
| plugin | `plugin-genericattributes` | 2.4.8 | 3.1.0-beta-01 | starter | ✅ Migré |  |
| plugin | `plugin-html` | 5.0.0 | 6.0.1-beta-02 | BOM | ✅ Migré |  |
| plugin | `plugin-htmlpage` | 5.1.5 | 6.0.1-beta-03 | starter | ✅ Migré |  |
| plugin | `plugin-htmltopdf` | 1.0.0 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-kibana` | 2.1.0 | 3.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-leaflet` | 1.0.4 | 2.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-matomo` | 1.0.0 | 2.0.1-beta-02 | BOM | ✅ Migré |  |
| plugin | `plugin-mermaidjs` | 1.0.1 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-modulenotifygrumappingmanager` | 2.0.3 | 3.0.1-beta-01 | starter | ✅ Migré |  |
| plugin | `plugin-mylutece` | 4.0.5 | 5.0.1-beta-03 | BOM | ✅ Migré |  |
| plugin | `plugin-myluteceaccessrules` | 1.0.3 | 2.0.1-beta-03 | BOM | ✅ Migré |  |
| plugin | `plugin-oauth2` | 1.1.2 | 3.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-profiles` | 4.0.2-beta-01 | 5.0.1-beta-03 | starter | ✅ Migré |  |
| plugin | `plugin-referencelist` | 1.1.5-beta-01 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-regularexpression` | 4.0.3 | 5.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-rest` | 3.2.0 | 4.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-seo` | 3.3.1 | 5.0.0-beta-02 | BOM | ✅ Migré |  |
| plugin | `plugin-sitelabels` | 2.0.2-beta-01 | 3.0.2-beta-03 | starter | ✅ Migré |  |
| plugin | `plugin-solr` | 4.0.5 | 5.0.2-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-systeminfo` | 3.1.6-beta-02 | 4.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-termofservice` | 1.0.6 | 2.0.1-beta-02 | BOM | ✅ Migré |  |
| plugin | `plugin-unittree` | 3.1.6-beta-01 | 4.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-userassignment` | 1.0.3 | 2.0.0 | starter | ✅ Migré |  |
| plugin | `plugin-verifybackurl` | 1.0.4 | 2.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-workflow` | 6.0.9-beta-01 | 7.0.2-beta-03 | starter | ✅ Migré |  |
| module | `module-address-autocomplete` | 1.1.4 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| module | `module-captcha-jcaptcha` | 2.2.1 | — | — | ❌ Non migré : à remplacer | D3 ; le BOM propose module-captcha-captchetat |
| module | `module-cartography-solr` | 1.0.1 | 2.0.0 | explicite | ⚠️ Migré, commenté dans le BOM | D4 ; usage à confirmer |
| module | `module-elasticdata-forms` | 1.0.8 | 2.0.1-beta-02 | BOM | ✅ Migré |  |
| module | `module-forms-breadcrumbaccordion` | 1.0.6 | 2.0.2-beta-04 | BOM | ✅ Migré |  |
| module | `module-forms-cartography` | 1.0.1 | 2.0.0 | explicite | ⚠️ Migré, commenté dans le BOM | D4 ; usage à confirmer |
| module | `module-forms-documentproducer` | 1.0.3 | 2.0.1 (hors BOM) | — | 🗑️ Abandonné | déclaré obsolète par la plateforme ; inutilisé |
| module | `module-forms-multiviewmapleaflet` | 1.0.1 | 2.0.0-SNAPSHOT | — | 🗑️ Abandonné | migré mais non publié ; inutilisé |
| module | `module-forms-solr` | 1.0.3 | 2.0.0 | BOM | ✅ Migré |  |
| module | `module-forms-template` | 1.0.3 | 2.0.0-SNAPSHOT | — | 🗑️ Abandonné | migré mais non publié ; inutilisé |
| module | `module-forms-unittree` | 2.1.2-beta-01 | 3.0.2-beta-02 | starter | ✅ Migré |  |
| module | `module-forms-userassignment` | 2.0.1 | 3.0.1-beta-01 | starter | ✅ Migré |  |
| module | `module-genericattributes-address` | 2.0.3 | 3.0.1-beta-01 | starter | ✅ Migré |  |
| module | `module-genericattributes-cartography` | 1.0.1 | 2.0.0 | explicite | ⚠️ Migré, commenté dans le BOM | D4 ; `entryTypeCartography` utilisé |
| module | `module-genericattributes-openstreetmap` | 1.0.4 | 2.0.0-beta-02 | starter | ✅ Migré |  |
| module | `module-mylutece-cacheuserattribute` | 1.0.1 | 2.0.0-beta-01 | BOM | ✅ Migré |  |
| module | `module-mylutece-oauth2` | 2.1.2 | 3.0.3-beta-01 | BOM | ✅ Migré |  |
| module | `module-notifygru-forms` | 1.2.1 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| module | `module-unittree-notification` | 1.0.2 | 2.0.2-beta-01 | starter | ✅ Migré |  |
| module | `module-workflow-alertforms` | 2.1.3 | 3.0.0 (hors BOM) | — | 🗑️ Abandonné | retiré de la plateforme le 14/09/2026 ; inutilisé |
| module | `module-workflow-forms` | 2.3.5-beta-02 | 3.0.2-beta-05 | starter | ✅ Migré |  |
| module | `module-workflow-forms-automatic-assignment` | 2.1.2-beta-01 | 3.0.1-beta-02 | starter | ✅ Migré |  |
| module | `module-workflow-forms-carto-unittree` | 1.0.0 | — | — | ❌ Non migré : **à migrer** | D2 ; tâche `formsCartoTask` ×5 ; develop encore en v7 |
| module | `module-workflow-formstopdf` | 1.1.1-beta-01 | 2.0.2-beta-04 | starter | ✅ Migré |  |
| module | `module-workflow-notifygru` | 2.1.11-beta-01 | 3.0.1-beta-03 | starter | ✅ Migré |  |
| module | `module-workflow-notifygru-alert` | 2.3.0-SNAPSHOT | 3.0.0 (hors BOM) | — | 🗑️ Abandonné | retiré de la plateforme le 14/09/2026 ; inutilisé |
| module | `module-workflow-unittree` | 2.1.2 | 3.0.2-beta-01 | starter | ✅ Migré |  |
| module | `module-workflow-unittree-userassignment` | 1.0.1 | 2.0.0 | starter | ✅ Migré |  |
| module | `module-workflow-upload` | 1.1.6-beta-01 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| module | `module-workflow-userassignment` | 2.1.3 | 3.0.1-beta-02 | starter | ✅ Migré |  |
| library | `build-config` | 2.0.0 | 3.0.3 | plateforme | 🔁 Géré par la plateforme | plus de déclaration explicite |
| library | `commons-beanutils` | 1.9.4 | — | — | 🗑️ Supprimé | à confirmer au build |
| library | `jaxb-api` | 2.3.1 | — | — | 🗑️ Supprimé | API javax, sans objet en jakarta ; à confirmer au build |
| library | `library-archive` | 1.0.0 | 1.0.0 | explicite | ✅ Compatible, hors BOM | Java pur, tirée par plugin-archive 2.0.0 ; v8 2.0.0 en SNAPSHOT seulement |
| library | `library-elastic` | 1.1.2 | 2.0.0 | BOM | ✅ Migré |  |
| library | `library-freemarker` | 1.3.5 | 2.1.1-beta-01 | starter | ✅ Migré |  |
| library | `library-grubusiness` | 1.1.20 | 2.0.0 | starter | ✅ Migré |  |
| library | `library-httpaccess` | 3.0.4-beta-02 | 4.0.1-beta-01 | starter | ✅ Migré |  |
| library | `library-jmx-api` | 1.0.0 | 2.0.0-SNAPSHOT | — | 🗑️ Abandonné | absente du BOM et des starters ; à confirmer au build |
| library | `library-jwt` | 2.0.2 | 3.0.0 | starter | ✅ Migré |  |
| library | `library-lucene` | 5.0.3 | 6.0.0 | starter | ✅ Migré |  |
| library | `library-notifygru` | 1.3.0 | 2.0.1-beta-02 | starter | ✅ Migré |  |
| library | `library-rbac-api` | 1.0.0 | 2.0.0 | starter | ✅ Migré |  |
| library | `library-signrequest` | 3.0.1 | 4.0.0 | starter | ✅ Migré |  |
| library | `library-sql-utils` | 1.0.1 | 2.1.0 | starter | ✅ Migré |  |
| library | `library-theme-citelibre` | 1.1.2 *(t)* | — | — | 🗑️ Abandonnée | le thème v8 n'en dépend plus (décision du 02/12/2026) |
| library | `library-user-api` | 1.0.1 | 2.0.0 | starter | ✅ Migré |  |
| library | `library-utils` | 1.0.0 | 2.0.0 | starter | ✅ Migré |  |
| library | `library-workflow-core` | 3.0.6 | 4.0.2-beta-03 | starter | ✅ Migré |  |
| library | `library-workgroup-api` | 1.0.0 | 2.0.0 | starter | ✅ Migré |  |

Nouveaux en v8, apportés par `forms-starter` (installés, pas forcément activés) :

| Type | Artefact | v7 | v8 | Source v8 | Statut | Remarque |
|---|---|---|---|---|---|---|
| plugin | `plugin-accesscontrol` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| plugin | `plugin-liquibase` | — | 2.0.2-beta-03 | starter | ➕ Nouveau |  |
| module | `module-accesscontrol-forms` | — | 2.0.0 | starter | ➕ Nouveau |  |
| library | `library-core-utils` | — | 1.0.1-beta-01 | starter | ➕ Nouveau |  |
| library | `library-lutece-resources` | — | 1.0.0 | starter | ➕ Nouveau |  |
| library | `library-lutece-unit-testing-common` | — | 1.0.0 | starter | ➕ Nouveau |  |
| library | `library-priority-extension` | — | 1.0.0 | starter | ➕ Nouveau |  |

### ServiceEZ : `forms-starter`

| Type | Artefact | v7 | v8 | Source v8 | Statut | Remarque |
|---|---|---|---|---|---|---|
| core | `lutece-core` | 7.1.7-beta-01 *(t)* | 8.0.2-beta-05 | starter | ✅ Migré |  |
| thème | `site-theme-citelibre` | 1.1.2 | 2.0.0-beta-01 | explicite | 🛠️ CiteLibre : à migrer et publier | develop_core8 à aligner sur le core 8 |
| plugin | `plugin-adminauthenticationoauth2` | 1.0.0-SNAPSHOT | — | — | ❌ Non migré : **à migrer** | D1 ; connexion BO Keycloak ; develop encore en v7 |
| plugin | `plugin-captcha` | 2.2.0 | 3.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-elasticdata` | 2.1.1 | 3.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-kibana` | 2.1.0 | 3.0.0 | BOM | ✅ Migré |  |
| plugin | `plugin-leaflet` | 1.0.4 | 2.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-matomo` | 1.0.0 | 2.0.1-beta-02 | BOM | ✅ Migré |  |
| plugin | `plugin-mermaidjs` | 1.0.1 *(t)* | 2.0.1-beta-02 | starter | ✅ Migré |  |
| plugin | `plugin-mylutece` | 4.0.5 | 5.0.1-beta-03 | BOM | ✅ Migré |  |
| plugin | `plugin-oauth2` | 1.1.2 | 3.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-rest` | 3.2.0 | 4.0.1-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-solr` | 4.0.5 | 5.0.2-beta-01 | BOM | ✅ Migré |  |
| plugin | `plugin-workflow` | 6.0.9-beta-01 *(t)* | 7.0.2-beta-03 | starter | ✅ Migré |  |
| module | `module-captcha-jcaptcha` | 2.2.1 | — | — | ❌ Non migré : à remplacer | D3 ; le BOM propose module-captcha-captchetat |
| module | `module-mylutece-oauth2` | 2.1.2 | 3.0.3-beta-01 | BOM | ✅ Migré |  |
| module | `module-workflow-notifygru-alert` | 2.3.0-SNAPSHOT | 3.0.0 (hors BOM) | — | 🗑️ Abandonné | retiré de la plateforme le 14/09/2026 ; inutilisé |
| library | `build-config` | 2.0.0 | 3.0.3 | plateforme | 🔁 Géré par la plateforme | plus de déclaration explicite |
| library | `commons-beanutils` | 1.9.4 | — | — | 🗑️ Supprimé | à confirmer au build |
| library | `jaxb-api` | 2.3.1 | — | — | 🗑️ Supprimé | API javax, sans objet en jakarta ; à confirmer au build |
| library | `library-elastic` | 1.1.2 | 2.0.0 | BOM | ✅ Migré |  |
| library | `library-freemarker` | 1.3.5 | 2.1.1-beta-01 | starter | ✅ Migré |  |
| library | `library-grubusiness` | 1.1.20 *(t)* | 2.0.0 | starter | ✅ Migré |  |
| library | `library-httpaccess` | 3.0.4-beta-02 *(t)* | 4.0.1-beta-01 | starter | ✅ Migré |  |
| library | `library-jmx-api` | 1.0.0 *(t)* | 2.0.0-SNAPSHOT | — | 🗑️ Abandonné | absente du BOM et des starters ; à confirmer au build |
| library | `library-jwt` | 2.0.2 *(t)* | 3.0.0 | starter | ✅ Migré |  |
| library | `library-lucene` | 5.0.3 *(t)* | 6.0.0 | starter | ✅ Migré |  |
| library | `library-rbac-api` | 1.0.0 *(t)* | 2.0.0 | starter | ✅ Migré |  |
| library | `library-signrequest` | 3.0.1 *(t)* | 4.0.0 | starter | ✅ Migré |  |
| library | `library-theme-citelibre` | 1.1.2 *(t)* | — | — | 🗑️ Abandonnée | le thème v8 n'en dépend plus (décision du 02/12/2026) |
| library | `library-user-api` | 1.0.1 *(t)* | 2.0.0 | starter | ✅ Migré |  |
| library | `library-workflow-core` | 3.0.6 *(t)* | 4.0.2-beta-03 | starter | ✅ Migré |  |
| library | `library-workgroup-api` | 1.0.0 *(t)* | 2.0.0 | starter | ✅ Migré |  |

Nouveaux en v8, apportés par `forms-starter` (installés, pas forcément activés) :

| Type | Artefact | v7 | v8 | Source v8 | Statut | Remarque |
|---|---|---|---|---|---|---|
| plugin | `plugin-accesscontrol` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| plugin | `plugin-address` | — | 2.0.1-beta-01 | starter | ➕ Nouveau |  |
| plugin | `plugin-asynchronousupload` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| plugin | `plugin-filegenerator` | — | 3.0.1-beta-02 | starter | ➕ Nouveau |  |
| plugin | `plugin-forms` | — | 4.0.2-beta-05 | starter | ➕ Nouveau |  |
| plugin | `plugin-genericattributes` | — | 3.1.0-beta-01 | starter | ➕ Nouveau |  |
| plugin | `plugin-htmlpage` | — | 6.0.1-beta-03 | starter | ➕ Nouveau |  |
| plugin | `plugin-htmltopdf` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| plugin | `plugin-liquibase` | — | 2.0.2-beta-03 | starter | ➕ Nouveau |  |
| plugin | `plugin-modulenotifygrumappingmanager` | — | 3.0.1-beta-01 | starter | ➕ Nouveau |  |
| plugin | `plugin-profiles` | — | 5.0.1-beta-03 | starter | ➕ Nouveau |  |
| plugin | `plugin-referencelist` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| plugin | `plugin-regularexpression` | — | 5.0.1-beta-02 | starter | ➕ Nouveau |  |
| plugin | `plugin-sitelabels` | — | 3.0.2-beta-03 | starter | ➕ Nouveau |  |
| plugin | `plugin-unittree` | — | 4.0.1-beta-02 | starter | ➕ Nouveau |  |
| plugin | `plugin-userassignment` | — | 2.0.0 | starter | ➕ Nouveau |  |
| module | `module-accesscontrol-forms` | — | 2.0.0 | starter | ➕ Nouveau |  |
| module | `module-address-autocomplete` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| module | `module-forms-unittree` | — | 3.0.2-beta-02 | starter | ➕ Nouveau |  |
| module | `module-forms-userassignment` | — | 3.0.1-beta-01 | starter | ➕ Nouveau |  |
| module | `module-genericattributes-address` | — | 3.0.1-beta-01 | starter | ➕ Nouveau |  |
| module | `module-genericattributes-openstreetmap` | — | 2.0.0-beta-02 | starter | ➕ Nouveau |  |
| module | `module-notifygru-forms` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| module | `module-unittree-notification` | — | 2.0.2-beta-01 | starter | ➕ Nouveau |  |
| module | `module-workflow-forms` | — | 3.0.2-beta-05 | starter | ➕ Nouveau |  |
| module | `module-workflow-forms-automatic-assignment` | — | 3.0.1-beta-02 | starter | ➕ Nouveau |  |
| module | `module-workflow-formstopdf` | — | 2.0.2-beta-04 | starter | ➕ Nouveau |  |
| module | `module-workflow-notifygru` | — | 3.0.1-beta-03 | starter | ➕ Nouveau |  |
| module | `module-workflow-unittree` | — | 3.0.2-beta-01 | starter | ➕ Nouveau |  |
| module | `module-workflow-unittree-userassignment` | — | 2.0.0 | starter | ➕ Nouveau |  |
| module | `module-workflow-upload` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| module | `module-workflow-userassignment` | — | 3.0.1-beta-02 | starter | ➕ Nouveau |  |
| library | `library-core-utils` | — | 1.0.1-beta-01 | starter | ➕ Nouveau |  |
| library | `library-lutece-resources` | — | 1.0.0 | starter | ➕ Nouveau |  |
| library | `library-lutece-unit-testing-common` | — | 1.0.0 | starter | ➕ Nouveau |  |
| library | `library-notifygru` | — | 2.0.1-beta-02 | starter | ➕ Nouveau |  |
| library | `library-priority-extension` | — | 1.0.0 | starter | ➕ Nouveau |  |
| library | `library-sql-utils` | — | 2.1.0 | starter | ➕ Nouveau |  |
| library | `library-utils` | — | 2.0.0 | starter | ➕ Nouveau |  |
