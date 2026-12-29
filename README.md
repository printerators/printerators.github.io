# Printerators

Free generators for 3D-printable parts: https://printerators.github.io/

Each generator makes a part that fits your things: you type in your sizes, check the 3D preview and download an STL
for your slicer. The models are written in Swift with [Cadova](https://cadova.org) and compiled to WebAssembly, so they
run in your browser: there is no server, and nothing is uploaded.

| Generator | |
|---|---|
| [Drawer Organizer](https://printerators.github.io/drawer-organizer/) | Dividers from wooden planks, joined by 3D-printed connectors |
| [Desk Hooks](https://printerators.github.io/desk-hooks/) | Hooks that clamp over a desk edge, for bags and backpacks |
| [Pegboard Hooks](https://printerators.github.io/pegboard-hooks/) | Hooks, tool holders and shelves for Skådis and pegboard |
| [Tiny Hooks](https://printerators.github.io/tiny-hooks/) | Small stick-on hooks for keys, cables and tools |
| [Egg Holder](https://printerators.github.io/egg-holder/) | A tray that holds eggs upright, sized to fit |

## Working on it

Everything is in this repository: each generator in `generators/<id>/`, the landing page in `landing/`, and what they
share in `shared/`. See `AGENTS.md` for the layout, commands and conventions.

```
scripts/build.sh                               # needs the Swift 6.4.0 toolchain from swift.org
python3 -m http.server --directory _site 8000  # then open http://localhost:8000
swift test                                     # the models
npm install && npm test                        # the pages, in a simulated browser
```

Every push to `main` builds, tests and publishes the site with GitHub Actions.

## Licence

MIT, see `LICENSE`. Each generator's page links to the licences of Cadova and what it is built from.
