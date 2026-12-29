# Drawer Organizer

Plan a drawer organizer made of wooden planks and 3D-printed connectors. Enter the drawer size, place the
dividers, and download the connectors as STL files together with a list of the planks to cut. Everything runs
in the browser: the connectors are written in Swift with [Cadova](https://cadova.org) and compiled to WebAssembly, so there is no
server and nothing is uploaded.

## Layout

| Path | What it is |
|---|---|
| `Web/index.html` | The page: plan editor, panels, 3D preview |
| `Web/plan.js` | The plank logic: cut lengths, connector types, compartment sizes, moving dividers |
| `Web/layout.js` | Suggests a layout for a list of items |
| `Web/glyph.js` | The connector symbols |
| `Web/units.js` | Millimetres and inches: reading what is typed (`1/4`, `3 1/2`) and writing sizes |
| `Web/playground.js` | Builds the link that opens the models in the Cadova Playground |
| `Sources/Connectors` | The connector models (Cadova, Swift) |
| `Sources/Customizer` | Exposes the models and their settings to the page |
| `Scripts/playground-source.sh` | Writes the connector models as one Swift file for the Cadova Playground |

## Build, run and test

This generator is part of the [Printerators](https://github.com/printerators/printerators.github.io) repository. From
its root:

```
scripts/build.sh drawer-organizer              # needs the Swift 6.4.0 toolchain from swift.org
python3 -m http.server --directory _site 8000  # then open http://localhost:8000/drawer-organizer/
swift test                                     # the models
npm install && npm test                        # the pages, in a simulated browser (needs the built site)
```

Serve it over HTTP: opening the file directly does not work.

## Open the model in Cadova

The page links to the [Cadova Playground](https://playground.cadova.org) with the whole model as one Swift file in the link,
so you can read it, change it and see the result there. The file is generated from `Sources/` by
`Scripts/playground-source.sh`, so it always matches the site.

## Units

Switch between millimetres and inches at the top right. Sizes can be typed as `1/4`, `3 1/2`, `0.25"` or `6 mm` in either
unit, and cut lengths in inches are shown to the nearest 1/16. Everything is kept in millimetres inside, and the STL
files are always in millimetres, which is what slicers expect.

## Fitting your wood

Slot width is the plank thickness plus the **Clearance** setting: 0.3 mm by default, which suits PLA. PETG
usually wants 0.4 to 0.5 mm. Measure your plank, since a nominal 4 mm plywood can be anywhere from 3.5 to 4.3 mm,
and print the **fit test piece** (under Advanced) first: its five slots are 0.1 to 0.5 mm wider than the plank and
made like the connectors' slots, so you can find the clearance that suits your wood and printer before printing a
whole set.

## Licence

MIT, see `LICENSE` at the root of the repository. The built site includes `licenses.html` with the licences of
Cadova and what it is built from.
