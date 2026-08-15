#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
LOG=/data/data/com.termux/files/usr/tmp/ocr_sync.log

log() { echo "$(date +'%Y-%m-%d %H:%M:%S') $1" >> "$LOG"; }

log "sync: start"

if ! git pull --rebase --autostash origin main >> "$LOG" 2>&1; then
  log "sync: pull failed (offline or conflict) — skipping"
  exit 1
fi

git add -A

if git diff --cached --quiet; then
  log "sync: no changes to commit"
  exit 0
fi

git commit -m "Auto-sync $(date +'%Y-%m-%d %H:%M')" >> "$LOG" 2>&1
git push origin main >> "$LOG" 2>&1
log "sync: pushed"
