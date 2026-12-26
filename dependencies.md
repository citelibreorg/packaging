# Dépendances de la v8

_Relevé du 2026-12-25 avec Maven 3.9.12, starters 8.0.0-beta-05 (core 8.1.0-beta-01). Le rapport sur les plages de versions de la v7
est sur la branche `main`._

## Principe

En v7, il fallait figer à la main chaque plage de versions ouverte (`[x,)`). En v8, le **BOM de Lutece** (`lutece-bom`) fixe les versions :

- `lutece.bom.version` est la seule version à changer pour passer à une autre version de Lutece, avec celle du parent `lutece-site-pom`. Vérifier ensuite
  les gabarits du thème, les surcharges de configuration et les dumps de `demo` et d'`ops` ;
- chaque profil part d'un **starter**, complété par les plugins propres au service, déclarés sans version ;
- seul ce qui n'est pas dans le BOM a une propriété de version dans `pom.xml`. Une version imposée se déclare **avant** l'import du BOM ;
- le dépôt des SNAPSHOT de Lutece n'est pas déclaré dans notre `pom.xml`.

| Profil | Starter | Dépendances | SNAPSHOT |
|---|---|---|---|
| `rendezvous` | `appointment-starter` | 215 | 2 |
| `participez` | `forms-starter` | 234 | 6 |
| `serviceez` | `forms-starter` | 208 | 2 |

## Versions hors du BOM

Les SNAPSHOT ne sont pas publiées : il faut les construire en local (`mvn install`) avant de construire une image, et la CI échoue tant
qu'elles manquent. À remplacer par la version publiée dès qu'elle sort.

| Artefact | Version | Profils | En attente de |
|---|---|---|---|
| `site-theme-citelibre` | 2.0.0-SNAPSHOT | tous | publication du thème |
| `plugin-adminauthenticationoauth2` | 2.0.0-SNAPSHOT | tous | [LUT-36361](https://dev.lutece.paris.fr/bugtracker/issues/36361) |
| `plugin-carto` | 2.0.1-SNAPSHOT | `participez` | [LUT-36351](https://dev.lutece.paris.fr/bugtracker/issues/36351), et les gabarits pour le core 8.1 |
| `module-cartography-solr` | 2.0.1-SNAPSHOT | `participez` | [LUT-33273](https://dev.lutece.paris.fr/bugtracker/issues/33273), et les gabarits pour le core 8.1 |
| `module-forms-cartography` | 2.0.1-SNAPSHOT | `participez` | [LUT-36352](https://dev.lutece.paris.fr/bugtracker/issues/36352) |
| `module-workflow-forms-carto-unittree` | 2.0.0-SNAPSHOT | `participez` | [LUT-36353](https://dev.lutece.paris.fr/bugtracker/issues/36353) |
| `module-genericattributes-cartography` | 2.0.0 | `participez` | rien, version publiée |

L'état des PR est dans le [journal](JOURNAL-MIGRATION-V8.md).

## Exclusions

`module-workflow-formstopdf` et `plugin-htmltopdf` sont retirés de `forms-starter` (`participez` et `serviceez`) : avec les versions
actuelles, le deuxième démarrage échoue ([LUT-36018](https://dev.lutece.paris.fr/bugtracker/issues/36018)). À remettre avec les versions
corrigées.

## Gabarits surchargés

| Gabarit de Lutece | Applications | Pourquoi | À retirer |
|---|---|---|---|
| `skin/plugins/mylutece/includes/user_login_multi_include.html` (`plugin-mylutece` 5.1.0-beta-01) | toutes | lien du bouton « S'authentifier » mal formé ([LUT-36413](https://dev.lutece.paris.fr/bugtracker/issues/36413)) | dès que le BOM embarque la version corrigée de `plugin-mylutece` |

Une surcharge remplace le fichier entier : la comparer à celui du plugin à chaque changement de version du BOM.

## Vérifier un profil

```bash
# arbre des dépendances
mvn dependency:tree -Passembly,rendezvous
# versions embarquées ; ajouter « | grep SNAPSHOT » pour les SNAPSHOT
mvn dependency:list -Passembly,rendezvous
```
