#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

API_KEY="${GEMINI_API_KEY:-}"
MODEL="gemini-2.0-flash"
OUT="/data/data/com.termux/files/usr/tmp/ocr"
mkdir -p "$OUT"

usage() {
  echo "Usage: $0 [image.jpg]"
  echo "  Without an image, takes a photo with the camera."
  echo "  Set GEMINI_API_KEY (or paste it on first run)."
  exit 1
}

if [[ -z "$API_KEY" ]]; then
  read -rsp "Gemini API key: " API_KEY
  echo ""
  [[ -n "$API_KEY" ]] || { echo "No key."; exit 1; }
fi

if [[ $# -ge 1 ]]; then
  IMG="$1"
  [[ -f "$IMG" ]] || { echo "File not found: $IMG"; exit 1; }
else
  IMG="$OUT/photo_$(date +%s).jpg"
  termux-camera-photo "$IMG"
  [[ -f "$IMG" ]] || { echo "Camera failed. Install: pkg install termux-api"; exit 1; }
fi

B64=$(base64 -w0 "$IMG")

JSON=$(jq -n \
  --arg b64 "$B64" \
  --arg mime "$(file -b --mime-type "$IMG" 2>/dev/null || echo image/jpeg)" \
  '{contents:[{parts:[{text:"Extract ALL information from this image as completely and accurately as possible. Include every visible word, number, date, name, and any structured details (like tables or forms). Output raw extracted info in a clear format."},{inline_data:{mime_type:$mime,data:$b64}}]}]}')

RESP=$(curl -s "https://generativelanguage.googleapis.com/v1beta/models/$MODEL:generateContent?key=$API_KEY" \
  -H 'Content-Type: application/json' \
  -d "$JSON")

echo "$RESP" | jq -r '.candidates[0].content.parts[].text // "ERROR: " + (.error.message // "no result")'
