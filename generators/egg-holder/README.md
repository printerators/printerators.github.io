# Egg Holder

Make a 3D-printable tray that holds eggs upright: a plate with a hole for each egg, on two rails, so the eggs hang
through the holes with room under them. Set the tray's width, length and height, watch the 3D preview, and download
the STL. Everything runs in the browser: the model is written in Swift with [Cadova](https://cadova.org) and compiled
to WebAssembly, so there is no server and nothing is uploaded.

The holes are 38 mm, for medium to large eggs, and 46 mm apart. A tray gets as many as fit, with 4 mm of plate at the
edges, in whichever pattern fits most: a honeycomb, a honeycomb shifted every other row, or a square grid. The
standard 138 × 248 mm tray holds 15. The plate is 4 mm thick up to 160 mm wide and thickens to 6 mm at 250, so a wide
tray full of eggs stays flat. It prints upside down, plate on the bed, without supports.

## Layout

| Path | What it is |
|---|---|
| `Web/index.html` | The page: 3D preview and the sliders, which come from the model's own parameters |
| `Sources/EggPlate` | The holder model (Cadova, Swift), with the layout of the holes |
| `Sources/Customizer` | Exposes the model and its settings to the page |

## Build, run and test

This generator is part of the [Printerators](https://github.com/printerators/printerators.github.io) repository. From
its root:

```
scripts/build.sh egg-holder                    # needs the Swift 6.4.0 toolchain from swift.org
python3 -m http.server --directory _site 8000  # then open http://localhost:8000/egg-holder/
swift test                                     # the models
npm install && npm test                        # the pages, in a simulated browser (needs the built site)
```

Serve it over HTTP: opening the file directly does not work.

## Licence

MIT, see `LICENSE` at the root of the repository. The built site includes `licenses.html` with the licences of
Cadova and what it is built from.
