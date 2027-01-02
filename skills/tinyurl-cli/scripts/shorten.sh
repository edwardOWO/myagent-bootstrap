#!/usr/bin/env bash
# Shorten a URL via a provider's free API (no account needed).
# Usage: shorten.sh <url> [provider]
#   provider: tinyurl (default) | isgd | vgd
set -euo pipefail

URL="${1:?Usage: shorten.sh <url> [tinyurl|isgd|vgd]}"
PROVIDER="${2:-tinyurl}"

case "$PROVIDER" in
  tinyurl)
    RESP=$(curl -sf --max-time 15 "https://tinyurl.com/api-create.php?url=${URL}")
    # Error responses come back as plain text, not a URL
    if [[ ! "$RESP" =~ ^https?:// ]]; then
      echo "Error: tinyurl refused the request: $RESP" >&2
      exit 1
    fi
    echo "$RESP"
    ;;
  isgd)
    ENCODED=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1], safe=''))" "$URL")
    curl -sf --max-time 15 "https://is.gd/create.php?format=simple&url=${ENCODED}"
    ;;
  vgd)
    ENCODED=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1], safe=''))" "$URL")
    curl -sf --max-time 15 "https://v.gd/create.php?format=simple&url=${ENCODED}"
    ;;
  *)
    echo "Error: unknown provider '$PROVIDER' (use tinyurl|isgd|vgd)" >&2
    exit 1
    ;;
esac