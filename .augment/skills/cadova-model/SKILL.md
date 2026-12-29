---
name: cadova-model
description: Write or change a parametric Cadova (Swift) model for a Printerators generator, and its tests. Use when creating or modifying a model in generators/*/Sources, making a part stronger, adding a setting, or testing geometry.
---

# Cadova models

- **Check the API** in `.build/checkouts/Cadova/Sources` (and `Cadova.docc/Examples.md`) before using a function;
  `swift build` is quick for checking.
- **Shape**: draw the side profile in 2D (`Rectangle`, `Circle`, `Polygon`, `.adding`, `.subtracting`,
  `.intersecting`, `.rounded(insideRadius:outsideRadius:)`) and `.extruded(height:topEdge:bottomEdge:)`. Say in a doc
  comment which way x and y run and where 0 is.
- **Printing**: no supports, flat on the bed. The layers are weakest between them, so loads should run along them:
  print hooks and brackets lying on their side. Bending strength grows with thickness squared and width linearly. Put
  material where the bending is, round inside corners on the load path, and design for PLA.
- **Gotchas**:
  - A chamfered or filleted extrusion leaves specks where a sharp convex corner meets an arc; round such corners
    (`.rounded(outsideRadius:)`) first. The test that the model is one solid catches it.
  - Rounding also rounds corners that must stay square (a clamp that seats on a table edge): subtract the space for
    the other part after rounding.
  - Shapes that touch only at a point or a tangent can come out as separate solids.
- **Settings**: `@Parameter("Label", in: min...max, step:, unit: "mm", description:)` in `Customizer/main.swift`. Ranges
  are what's printable and useful, not what the code survives. Rules between settings (a plate never smaller than its
  peg) go in the model, and also in the page if the sliders should show them.
- **Tests** (Swift Testing, `ModelFileGenerator.evaluate` and the evaluator's `bounds`, `measurements(...).volume`,
  `components`, and `surfaces(of:from:in:)` for rays):
  - A reference set of settings, with the expected size and volume worked out by hand in the comment above it; allow
    about 0.3 % for curves, which are made of segments.
  - Rays through the parts that matter (a gap, an opening, a thickness), with the arithmetic in the comment.
  - Every combination of the sliders' minimums and maximums gives one solid.
- **Playground**: a generator can have `Scripts/playground-source.sh`, which writes the model as one file for
  https://playground.cadova.org (copy `generators/desk-hooks/Scripts/playground-source.sh`). Its output is in the built
  site as `cadova-model.swift`; to hand it to the user: `generators/<id>/Scripts/playground-source.sh | pbcopy`.
