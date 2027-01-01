#!/usr/bin/env bash
set -Eeuo pipefail

DEFAULT_URL="https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/sub.html"
URL="${TEMPLATE_URL:-$DEFAULT_URL}"
URL_FROM_OPTION=0
DEST_DIR="/etc/x-ui/sub"
ORIGINAL_ARGS=("$@")
URL_ARGS=()
MAX_TEMPLATE_BYTES=5242880
TEMPLATE_MARKER='id="server-subUrl"'

die() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Sanaei subscription template installer

Usage:
  sudo bash install.sh
  sudo bash install.sh --url URL
  sudo bash install.sh --dir /etc/x-ui/sub

Options:
  --url URL     Download the template from this http(s) URL (also --url=URL)
  --dir DIR     Install into this absolute directory (also --dir=DIR)
  -h, --help    Show this help
EOF
}

validate_url() {
  case "$1" in
    -*) die "URL must not start with '-': $1" ;;
  esac
  [[ "$1" =~ ^https?://[^[:space:]]+$ ]] || die "URL must start with http:// or https://: $1"
}

while (($#)); do
  case "$1" in
    --url)
      [[ $# -ge 2 ]] || { printf 'Error: --url requires a value.\n' >&2; exit 2; }
      URL="$2"
      URL_FROM_OPTION=1
      shift 2
      ;;
    --url=*)
      URL="${1#--url=}"
      URL_FROM_OPTION=1
      shift
      ;;
    --dir)
      [[ $# -ge 2 ]] || { printf 'Error: --dir requires a value.\n' >&2; exit 2; }
      DEST_DIR="$2"
      shift 2
      ;;
    --dir=*)
      DEST_DIR="${1#--dir=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Error: unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

validate_url "$URL"
[[ -n "$DEST_DIR" ]] || die "--dir must not be empty."
[[ "$DEST_DIR" == /* ]] || die "--dir must be an absolute path: $DEST_DIR"
while [[ "$DEST_DIR" == */ && "$DEST_DIR" != "/" ]]; do DEST_DIR="${DEST_DIR%/}"; done
[[ "$DEST_DIR" != "/" ]] || die "--dir must not be the filesystem root."
case "/$DEST_DIR/" in
  */../*|*/./*) die "--dir must not contain '.' or '..' path segments: $DEST_DIR" ;;
esac

if [[ "$(id -u)" -ne 0 ]]; then
  command -v sudo >/dev/null 2>&1 || die "root or sudo access is required."
  if [[ -f "$0" && -r "$0" ]]; then
    SCRIPT_PATH="$0"
    [[ "$SCRIPT_PATH" == /* ]] || SCRIPT_PATH="$(pwd)/$SCRIPT_PATH"
    if [[ "$URL_FROM_OPTION" -eq 0 && -n "${TEMPLATE_URL:-}" ]]; then URL_ARGS=(--url "$URL"); fi
    exec sudo bash "$SCRIPT_PATH" ${ORIGINAL_ARGS[@]+"${ORIGINAL_ARGS[@]}"} ${URL_ARGS[@]+"${URL_ARGS[@]}"}
  fi
  die "root access is required. This script was started from a pipe or process substitution (bash <(curl ...) or curl ... | bash), so it cannot re-run itself with sudo. Run it as root instead, for example: curl -fsSL <installer-url> | sudo bash -s   or save it first: curl -fsSL <installer-url> -o install.sh && sudo bash install.sh"
fi

download() {
  local source_url="$1"
  local output_file="$2"
  if command -v curl >/dev/null 2>&1; then
    # curl treats every argument after "--" as a URL, so all options (including
    # -o) must come before it and the URL must be the last argument.
    curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 120 \
      --proto '=http,https' --proto-redir '=http,https' \
      -o "$output_file" -- "$source_url"
  elif command -v wget >/dev/null 2>&1; then
    wget --quiet --tries=3 --timeout=30 --max-redirect=5 --output-document="$output_file" -- "$source_url"
  else
    die "curl or wget was not found. Install one of them and try again."
  fi
}

TEMP_DIR="$(mktemp -d)"
TEMP_FILE="$TEMP_DIR/sub.html"
TEMP_DEST=""
cleanup() {
  if [[ -n "${TEMP_DEST:-}" ]]; then rm -f -- "$TEMP_DEST"; fi
  if [[ -n "${TEMP_DIR:-}" ]]; then rm -rf -- "$TEMP_DIR"; fi
}
trap cleanup EXIT

download "$URL" "$TEMP_FILE" || die "Could not download sub.html: $URL"

[[ -s "$TEMP_FILE" ]] || die "The downloaded file is empty."
DOWNLOAD_BYTES="$(wc -c < "$TEMP_FILE" | tr -d '[:space:]')"
(( DOWNLOAD_BYTES <= MAX_TEMPLATE_BYTES )) || die "The downloaded file is too large to be a template: $DOWNLOAD_BYTES bytes."
grep -qiE '<!doctype[[:space:]]+html|<html[[:space:]>]' "$TEMP_FILE" || die "The downloaded file is not valid HTML."
grep -qi '</html>' "$TEMP_FILE" || die "The downloaded file is not a complete HTML document."
grep -qF "$TEMPLATE_MARKER" "$TEMP_FILE" || die "The downloaded file does not look like a subscription template (missing $TEMPLATE_MARKER)."

mkdir -p -- "$DEST_DIR" || die "Could not create directory: $DEST_DIR"
# Optional custom logo folder; the template requests assets/logo.png from the browser.
# Never overwritten or removed by this installer.
mkdir -p -- "$DEST_DIR/assets" || die "Could not create directory: $DEST_DIR/assets"
DEST_FILE="$DEST_DIR/sub.html"
if [[ -f "$DEST_FILE" ]]; then
  BACKUP_BASE="$DEST_FILE.bak.$(date +%Y%m%d-%H%M%S)"
  BACKUP_FILE="$BACKUP_BASE"
  BACKUP_SUFFIX=1
  while [[ -e "$BACKUP_FILE" ]]; do
    BACKUP_FILE="$BACKUP_BASE.$BACKUP_SUFFIX"
    BACKUP_SUFFIX=$((BACKUP_SUFFIX + 1))
  done
  cp -a -- "$DEST_FILE" "$BACKUP_FILE" || die "Could not back up the existing template: $DEST_FILE"
  printf 'Previous version backed up: %s\n' "$BACKUP_FILE"
fi

# Write into the destination directory first so the final mv is an atomic rename
# even when /tmp lives on a different filesystem.
TEMP_DEST="$(mktemp "$DEST_DIR/.sub.html.XXXXXX")" || die "Could not create a temporary file in: $DEST_DIR"
cat -- "$TEMP_FILE" > "$TEMP_DEST" || die "Could not write the new template into: $DEST_DIR"
chmod 0644 "$TEMP_DEST"
mv -f -- "$TEMP_DEST" "$DEST_FILE" || die "Could not install the template: $DEST_FILE"
TEMP_DEST=""

printf '\nTemplate installed successfully.\n'
printf 'Template file: %s\n' "$DEST_FILE"
printf 'Sanaei template directory: %s\n' "$DEST_DIR"
printf 'Download source: %s\n' "$URL"
printf '\nSet this directory in Sanaei panel settings: Subscription > Information > Subscription page template folder.\n'
