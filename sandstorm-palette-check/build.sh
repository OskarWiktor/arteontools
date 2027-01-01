#!/bin/sh
# Builds the server and packs the Sandstorm package. Needs Go and the spk tool.
set -eu
cd "$(dirname "$0")"
mkdir -p dist/root
CGO_ENABLED=0 go build -trimpath -ldflags='-s -w -buildid=' -o dist/root/palette-check .
cp "$(go env GOROOT)/LICENSE" dist/go-license.txt
spk "$@"
