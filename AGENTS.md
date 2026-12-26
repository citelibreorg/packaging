# AGENTS.md

## What this repo is

CiteLibre packaging: assembles Lutece core + plugins (from the `dev.lutece.paris.fr`
repositories) into three deployable services — `citelibre-rendezvous`,
`citelibre-serviceez`, `citelibre-participez` — and builds their Docker images (Jib).
There is **no application source code**: no Java files, nothing here compiles app code.
Changes are pom profiles, Lutece webapp configuration (`webapp/WEB-INF`), Open Liberty runtime
configuration (`runtime/liberty`), and documentation.

Branches: `migration-v8` is Lutece 8 (this file), `main` is Lutece 7 (Tomcat, versions pinned by
hand). The plan and the progress of the migration are in `MIGRATION-V8.md` and
`JOURNAL-MIGRATION-V8.md`: update the journal after each step.

CiteLibre is split into three sibling repositories (usually cloned side by side):

- `packaging` (this one): Maven assembly + Docker image build.
- `demo`: Docker Compose stack (shared platform + one compose per service, `.env`, SQL
  init scripts) and Cypress e2e tests. Running an image built here happens there.
- `ops`: Kubernetes deployment (Bundlebee descriptors, Minikube scripts).

Do not add compose files, SQL init scripts, k8s descriptors or e2e tests here.

## Toolchain

- Maven 3.9.x (3.9.12 is known to work) + Java 21, checked by the enforcer plugin. With Maven
  3.6.3, `lutece-maven-plugin` 7.2.1 fails (`NoSuchMethodError`).
  A `.sdkmanrc` can pin both locally: it is git-ignored, so a fresh clone has none.
  CI uses Java 21 Zulu.
- **There is no `mvnw` wrapper in this repo.** Use `mvn`.
- CI (`.github/workflows/maven.yml`) builds only the `rendezvous` profile. It cannot pass until the
  artifacts built locally (see "Dependencies") are published.

## Build commands

```bash
# A profile is mandatory: packaging is lutece-site, there is no default profile
mvn package -Passembly,rendezvous         # also: serviceez, participez
mvn clean package -Passembly,rendezvous,docker  # + image in the local Docker daemon (Jib dockerBuild)
```

- Output is the exploded webapp `target/citelibre-<app>/`. Jib image:
  `citelibre/packaging-<app>:<version>`, the name the tag workflow
  (`docker.yml`, tag `<app>-<version>`) pushes to Docker Hub.
- The per-profile `citelibre.packaging.version` in `pom.xml` is the app/image version.
  When bumping it, also bump `CITELIBRE_IMAGE_VERSION` in the app's `.env` of the `demo`
  repository and the image version used by `ops`.
- lutece-maven-plugin also reads local configuration from `~/lutece/conf/<artifactId>/`.
- A license check (BSD 2-Clause header) runs in the `validate` phase of every build.
  New `.java/.xml/.properties/.yaml` files need the header; `mvn license:format` fixes it.

## Dependencies

Details in `dependencies.md`.

- The versions come from the Lutece BOM (`lutece.bom.version`, imported in `dependencyManagement`).
  Moving to another Lutece release: change this property and the parent version, then check the
  theme templates, the configuration overrides and the SQL dumps of `demo` and `ops`.
- Each profile is a Lutece starter (`appointment-starter` or `forms-starter`) plus the extra
  plugins of the service, **without a version** when the BOM manages them.
- Only what is outside the BOM has a version property (theme, admin OAuth2 plugin, cartography).
  An override must be declared **before** the BOM import to win.
- The SNAPSHOTs are intentional: they are not published yet and are built locally
  (`mvn install`). Replace each of them by its release as soon as it is out.
- The PDF export modules are excluded from `forms-starter` (LUT-36018, see the comment in `pom.xml`).
- Lutece 8.1 templates escape by default, and the `params` of a macro is a map: check it in every
  module taken outside the BOM.
- Verify resolution with `mvn dependency:tree -Passembly,<profile>` and
  `mvn dependency:list -Passembly,<profile>`.

## Running the images

Local run (docker compose, platform first) and e2e tests live in the `demo` repository,
Kubernetes deployment in the `ops` repository. See their `AGENTS.md`.

## Other

- `citelibre-documentation/` is a standalone Maven project (yupiik-tools minisite /
  AsciiDoc for citelibre.org), not part of the root build.
- Per-app layout: `citelibre-<app>/webapp/` (overrides of the Lutece webapp, incl. `WEB-INF/conf`
  and `WEB-INF/plugins/plugins.dat`, the plugins enabled at the first start).
- `runtime/liberty/` (`server.xml`, `server.env`) is shared by the three applications. Only `@...@`
  is filtered by Maven: `${...}` belongs to Liberty. The datasource is `jdbc/portal`.
- The database schema is created and upgraded by Liquibase at startup. Taking over a Lutece 7
  database: `REPRISE-BASE-V7.md`.
- Docker Hub publishing is driven by `docker.yml` on tags `<app>-<version>`, for instance
  `rendezvous-3.0.0` or `rendezvous-3.0.0-beta-01`.

## Community files

- `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md` and `SECURITY.md` are identical copies in
  `packaging`, `demo`, `ops` and the org `.github` repository (org-wide default). When
  changing one, apply the same change to all four copies. Keep their links relative
  (`CODE_OF_CONDUCT.md`, `SECURITY.md`) or absolute and repo-independent.
- Issue and pull request templates live only in the org `.github` repository; do not add
  a `.github/ISSUE_TEMPLATE/` here, it would replace all the org templates.
