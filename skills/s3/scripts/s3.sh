#!/usr/bin/env bash
set -euo pipefail

# S3 helper — wraps common AWS CLI S3 operations
# Works with any S3-compatible service (AWS S3, TWCC COS, MinIO, etc.)
#
# Usage: s3.sh <command> [args...]
#
# Commands:
#   ls [prefix]                    List objects (optionally filtered by prefix)
#   ls-buckets                     List all buckets
#   upload <local> <s3-path>       Upload file to s3://bucket/key
#   download <s3-path> <local>     Download file from s3://bucket/key
#   rm <s3-path>                   Delete object
#   rm-recursive <s3-path>         Delete all objects under prefix
#   sync <local> <s3-path>         Sync local dir to S3 (safe, idempotent)
#   sync-back <s3-path> <local>    Sync S3 prefix to local dir
#   url <s3-path> [--expire N]     Generate presigned URL (default 7 days)
#   cat <s3-path>                  Stream object content to stdout
#   head <s3-path>                 Show object metadata
#   size <s3-path>                 Show total size of prefix in human-readable
#   mkdir <s3-path>                Create "folder" (zero-byte placeholder)
#   cp <src> <dst>                 Copy between S3 paths (cross-bucket supported)
#   mv <src> <dst>                 Move (copy + delete)
#   find <pattern> [prefix]        Search keys by glob pattern
#
# Environment:
#   S3_ENDPOINT_URL  Override endpoint URL (default: https://cos.twcc.ai)

ENDPOINT="${S3_ENDPOINT_URL:-https://cos.twcc.ai}"

AWS() {
  aws --endpoint-url "$ENDPOINT" "$@"
}

usage() {
  cat <<'EOF'
Usage: s3.sh <command> [args...]

Commands:
  ls [prefix]                    List objects under prefix
  ls-buckets                     List all buckets
  upload <local> <s3-path>       Upload file
  download <s3-path> <local>     Download file
  rm <s3-path>                   Delete object
  rm-recursive <s3-path>         Delete all objects under prefix
  sync <local> <s3-path>         Sync local dir → S3
  sync-back <s3-path> <local>    Sync S3 prefix → local dir
  url <s3-path> [--expire N]     Presigned URL (default 7 days)
  cat <s3-path>                  Stream object to stdout
  head <s3-path>                 Show object metadata (JSON)
  size <s3-path>                 Total size of prefix (human-readable)
  mkdir <s3-path>                Create folder placeholder
  cp <src> <dst>                 Copy S3 object
  mv <src> <dst>                 Move S3 object
  find <pattern> [prefix]        Search keys by glob pattern
EOF
  exit 1
}

parse_s3() {
  # Extract bucket and key from s3://bucket/key
  local s3="$1"
  BUCKET=$(echo "$s3" | sed 's|^s3://||' | cut -d'/' -f1)
  KEY=$(echo "$s3" | sed 's|^s3://[^/]*/*||')
}

cmd="${1:-}"
shift || true

case "$cmd" in
  ls)
    prefix="${1:-}"
    if [ -n "$prefix" ]; then
      AWS s3 ls "s3://${prefix}" --recursive --human-readable 2>/dev/null || true
    else
      AWS s3 ls --human-readable
    fi
    ;;

  ls-buckets)
    AWS s3 ls --human-readable
    ;;

  upload)
    local="${1:?Usage: s3.sh upload <local> <s3-path>}"
    s3_path="${2:?Usage: s3.sh upload <local> <s3-path>}"
    AWS s3 cp "$local" "$s3_path"
    ;;

  download)
    s3_path="${1:?Usage: s3.sh download <s3-path> <local>}"
    local="${2:?Usage: s3.sh download <s3-path> <local>}"
    AWS s3 cp "$s3_path" "$local"
    ;;

  rm)
    s3_path="${1:?Usage: s3.sh rm <s3-path>}"
    AWS s3 rm "$s3_path"
    ;;

  rm-recursive)
    s3_path="${1:?Usage: s3.sh rm-recursive <s3-path>}"
    read -p "Delete ALL objects under ${s3_path}? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
      AWS s3 rm "$s3_path" --recursive
    else
      echo "Aborted."
    fi
    ;;

  sync)
    local="${1:?Usage: s3.sh sync <local> <s3-path>}"
    s3_path="${2:?Usage: s3.sh sync <local> <s3-path>}"
    AWS s3 sync "$local" "$s3_path" --delete
    ;;

  sync-back)
    s3_path="${1:?Usage: s3.sh sync-back <s3-path> <local>}"
    local="${2:?Usage: s3.sh sync-back <s3-path> <local>}"
    AWS s3 sync "$s3_path" "$local"
    ;;

  url)
    s3_path="${1:?Usage: s3.sh url <s3-path> [--expire N]}"
    expire=604800  # default 7 days
    if [ "${2:-}" = "--expire" ] && [ -n "${3:-}" ]; then
      expire="$3"
    elif [ -n "${2:-}" ] && [[ "${2:-}" =~ ^[0-9]+$ ]]; then
      expire="$2"
    fi
    AWS s3 presign "$s3_path" --expires-in "$expire"
    ;;

  cat)
    s3_path="${1:?Usage: s3.sh cat <s3-path>}"
    AWS s3 cp "$s3_path" -
    ;;

  head)
    s3_path="${1:?Usage: s3.sh head <s3-path>}"
    parse_s3 "$s3_path"
    AWS s3api head-object --bucket "$BUCKET" --key "$KEY" --output json
    ;;

  size)
    s3_path="${1:?Usage: s3.sh size <s3-path>}"
    AWS s3 ls "$s3_path" --recursive --summarize --human-readable 2>/dev/null | tail -1
    ;;

  mkdir)
    s3_path="${1:?Usage: s3.sh mkdir <s3-path>}"
    # Ensure trailing slash for folder
    [[ "$s3_path" != */ ]] && s3_path="${s3_path}/"
    bucket=$(echo "$s3_path" | sed 's|^s3://||' | cut -d'/' -f1)
    key=$(echo "$s3_path" | sed 's|^s3://[^/]*/*||')
    AWS s3api put-object --bucket "$bucket" --key "$key" --body /dev/null
    echo "Created: $s3_path"
    ;;

  cp)
    src="${1:?Usage: s3.sh cp <src> <dst>}"
    dst="${2:?Usage: s3.sh cp <src> <dst>}"
    AWS s3 cp "$src" "$dst"
    ;;

  mv)
    src="${1:?Usage: s3.sh mv <src> <dst>}"
    dst="${2:?Usage: s3.sh mv <src> <dst>}"
    AWS s3 mv "$src" "$dst"
    ;;

  find)
    pattern="${1:?Usage: s3.sh find <pattern> [prefix]}"
    prefix="${2:-}"
    if [ -n "$prefix" ]; then
      AWS s3 ls "$prefix" --recursive | grep -i "$pattern" || echo "No matches."
    else
      AWS s3 ls --recursive | grep -i "$pattern" || echo "No matches."
    fi
    ;;

  *)
    echo "Unknown command: $cmd"
    usage
    ;;
esac