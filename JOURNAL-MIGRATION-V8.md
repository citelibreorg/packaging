# Journal d'avancement : migration de CiteLibre vers Lutece 8

Complète [MIGRATION-V8.md](MIGRATION-V8.md), qui reste la référence pour le plan, les choix et les
décisions D1 à D7. Ce journal trace ce qui a été fait, quand, et où le reprendre. Entrées les plus
récentes en haut.

## État actuel

| Chantier | Dépôt / branche | État |
|---|---|---|
| Plan de migration | `packaging` / `migration-v8` | ✅ rédigé, poussé (`82d92b7`) |
| `library-theme-citelibre` | `develop` | ✅ correctifs v7 poussés (`bf26315`) |
| `library-theme-citelibre` | `migration-v8` | 🗑️ migrée (`64ff402`) puis **abandonnée en v8** ; branche inutilisée |
| `theme-citelibre` | `develop_core8` | 🟡 parent 8.0.4 et clés `portal.theme.*` poussés (`94baebf`) ; mentions de Paris en attente (D7) ; non publié |
| Publication des thèmes sur dev.lutece.paris.fr | équipe Lutece | ⛔ à demander : rebrancher Jenkins et site-release sur `citelibreorg` |
| `plugin-adminauthenticationoauth2` (D1) | lutece-platform | ⏳ à faire, bloquant pour les 3 applis |
| `module-workflow-forms-carto-unittree` (D2) | lutece-platform | ⏳ à faire, bloquant pour Particip'EZ |
| Pom v8 et runtime Liberty | `packaging` / `migration-v8` | ⏳ à faire (ServiceEZ en premier) |
| RendezVous, Particip'EZ, ServiceEZ | `packaging`, `demo`, `ops` | ⏳ à faire |

## Points ouverts

- **D1 à D4, D6, D7** : voir [MIGRATION-V8.md](MIGRATION-V8.md) §9.
- **D7 (mentions de Paris dans le thème v8)** : à poser au point d'avancement du **vendredi 04/12/2026**
  (rappel programmé à 14h). Rien n'est modifié d'ici là.
- **Demande à l'équipe Lutece** : rebrancher Jenkins (SNAPSHOT) et site-release sur les dépôts
  `citelibreorg`, et prévoir la publication des plugins qu'on migrera (D1, D2).
- **Non testé sur un site qui tourne** :
  - les correctifs v7 de `library-theme-citelibre` (libellés de la page « Propriétés du site » du BO) ;
  - le thème v8 de `develop_core8`.
- **Hors périmètre, noté** : `theme-citelibre` (v7, `develop`) utilise
  `themecitelibre.site_property.theme.checkbox` mais ne l'insère pas dans son SQL d'init ; le réglage
  n'apparaît donc pas dans le BO.

## Journal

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

1. Demander à l'équipe Lutece le raccordement Jenkins / site-release (prérequis de toute publication).
2. Poser D7 au point du vendredi 04/12/2026.
3. Migrer `plugin-adminauthenticationoauth2` en v8 (D1).
4. Pom `packaging` v8 et runtime Liberty, ServiceEZ en premier.
