#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT_DIR/src"
CHANGELOG="$ROOT_DIR/CHANGELOG.md"
OUTPUT_DIR="$ROOT_DIR/dist"

usage() {
    cat <<'USAGE'
Usage: build-mcpack.sh [--release | --beta | --alpha] [--output-dir DIR]
       build-mcpack.sh --metadata

Builds the Minecraft Bedrock .mcpack using the newest version and channel in
CHANGELOG.md. An explicit channel must match the changelog channel.
USAGE
}

fail() {
    printf 'error: %s\n' "$1" >&2
    exit 1
}

CHANNEL_OVERRIDE=""
METADATA_ONLY=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --release) CHANNEL_OVERRIDE="release" ;;
        --beta) CHANNEL_OVERRIDE="beta" ;;
        --alpha) CHANNEL_OVERRIDE="alpha" ;;
        --metadata) METADATA_ONLY=true ;;
        --output-dir)
            [[ $# -ge 2 ]] || fail "--output-dir requires a directory"
            OUTPUT_DIR="$2"
            shift
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        *)
            fail "unknown argument: $1"
            ;;
    esac
    shift
done

[[ -d "$SRC_DIR" ]] || fail "src/ directory does not exist"
[[ -f "$CHANGELOG" ]] || fail "CHANGELOG.md does not exist"
[[ -f "$SRC_DIR/manifest.json" ]] || fail "src/manifest.json does not exist"
[[ -f "$SRC_DIR/pack_icon.png" ]] || fail "src/pack_icon.png does not exist"

# Read the newest changelog entry. The first version heading is the release
# declaration; keep the channel immediately below it as Release/Beta/Alpha.
read_release_metadata() {
    awk '
        /^## \[[0-9]+\.[0-9]+\.[0-9]+\]/ && !found {
            match($0, /\[[0-9]+\.[0-9]+\.[0-9]+\]/)
            version = substr($0, RSTART + 1, RLENGTH - 2)
            found = 1
            next
        }
        found && /^## / { exit }
        found && /^\*\*Channel:\*\*[[:space:]]*(Release|Beta|Alpha)[[:space:]]*$/ {
            channel = $0
            sub(/^\*\*Channel:\*\*[[:space:]]*/, "", channel)
            print version
            print tolower(channel)
            exit
        }
        END {
            if (found && !channel) {
                print version
                print "release"
            }
        }
    ' "$CHANGELOG"
}

mapfile -t METADATA < <(read_release_metadata)
[[ ${#METADATA[@]} -ge 2 ]] || fail "could not read the newest version from CHANGELOG.md"
VERSION="${METADATA[0]}"
CHANGELOG_CHANNEL="${METADATA[1]}"

[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "invalid changelog version: $VERSION"
case "$CHANGELOG_CHANNEL" in
    release|beta|alpha) ;;
    *) fail "invalid changelog channel: $CHANGELOG_CHANNEL" ;;
esac

if [[ -n "$CHANNEL_OVERRIDE" && "$CHANNEL_OVERRIDE" != "$CHANGELOG_CHANNEL" ]]; then
    fail "requested --$CHANNEL_OVERRIDE does not match CHANGELOG.md channel ($CHANGELOG_CHANNEL)"
fi
CHANNEL="${CHANNEL_OVERRIDE:-$CHANGELOG_CHANNEL}"

if [[ "$METADATA_ONLY" == true ]]; then
    printf '%s\n%s\n' "$VERSION" "$CHANNEL"
    exit 0
fi

# Validate the manifest version without modifying src/.
MANIFEST_VERSION="$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)".*/\1/p' "$SRC_DIR/manifest.json" | head -n 1)"
[[ "$MANIFEST_VERSION" == "$VERSION" ]] || fail "src/manifest.json version ($MANIFEST_VERSION) does not match CHANGELOG.md ($VERSION)"

# Validate JSON files when jq is available. The workflow installs no extra
# runtime dependency; Python is deliberately not required by the build.
if command -v jq >/dev/null 2>&1; then
    while IFS= read -r -d '' json_file; do
        jq empty "$json_file" || fail "invalid JSON: ${json_file#$ROOT_DIR/}"
    done < <(find "$SRC_DIR" -type f -name '*.json' -print0)
fi

mkdir -p "$OUTPUT_DIR"
OUTPUT_FILE="$OUTPUT_DIR/precise-decimal-xp-bedrock-v${VERSION}-${CHANNEL}.mcpack"
rm -f "$OUTPUT_FILE"

TEMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TEMP_DIR"; }
trap cleanup EXIT

# Build from a staging directory so zip never receives repository paths.
cp -a "$SRC_DIR/." "$TEMP_DIR/"

(
    cd "$TEMP_DIR"
    zip -q -r -9 "$OUTPUT_FILE" .
)

# Verify the archive is readable and has the expected root layout.
ZIP_LIST="$(unzip -Z1 "$OUTPUT_FILE")"
grep -qx 'manifest.json' <<< "$ZIP_LIST" || fail "archive is missing manifest.json at its root"
grep -qx 'pack_icon.png' <<< "$ZIP_LIST" || fail "archive is missing pack_icon.png at its root"
if grep -Eq '(^|/)\.git/|^src/' <<< "$ZIP_LIST"; then
    fail "archive contains repository paths"
fi
unzip -tq "$OUTPUT_FILE" >/dev/null

printf 'Built: %s\n' "${OUTPUT_FILE#$ROOT_DIR/}"
