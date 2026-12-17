#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FONT_ARGS=()

if [ -d "/system/fonts" ]; then
  FONT_ARGS+=(--font-path /system/fonts)
fi

mkdir -p "$ROOT_DIR/web/assets" "$ROOT_DIR/preview"
rm -f "$ROOT_DIR"/preview/page-*.png "$ROOT_DIR"/preview/id-page-*.png

echo "Compiling 5-page Typst PDF (EN)..."
typst compile "${FONT_ARGS[@]}" "$ROOT_DIR/typst/main.typ" "$ROOT_DIR/web/assets/portfolio.pdf"

echo "Rendering PNG previews (EN)..."
typst compile "${FONT_ARGS[@]}" --ppi 144 "$ROOT_DIR/typst/main.typ" "$ROOT_DIR/preview/page-{p}.png"

echo "Compiling 5-page Typst PDF (ID)..."
typst compile "${FONT_ARGS[@]}" "$ROOT_DIR/typst/main-id.typ" "$ROOT_DIR/web/assets/portfolio-id.pdf"

echo "Rendering PNG previews (ID)..."
typst compile "${FONT_ARGS[@]}" --ppi 144 "$ROOT_DIR/typst/main-id.typ" "$ROOT_DIR/preview/id-page-{p}.png"

echo "Done:"
echo "  PDF (EN): $ROOT_DIR/web/assets/portfolio.pdf"
echo "  PDF (ID): $ROOT_DIR/web/assets/portfolio-id.pdf"
echo "  Web:      $ROOT_DIR/web/index.html"
echo "  Preview:  $ROOT_DIR/preview/page-*.png & id-page-*.png"
