#!/bin/bash
# Makes the app icon in every size from art/logo.png, and the two copies the
# program carries: a small one for its bars and a large one for the About page. The picture is only
# scaled as a whole, never cut or recolored. Needs ImageMagick.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p pkg/icons
for s in 16 22 24 32 48 64 128 256 512; do
    convert art/logo.png -resize "${s}x$s" -background none -gravity center -extent "${s}x$s" -strip "pkg/icons/$s.png"
done
convert art/logo.png -resize 162x162 -strip art/logo-small.png
convert art/logo.png -resize 768x768 -strip art/logo-large.png
