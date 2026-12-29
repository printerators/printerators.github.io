#!/usr/bin/env bash
# Puts a generator's page into _site/<id>, on top of the customizer that generate-customizer built there: its
# index.html, its other scripts, the shared menu (shared/apps.js), and the model as one file for the Cadova
# Playground, if the generator has a playground-source.sh. scripts/build.sh runs it; run it alone after changing only
# the page.
set -euo pipefail
cd "$(dirname "$0")/.."

id=${1:?usage: scripts/finish-generator.sh <generator id>}
src="generators/$id" out="_site/$id"
[ -f "$out/customizer.js" ] || { echo "Build the model first: scripts/build.sh $id" >&2; exit 1; }

# Cadova marks its files with a version so browsers never mix two builds. Our page needs it too.
version=$(grep -o '?v=[0-9a-f]*' "$out/customizer.js" | head -1 | cut -c4-)
[ -n "$version" ] || { echo "Could not find the Cadova file version in $out/customizer.js" >&2; exit 1; }

# Our page replaces Cadova's own one. Cadova's worker and model files stay: our page uses them.
# Cadova writes its own page read-only, so remove it first (and any page left from an older build)
rm -f "$out/index.html" "$out/customizer.html"
sed "s/__CADOVA_VERSION__/$version/g" "$src/Web/index.html" > "$out/index.html"
find "$src/Web" -maxdepth 1 -name '*.js' -exec cp {} "$out/" \;
cp shared/apps.js "$out/"
if [ -x "$src/Scripts/playground-source.sh" ]; then
    "$src/Scripts/playground-source.sh" > "$out/cadova-model.swift"
fi
