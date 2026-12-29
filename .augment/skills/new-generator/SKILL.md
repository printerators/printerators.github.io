---
name: new-generator
description: Add a new generator to Printerators - a new parametric 3D-printable model with its web page at printerators.github.io/<id>/. Use when the user wants a new generator, a new model on the site, or to turn some Cadova code into a generator.
---

# Adding a generator

A generator is a folder in `generators/<id>/`, an entry in `Package.swift` and an entry in `shared/apps.js`. The id is
lowercase with hyphens, plural for things made in sets (`tiny-hooks`), and is the page's address.

1. **Copy the closest generator.** `tiny-hooks` is the simplest: one model, sliders, a 3D preview. `pegboard-hooks`
   has several shapes. `desk-hooks` shows a see-through object in the preview (the table).
   `cp -R generators/tiny-hooks generators/<id>`, then rename `Sources/TinyHook` and `Tests/TinyHookTests` to the
   new model's name.
2. **Package.swift**: add `Generator(id: "<id>", model: "<Model>", customizer: "<CamelCaseId>")`.
3. **The model** in `Sources/<Model>/`, with the `cadova-model` skill. **The settings** in
   `Sources/Customizer/main.swift`: one `@Parameter` per slider, with a range, step, unit and a one-line description.
4. **The page**, `Web/index.html`: title (`<Name> · Printerators`), the logo in the loading screen and favicon (a
   30 × 30 SVG in the site's colours: green #2f6f5e, wood #c9965b), the tagline, the preview's caption, the printing
   tips, the `STORAGE_KEY`, the `mountAppMenu($('apps'), '<id>')` id, the download's file name and the footer's
   source link (`.../tree/main/generators/<id>`).
5. **The list**, `shared/apps.js`: add `{ id, name, description, url, summary, logo }`. This adds it to every page's
   menu and to the landing page. `shared/apps.test.mjs` checks the list matches the folders.
6. **Tests**: the model's (hand-worked values, the extremes test) and `Web/page.test.mjs` (adapt the copied one: the
   settings, the default size, the download's name and size, saving, Share, reset).
7. **README.md** for the generator: what it makes, its layout, printing notes.
8. Build and test: `scripts/build.sh <id>`, `npm test`, `swift test`. Offer a local preview. Then deploy with the
   `deploy` skill, after the user agrees.
