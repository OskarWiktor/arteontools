#!/bin/sh
# Builds the XPI file for the Pale Moon Add-ons Site.
cd "$(dirname "$0")" || exit 1
out=../downloads/arteontools-palemoon-1.0.0.xpi
rm -f "$out"
zip -qrX "$out" install.rdf chrome.manifest bootstrap.js icon.png LICENSE content locale
