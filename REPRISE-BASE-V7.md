# Reprise d'une base v7 par une image v8

Procédure pour passer un site CiteLibre en production (RendezVous, ServiceEZ, Particip'EZ) de
l'image v7 (2.0.x, Tomcat) à l'image v8 (3.0.x, Open Liberty) **en gardant sa base**.

Testée le 12/12/2026 sur le dump de démo RendezVous et le 23/12/2026 sur celui de Particip'EZ (voir le
journal). Le script de l'étape 1 a été vérifié sur les webapps v7 des trois applications ; la reprise
elle-même n'a pas encore été jouée sur ServiceEZ.

## Pourquoi une procédure

En v8, les scripts SQL sont joués par plugin-liquibase. Il compare la version de chaque composant
enregistrée dans `core_datastore` (`core.plugins.status.<plugin>.version`) aux versions cibles des
scripts d'upgrade.

Une base v7 n'enregistre aucune version. Au premier démarrage en v8, plugin-liquibase ne trouve pas de
table `DATABASECHANGELOG` et considère la base comme déjà à jour : il ne joue aucun script et enregistre
directement les versions v8. Le schéma reste en v7 alors que le datastore annonce la v8.

La reprise consiste à remettre les versions v7 dans le datastore après ce premier démarrage. Au
démarrage suivant, plugin-liquibase joue les scripts dont la version cible dépasse la version v7.

## Avant de commencer

- **Sauvegarde** de la base, restaurable : les scripts d'upgrade modifient le schéma et suppriment des
  données (voir « Ce que l'upgrade supprime »).
- **MariaDB** : sur une version antérieure à 10.10, démarrer le serveur avec
  `--explicit-defaults-for-timestamp=ON` (sinon `workflow_resource_workflow.lock_date` est créée
  `NOT NULL` et les ressources restent verrouillées 5 minutes, bug de plugin-workflow v8).
  À défaut, corriger la colonne après l'upgrade :
  `ALTER TABLE workflow_resource_workflow MODIFY lock_date TIMESTAMP NULL DEFAULT NULL;`
  puis `UPDATE workflow_resource_workflow SET lock_date = NULL;`.
- **Versions v7** : les relever sur le site v7 **avant** de le remplacer (étape 1). Elles ne sont
  écrites nulle part dans la base.

- **Tables MyISAM** : les bases créées par Lutece 7 en contiennent (244 tables sur 257 dans le dump de
  Particip'EZ). Les convertir en InnoDB avant le premier démarrage en v8, application arrêtée : les scripts v8
  créent des clés étrangères, impossibles vers une table MyISAM. Cette requête liste les commandes à lancer :
  ``SELECT CONCAT('ALTER TABLE `', table_name, '` ENGINE=InnoDB;') FROM information_schema.tables WHERE table_schema = DATABASE() AND engine = 'MyISAM';``

- **Schéma en retard** : une base v7 peut avoir manqué d'anciens scripts d'upgrade. Les images en beta-05 (core 8.1) refusent alors de
  démarrer. Vu sur le dump de démo RendezVous, à vérifier avant la reprise :
  - `genatt_response` a encore une colonne `id_file` : jouer `update_db_genericattributes-2.4.5-2.4.6.sql` (la colonne devient
    `file_key`, et `file_store` est ajoutée) ;
  - `workflow_task_notify_gru_history` ou `workflow_appointment_reminder` manque : la créer avec le script `create_db_*` du module
    (`workflow-notifygru`, `genericalert`), sans ses autres instructions, qui suppriment des tables.

  Pour trouver tous les écarts : comparer les colonnes (`information_schema.columns`) avec une base v8 créée vide par la même image.
- **Pictogrammes des couches de carte** (Particip'EZ) : `carto_data_layer_map_template.icon_image` doit désigner un fichier existant.
  Vider les références orphelines avant la reprise :
  `UPDATE carto_data_layer_map_template SET icon_image = NULL WHERE icon_image IS NOT NULL AND CONCAT(icon_image, '') NOT IN (SELECT CONCAT(id_file, '') FROM core_file);`

## Procédure

### 1. Relever les versions v7

Dans le conteneur v7 qui tourne (ou dans un webapp v7 construit depuis la branche `main` de
`packaging` avec le même profil), le script ci-dessous lit les descripteurs de plugins et la version du
core, et écrit le SQL de l'étape 3. `WEBINF` est le dossier `WEB-INF` du webapp v7 (dans l'image v7 :
`/usr/local/tomcat/webapps/<app>/WEB-INF`, à vérifier).

```bash
WEBINF=/usr/local/tomcat/webapps/citelibre-rendezvous/WEB-INF
{
  echo "-- v7 versions read from $WEBINF"
  core=$(ls "$WEBINF"/lib | sed -n 's/^lutece-core-\(.*\)\.jar$/\1/p')
  echo "UPDATE core_datastore SET entity_value = '$core' WHERE entity_key = 'core.plugins.status.core.version';"
  keys="'core.plugins.status.core.version', 'core.plugins.status.xmltransformer.version'"
  for f in "$WEBINF"/plugins/*.xml; do
    n=$(grep -m1 -o '<name>[^<]*' "$f" | cut -c7-)
    v=$(grep -m1 -o '<version>[^<]*' "$f" | cut -c10-)
    echo "UPDATE core_datastore SET entity_value = '$v' WHERE entity_key = 'core.plugins.status.$n.version';"
    keys="$keys, 'core.plugins.status.$n.version'"
  done
  echo "-- components new in v8: their create scripts must run (xmltransformer excepted)"
  echo "DELETE FROM core_datastore WHERE entity_key LIKE 'core.plugins.status.%.version' AND entity_key NOT IN ($keys);"
  echo "DELETE FROM core_datastore WHERE entity_key LIKE 'core.theme.status.%.version';"
} > takeover-v7.sql
```

Garder `takeover-v7.sql` avec la sauvegarde.

### 2. Premier démarrage en v8

Déployer l'image v8 sur la base v7, attendre qu'elle réponde (`/health` à `UP`), puis l'arrêter.
Ce démarrage ne joue aucun script : il enregistre seulement les versions v8.

### 3. Remettre les versions v7

Appliquer `takeover-v7.sql` sur la base, l'application étant arrêtée.

Ce que fait ce SQL :

- **core et plugins présents en v7** : leur version revient à la version v7 ; leurs scripts d'upgrade
  v8 seront joués ;
- **composants nouveaux en v8** (pour RendezVous : `appointment-importer` et le thème `citelibre`) :
  leur clé est supprimée, pour que leur script de création soit joué ;
- **`xmltransformer`** : sa version v8 est gardée. Ses tables `core_style*` viennent du core v7 et
  existent déjà ; son script de création les supprimerait.

### 4. Second démarrage

Redémarrer l'application. Les scripts d'upgrade sont joués : sur la démo RendezVous, 31 changesets
(core 7.1.8 → 8.0.2 en beta-04, appointment, workflow, genericattributes, solr, profiles, mydashboard…), sans
erreur. Surveiller les logs : une erreur Liquibase arrête le démarrage.

Compléter les droits, que les scripts d'upgrade ne donnent pas (sans le premier, le BO refuse l'accès au détail des
réponses des formulaires) :

```sql
-- droit global du super administrateur, présent dans une base v8 neuve
INSERT INTO core_admin_role_resource (role_key, resource_type, resource_id, permission)
  SELECT 'super_admin', '*', '*', '*' FROM DUAL
  WHERE NOT EXISTS (SELECT 1 FROM core_admin_role_resource WHERE role_key = 'super_admin' AND resource_type = '*');
-- nouveaux droits v8, à donner aux administrateurs du site (ici admin@citelibre.org)
INSERT IGNORE INTO core_user_right (id_right, id_user)
  SELECT r.id_right, u.id_user FROM core_admin_right r, core_admin_user u WHERE u.access_code = 'admin@citelibre.org';
```

Le core 8.1 affiche les textes tels qu'ils sont stockés. Ses scripts décodent les anciennes entités HTML (`&#39;`, `&amp;`…) dans ses
tables et dans celles de plusieurs modules, mais pas dans les titres de `plugin-blog` : chercher `&#39;` dans `blog_blog.content_label`
et `blog_versions.content_label`.

Vérifier ensuite :

- `/health` à `UP` ;
- le schéma en v8 : `core_mode` n'existe plus, `core_portlet.id_template` existe ;
- les données : formulaires, rendez-vous, demandes ;
- le BO et le FO (connexion, une action de workflow).

Un démarrage suivant ne rejoue rien.

## Ce que l'upgrade supprime

- Les anciens styles XSL (`core_style`, ids 3 à 8) : supprimés par les scripts du core 7.1.9 et 8.0.2,
  c'est voulu par le core. Les portlets qui les utilisaient sont à vérifier avant (la démo n'en a pas).

## Points à vérifier par application

- **Particip'EZ** : testée, 126 changesets sans erreur. Au premier démarrage (étape 2), le FO répond en erreur
  500 : c'est attendu, le schéma n'est pas encore à jour. Centrer ensuite la carte : la v7 forçait Accra dans un
  gabarit surchargé, supprimé en v8, et le modèle de carte vaut (0, 0) :
  `UPDATE carto_map_template SET center_map_x = 5.55602, center_map_y = -0.1969, default_zoom = 13 WHERE id_modele_carte = 1;`
- **Particip'EZ, demandes hors zone** : en v7, une demande sans unité trouvée passait sans affectation. En v8, elle est
  refusée et l'usager a une erreur 500 (LUT-36138). Avant l'ouverture au public, ajouter une unité par défaut dans le BO :
  tâche d'affectation automatique de l'action d'arrivée, une règle par type de problème vers l'unité voulue, **après**
  toutes les règles existantes (la première règle qui correspond l'emporte). Exemple : dump de `demo`.
- **Cache du datastore (toutes les applications)** : l'upgrade garde la valeur de la base v7. S'il est désactivé, chaque
  page fait des milliers de requêtes SQL. Avant un démarrage :
  `UPDATE core_datastore SET entity_value = '1' WHERE entity_key = 'core.cache.status.DatastoreCacheService.enabled';`
- **ServiceEZ** : procédure non testée. Le SQL généré à l'étape 1 s'adapte aux plugins
  de chaque application, mais la liste des composants nouveaux en v8 est à relire.
- **Comptes (RendezVous)** : les comptes BO et FO viennent de Keycloak (OAuth2) ; l'image v8 n'utilise
  plus les tables de mylutece-database.
