# Étude cartographie : performance et migration v8

Suite de D2 et D4 ([MIGRATION-V8.md](MIGRATION-V8.md) §9). Document de travail, commencé le 23/12/2026.
Le client signale (14/12) des lenteurs dans les modules de cartographie, à améliorer et à migrer en v8.

**État : causes mesurées côté serveur le 23/12.** Les écrans lents et les volumes du client restent à préciser.

## Modules

| Module | Java | v7 | v8 | Reste à faire pour la v8 |
| --- | --- | --- | --- | --- |
| `plugin-carto` | 9 200 lignes | 1.0.2 | 2.0.0, `develop` active | améliorer |
| `module-cartography-solr` | 1 700 lignes | 1.0.2 | 2.0.0 | améliorer (cœur du problème) |
| `module-genericattributes-cartography` | 300 lignes | 1.0.2 | 2.0.0 | vérifier |
| `module-forms-cartography` | 250 lignes | 1.0.3 | 2.0.0 | vérifier |
| `module-workflow-forms-carto-unittree` | 3 600 lignes | 1.0.0 | migrée le 23/12, testée, [PR #1](https://github.com/lutece-platform/lutece-wf-module-workflow-forms-carto-unittree/pull/1) ouverte (LUT-36353) | améliorer (cause 7) |
| `module-forms-cartography-explorer` | 1 200 lignes | `develop_core7` | `develop`, jamais publié | hors périmètre ? utilisation par Particip'EZ à confirmer |

Les causes ci-dessous sont dans la version 1.0.1 de `module-cartography-solr` comme dans la 2.0.0 : la migration v8 n'a
rien changé à la performance.

## Causes probables

Affichage de la carte (`CartographyService.loadMapAndPoints`, appelé par la page FO et par le champ carte des formulaires) :

1. **Une requête Solr par signet et par point** : `replaceMarker` appelle `CartoSolrMarkerProvider.valueMarker`, qui
   interroge Solr pour chaque `[signet]` de l'infobulle de chaque point. 100 points et 3 signets : 300 requêtes, pour
   des infobulles que personne n'a ouvertes. Sans effet sur la démo (infobulles vides).
2. **Une requête Solr par couche, l'une après l'autre**, plus plusieurs requêtes SQL par couche. La carte de démo a
   21 couches.
3. **Une requête SQL par point** : `DataLayerTypeHome.findByPrimaryKey` est dans la boucle des points, alors que le
   type est le même pour toute la couche.
4. **Tout est écrit dans la page** : le GeoJSON de tous les points est dans le HTML, avec les propriétés de la couche
   répétées à chaque point. Aucun chargement selon la zone affichée, aucun cache possible.
5. **Navigateur** : `leaflet-src.js` non minifié (420 Ko), un gabarit de 1 150 lignes de JavaScript en ligne, un
   élément de page par point quand le regroupement est désactivé (cas de toute la démo).

Enregistrement et traitements :

6. **Réindexation Solr complète du site** à chaque point créé depuis la page carte :
   `CoordinateXPage.doCreateCoordonnee` appelle `SolrIndexerService.processIndexing( true )`, dans la requête HTTP.
7. **Tâche `formsCartoTask`** : une requête Solr par zone candidate, l'une après l'autre, sans s'arrêter quand la zone est
   trouvée. Avec les données de démo : 20 requêtes à chaque exécution. `getResponseValue` peut aussi charger les réponses de tous les
   dossiers pour n'en garder qu'une.

## Défauts trouvés en passant

- `CoordinateXPage._idMap` est `static` : la carte choisie par un usager change celle des autres.
- `map.limit.result.solr=100` : au-delà de 100 points par couche, le reste n'est pas affiché, sans message.
- `formsCartoTask` ne teste que le dernier polygone d'une couche qui en a plusieurs (corrigé dans la migration v8 du
  module, 23/12).
- `carto_coordonnee.coordonnee_x/y` sont en `float`, donc arrondis ; le GeoJSON garde la valeur exacte.

## Blocages des modules 2.0.0 sur un site v8 (D4)

Trouvés le 23/12 en montant un site v8 sur une base vide (BOM 8.0.0-beta-04). Contournés à la main pour le test.

| Module | Défaut | Effet | `develop` |
| --- | --- | --- | --- |
| `module-cartography-solr` | dossier SQL `cartosolr`, différent du nom du plugin | Liquibase arrête le démarrage | corrigé (LUT-33273), non publié |
| `module-forms-cartography` | type de question inséré sans identifiant, avant ceux de `plugin-forms` | doublon sur l'identifiant 1, démarrage arrêté | LUT-36352, [PR #5](https://github.com/lutece-platform/lutece-form-module-forms-cartography/pull/5) ouverte |
| `plugin-carto` | livre son propre `search-solr.properties` | écrase celui de `plugin-solr`, indexation en erreur | LUT-36351, [PR #12](https://github.com/lutece-platform/lutece-tech-plugin-carto/pull/12) ouverte |
| `module-cartography-solr` | `httpclient` 4.5.13 | refusé par l'enforcer du pom v8 | dépendance retirée (LUT-31568), non publié |

## Mesures du 23/12/2026

Particip'EZ v8 (données de `demo`) sur un banc jetable : application 4 CPU, MariaDB 10.6 et Solr 9.1.1 à 2 CPU chacun, sur
un poste de développement. Temps côté serveur, médiane de 2 à 10 appels. Les écarts comptent plus que les valeurs.

### Constat principal : le cache du datastore est désactivé

`core.cache.status.DatastoreCacheService.enabled` vaut `0` dans les dumps. Chaque réglage du site, surtout ceux du
thème, est alors relu en base à chaque utilisation : 98 % des requêtes SQL, sur **toutes** les pages, avec ou sans carte.

| Page (20 zones, aucun point) | Cache à 0 | Cache à 1 |
| --- | --- | --- |
| Accueil, sans carte | 210 ms, 2 970 `SELECT` | 38 ms, 41 `SELECT` |
| Formulaire avec la carte | 451 ms, 5 390 `SELECT` | 72 à 124 ms, 106 `SELECT` |
| Envoi d'une demande | 393 ms | 164 à 219 ms |
| Accueil, 10 usagers en même temps | 13 pages/s | 108 pages/s |
| Formulaire, 10 usagers en même temps | 7 pages/s | 37 pages/s |

Le core v8 active ce cache sur une base neuve, mais son script de migration garde la valeur d'une base existante. Les dumps v8
de RendezVous et Particip'EZ (`demo`) et de RendezVous (`ops`) étaient à `0` : corrigé le 23/12. Sur RendezVous, la page des
rendez-vous passe de 79 à 16 ms, et de 1 030 à 5 `SELECT`. Le dump v7 de RendezVous est encore à `0`. À vérifier chez le client :
`SELECT entity_value FROM core_datastore WHERE entity_key = 'core.cache.status.DatastoreCacheService.enabled';`

### La carte, cache du datastore actif

| Cas | Temps | Requêtes Solr | `SELECT` | Page |
| --- | --- | --- | --- | --- |
| 20 zones, aucun point | 72 à 124 ms | 21 | 106 | 182 Ko |
| 100 points, bulle vide | 121 ms | 21 | 206 | 279 Ko |
| 100 points, bulle à 3 signets | **1 016 ms** | **621** | 515 | 280 Ko |
| 1 000 points, bulle vide | 207 ms | 21 | 1 107 | **1 148 Ko** |
| 1 000 points, bulle à 1 signet | **2 350 ms** | **2 021** | 2 130 | 1 149 Ko |
| 200 zones, aucun point | 268 ms | 201 | 827 | 692 Ko |

| Traitement | 20 zones | 200 zones |
| --- | --- | --- |
| Envoi d'une demande | 164 ms | 258 ms |
| Requêtes Solr du parcours complet | 62 | 602 |

| Création d'un objet depuis la page carte | 20 objets | 1 000 | 5 000 |
| --- | --- | --- | --- |
| Temps (réindexation complète comprise) | 0,3 s | 1,2 s | 4,2 s |

### Lecture

- **Cause 1 confirmée, la plus coûteuse de la carte** : deux requêtes Solr par signet et par point.
- **Cause 6 confirmée** : le temps augmente avec le nombre total d'objets.
- **Cause 4 confirmée** : environ 1 Ko de page par point.
- **Causes 2, 3 et 7 réelles mais secondaires** : 200 zones n'ajoutent que 0,1 à 0,2 s. Solr répond vite, sur la même machine ; avec un
  réseau plus lent, le nombre de requêtes pèserait davantage.
- **Non mesuré** : le temps d'affichage dans le navigateur (cause 5), la v7, les données réelles du client.

## Priorités proposées

1. **Activer le cache du datastore** : fait dans les dumps v8 le 23/12. Un réglage changé directement en SQL n'est vu
   qu'après un redémarrage ou un vidage du cache dans le BO. Avec plusieurs instances, ce cache n'est pas partagé dans nos
   images : à traiter avant de dépasser une instance par application (valeur par défaut d'`ops`).
2. **Bulles chargées au clic**, ou construites avec une seule requête : supprime la cause 1.
   Corrigé en v8 par une requête par couche (LUT-36365,
   [PR #15](https://github.com/lutece-platform/lutece-carto-module-cartography-solr/pull/15) ouverte) : 1 000 points et
   3 signets en 0,3 s au lieu de 7,1 s.
3. **Indexer le seul objet créé** : supprime la cause 6. Corrigé en v8 (LUT-36363,
   [PR #14](https://github.com/lutece-platform/lutece-carto-module-cartography-solr/pull/14) ouverte).
4. **GeoJSON chargé par la carte** selon la zone affichée, au lieu d'être écrit dans la page : utile à partir de
   quelques centaines de points.
5. Regrouper les requêtes Solr et SQL (causes 2, 3 et 7) : seulement si le client a beaucoup de couches ou de zones.

## Suite

1. Loris : valeur du cache chez le client, puis écrans lents, nombre de points, de couches et de signets par bulle.
2. Selon la réponse, mesure du navigateur et de la v7 avec ces volumes.
3. Chiffrage des priorités 2 à 4, puis note pour le client.
