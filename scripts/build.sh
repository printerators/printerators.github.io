#!/usr/bin/env bash
# Builds the whole site into ./_site: the landing page at the top and each generator in _site/<id>/, as GitHub Pages
# serves them at printerators.github.io/ and printerators.github.io/<id>/.
#
#   scripts/build.sh                       every generator and the landing page
#   scripts/build.sh tiny-hooks desk-hooks  only those generators, and the landing page
#
# Compiling the models to WebAssembly needs the Swift 6.4.0 toolchain from swift.org (Xcode's Swift can't). In CI,
# Cadova's action installs it and says where in CADOVA_WASM_TOOLCHAIN. After changing only a page (generators/<id>/Web),
# scripts/finish-generator.sh <id> updates it without rebuilding the model.
set -euo pipefail
cd "$(dirname "$0")/.."

swift="${CADOVA_WASM_TOOLCHAIN:+$CADOVA_WASM_TOOLCHAIN/usr/bin/}swift"
if [ $# -gt 0 ]; then ids=("$@"); else ids=($(ls generators)); fi

for id in "${ids[@]}"; do
    [ -d "generators/$id" ] || { echo "No generator called $id in generators/" >&2; exit 1; }
    echo "== $id"
    "$swift" package --allow-network-connections all:443 --allow-writing-to-package-directory \
        generate-customizer --product "$id" --output "_site/$id" \
        --source-url "https://github.com/printerators/printerators.github.io/tree/main/generators/$id"
    scripts/finish-generator.sh "$id"
done

node scripts/build-landing.mjs
echo "Site ready in ./_site. Preview with: python3 -m http.server --directory _site 8000"
