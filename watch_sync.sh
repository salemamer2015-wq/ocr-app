#!/data/data/com.termux/files/usr/bin/bash
PROJ=/storage/emulated/0/my-project
LOCK=/data/data/com.termux/files/usr/tmp/ocr_watch.lock
LOG=/data/data/com.termux/files/usr/tmp/ocr_sync.log

cd "$PROJ" || exit 1

while true; do
  if mkdir "$LOCK" 2>/dev/null; then
    if ! git diff --quiet || ! git diff --cached --quiet || [ -n "$(git ls-files --others --exclude-standard)" ]; then
      echo "$(date +'%Y-%m-%d %H:%M:%S') watch: change detected -> sync" >> "$LOG"
      bash "$PROJ/sync.sh"
    fi
    rmdir "$LOCK" 2>/dev/null
  fi
  sleep 10
done
