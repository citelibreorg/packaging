# Étude cartographie : performance et migration v8

Suite de D2 et D4 ([MIGRATION-V8.md](MIGRATION-V8.md) §9). Document de travail, commencé le 23/12/2026.
Le client signale (14/12) des lenteurs dans les modules de cartographie, à améliorer et à migrer en v8.

**État : lecture du code et un premier relevé, pas encore de mesure de temps.** Les écrans lents vus par le client restent à préciser.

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

## Premier relevé

Site v8, carte de Particip'EZ (21 couches, 20 zones, infobulles vides) : environ **61 requêtes Solr par demande envoyée**,
soit 21 pour afficher le formulaire, 21 pour le récapitulatif et 20 pour la tâche de workflow. Chaque affichage écrit aussi
20 erreurs `icon API: Provider 'Coordonnees' not found` dans les logs.

## Pistes, à chiffrer après mesure

- Un point d'entrée REST qui renvoie du GeoJSON par couche et par zone affichée ; infobulle chargée au clic.
- Regrouper les requêtes Solr (une seule pour toutes les couches) et sortir les requêtes SQL des boucles.
- Indexation du seul point créé, au lieu de tout le site.
- Tâche de workflow : une seule recherche des zones, avec les polygones en cache.

Premiers gains probables, sans changer l'interface : causes 1, 3 et 6.

## Suite

1. Loris : écrans et traitements lents selon le client, nombre de points, de couches et de signets par infobulle.
2. Banc de mesure sur Particip'EZ v7 (dump de démo grossi) : temps serveur, nombre de requêtes Solr et SQL, poids de
   la page, temps d'affichage.
3. Chiffrage module par module (amélioration et migration), puis note pour le client.
