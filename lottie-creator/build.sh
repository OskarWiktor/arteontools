#!/bin/sh
# Joins the two source files and packs the ZIP that Lottie Creator accepts.
set -eu
cd "$(dirname "$0")"
rm -rf dist && mkdir dist
cat src/core.js src/plugin.js > dist/plugin.js
cp src/ui.html manifest.json dist/
(cd dist && zip -qX contrast-check-1.0.0.zip manifest.json plugin.js ui.html)
