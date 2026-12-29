# Tiny Hooks

Make small 3D-printable hooks to stick on a wall or a cabinet door with double-sided tape or glue, for keys, cables
and small tools. Set the peg's diameter and length and the plate's size, watch the 3D preview, and download the STL. Everything runs in the
browser: the hook is written in Swift with [Cadova](https://cadova.org) and compiled to WebAssembly, so there is no
server and nothing is uploaded.

The hook is a flat plate with a round peg leaning back 15°. The standard one is a 5 mm peg, 10 mm long, on a
20 × 10 × 2 mm plate. The plate is never made smaller than the peg plus 1 mm on each side. It prints as it is, plate
down, without supports.

## Layout

| Path | What it is |
|---|---|
| `Web/index.html` | The page: 3D preview and the sliders, which come from the model's own parameters |
| `Sources/TinyHook` | The hook model (Cadova, Swift) |
| `Sources/Customizer` | Exposes the model and its settings to the page |

## Build, run and test

This generator is part of the [Printerators](https://github.com/printerators/printerators.github.io) repository. From
its root:

```
scripts/build.sh tiny-hooks                    # needs the Swift 6.4.0 toolchain from swift.org
python3 -m http.server --directory _site 8000  # then open http://localhost:8000/tiny-hooks/
swift test                                     # the models
npm install && npm test                        # the pages, in a simulated browser (needs the built site)
```

Serve it over HTTP: opening the file directly does not work.

## Licence

MIT, see `LICENSE` at the root of the repository. The built site includes `licenses.html` with the licences of
Cadova and what it is built from.
