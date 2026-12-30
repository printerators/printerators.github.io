# Printerators

Free generators for 3D-printable parts at https://printerators.github.io/. Each generator is a parametric model in
Swift, written with [Cadova](https://cadova.org) and compiled to WebAssembly, plus a static page that runs it in the
browser: the visitor sets sizes, sees a 3D preview and downloads an STL. There is no server.

This one repository holds everything and is published by GitHub Pages: the landing page at the top and each generator
at printerators.github.io/<id>/.

## Layout

| Path | What it is |
|---|---|
| `generators/<id>/` | One generator: `Sources/<Model>` (the model), `Sources/Customizer/main.swift` (its settings, as `@Parameter`s, and models), `Tests/<Model>Tests`, `Web/` (its page and page tests), `README.md` |
| `shared/apps.js` | The one list of generators (`APPS`), and the header breadcrumb and menu every page shows. Edit it here, never in `_site/` |
| `landing/` | The landing page. Its cards come from `APPS` (marker in `index.html`); images, `wordmark.png` (used by every page's header) and favicons |
| `Package.swift` | One Swift package: per generator a model library, an executable product named after its folder, and tests |
| `scripts/build.sh` | Builds everything, or the generators named, into `_site/` |
| `scripts/finish-generator.sh <id>` | Updates a generator's page in `_site/` without rebuilding its model |
| `scripts/build-landing.mjs` | Builds the landing page into `_site/` |
| `.github/workflows/publish.yml` | Builds and tests everything on every push and pull request; publishes from `main` |
| `.augment/skills/` | How to add a generator, write a Cadova model, and deploy |

## Commands

```
scripts/build.sh [id ...]                      # Swift → WebAssembly; first run takes several minutes
scripts/finish-generator.sh <id>               # after changing only generators/<id>/Web
node scripts/build-landing.mjs                 # after changing only landing/ or the list
python3 -m http.server --directory _site 8000  # preview; pick a free port
npm install && npm test                        # page tests (jsdom, with the real model); need the built site
swift test                                     # model tests; the extremes tests take a few minutes
swift test --filter <words from a test name>   # one test
```

Building for WebAssembly needs the Swift 6.4.0 toolchain from swift.org; Xcode's Swift can't, but runs `swift test`.
Page tests skip themselves, rather than fail, when their generator isn't built: check for "skipped 0".
In CI the model tests run on macOS: on Linux, Cadova's chamfer (its fallback for complex outlines) leaks memory, so
tests that build many chamfered models run out of it.

## Conventions

- Models: a 2D profile extruded, or simple solids, in millimetres. Shared measurements are `static let`s with a doc
  comment saying why. See `.augment/skills/cadova-model`.
- Tests state their expected values worked out by hand in a comment, never values copied from a run. Every generator
  has a test that every combination of its sliders' extremes gives one solid.
- Pages are built from the model's parameters: a new `@Parameter` gets its slider without page changes. Settings are
  kept in `localStorage`; Share puts them in the link (`#key=value`).
- Copy is short and plain, for people who print, not engineers. British spelling (centre, colour). Units in mm.
- Comments explain why, in full sentences, at the density of the code around them.
- Every page has: the Printerators breadcrumb and menu (`mountAppMenu`), the Google tag (GTM-P73WTJWC) right after
  `<head>`, and the footer with Printerators, Cadova, Source code and licences links.
- Supported material is PLA. Designs print without supports, oriented so loads run along the layers.

## Working here

- Ask before pushing: `main` deploys straight to the live site.
- Long builds and test runs go in the background; check their logs, and only trust a result from a run that started
  after the change it tests.
- Don't take screenshots unless asked. The audience is desktop first.
- After a deploy, check the live page serves the change (`curl` the page or a file and look for it).
- GitHub: the org is `printerators` on the free plan, so Pages only works for public repositories. Pages for this
  repository is set to deploy from GitHub Actions.
