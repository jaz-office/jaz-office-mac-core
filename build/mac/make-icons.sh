#!/bin/bash
# Значки Jaz для macOS (.icns) из SVG: программа и типы документов. Нужны rsvg-convert (brew librsvg) и iconutil.
# Запуск: make-icons.sh <папка svg> <sysui/desktop/icons>
set -euo pipefail
SVG=$1; OUT=$2
TMP=$(mktemp -d)

icns() {   # icns <svg> <имя.icns>
  local set="$TMP/$(basename "$2" .icns).iconset"
  mkdir -p "$set"
  for s in 16 32 128 256 512; do
    rsvg-convert -w $s -h $s "$1" -o "$set/icon_${s}x${s}.png"
    rsvg-convert -w $((s*2)) -h $((s*2)) "$1" -o "$set/icon_${s}x${s}@2x.png"
  done
  iconutil -c icns "$set" -o "$OUT/$2"
}

icns "$SVG/jaz.svg" main.icns
for n in text oasis-text text-template oasis-text-template master-document oasis-master-document oasis-web-template; do
  icns "$SVG/doc-matin.svg" "$n.icns"
done
for n in spreadsheet oasis-spreadsheet spreadsheet-template oasis-spreadsheet-template; do
  icns "$SVG/doc-keste.svg" "$n.icns"
done
for n in presentation oasis-presentation presentation-template oasis-presentation-template; do
  icns "$SVG/doc-korme.svg" "$n.icns"
done
for n in drawing oasis-drawing drawing-template oasis-drawing-template; do
  icns "$SVG/doc-syzba.svg" "$n.icns"
done
echo "Значки macOS: $(ls "$OUT"/*.icns | wc -l | tr -d ' ') файлов .icns"
