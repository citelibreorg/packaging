# Étude cartographie : performance et migration v8

Suite de D2 et D4 ([MIGRATION-V8.md](MIGRATION-V8.md) §9). Document de travail, commencé le 23/12/2026.
Le client signale (14/12) des lenteurs dans les modules de cartographie, à améliorer et à migrer en v8.

**État : lecture du code seulement, rien n'est mesuré.** Les écrans lents vus par le client restent à préciser.

## Modules

| Module | Java | v7 | v8 | Reste à faire pour la v8 |
| --- | --- | --- | --- | --- |
| `plugin-carto` | 9 200 lignes | 1.0.2 | 2.0.0, `develop` active | améliorer |
| `module-cartography-solr` | 1 700 lignes | 1.0.2 | 2.0.0 | améliorer (cœur du problème) |
| `module-genericattributes-cartography` | 300 lignes | 1.0.2 | 2.0.0 | vérifier |
| `module-forms-cartography` | 250 lignes | 1.0.3 | 2.0.0 | vérifier |
| `module-workflow-forms-carto-unittree` | 3 600 lignes | 1.0.0 | **aucune** | migrer (D2) et corriger |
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
- `formsCartoTask` ne teste que le dernier polygone d'une couche qui en a plusieurs.
- `carto_coordonnee.coordonnee_x/y` sont en `float`, donc arrondis ; le GeoJSON garde la valeur exacte.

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
