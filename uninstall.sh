#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

source "$ROOT_DIR/scripts/common.sh"

BACKUP_DIR="/app/npm-classic-dark"

ASSETS=(
    npm-theme-base.css
    npm-classic-fonts.css
    npm-switcher-core.js
    npm-theme-switcher.js
    npm-font-switcher.js
    themes/classic-blue-dark.css
    themes/anthracite-dark.css
    themes/petrol-gray-dark.css
    fonts/tp7-library
)

printf '\n%s - Uninstaller\n\n' "$PROJECT_NAME"

[[ $# -le 1 ]] \
    || fail "Usage: ./uninstall.sh [container-name]"

require_docker
select_container "${1:-}"
check_compatibility

echo
info "Checking installed theme and original backup."

docker exec -u 0 "$CONTAINER" sh -ec '
    frontend="$1"
    backup="$2"
    version="$3"

    test -s "$backup/index.html.original"
    test -s "$backup/version"
    test -s "$backup/npm-version"

    test "$(cat "$backup/npm-version")" = "$version"

    grep -q "</head>" "$backup/index.html.original"
    grep -q "</body>" "$backup/index.html.original"

    if grep -q "NPM Classic Dark:" "$backup/index.html.original"
    then
        echo "Invalid original HTML backup." >&2
        exit 1
    fi

    grep -q "NPM Classic Dark: styles" "$frontend/index.html"
    grep -q "NPM Classic Dark: scripts" "$frontend/index.html"

    echo "Installed theme version: $(cat "$backup/version")"
' sh "$FRONTEND_DIR" "$BACKUP_DIR" "$NPM_VERSION" \
    || fail "Installation or original backup could not be validated."

echo
info "Restoring original NPM frontend."

docker exec -u 0 "$CONTAINER" sh -ec '
    frontend="$1"
    backup="$2"

    cp -p "$backup/index.html.original" \
        "$frontend/index.html"

    cmp "$backup/index.html.original" \
        "$frontend/index.html"

    echo "Original HTML restored and verified."
' sh "$FRONTEND_DIR" "$BACKUP_DIR"

echo
info "Removing NPM Classic Dark assets."

docker exec -u 0 "$CONTAINER" sh -ec '
    frontend="$1"
    backup="$2"
    shift 2

    for asset in "$@"
    do
        rm -rf -- "$frontend/$asset"
        echo "Removed: $asset"
    done

    rmdir "$frontend/themes" 2>/dev/null || true
    rmdir "$frontend/fonts" 2>/dev/null || true

    for asset in "$@"
    do
        test ! -e "$frontend/$asset"
        test ! -L "$frontend/$asset"
    done

    cmp "$backup/index.html.original" \
        "$frontend/index.html"

    rm -rf -- "$backup"
' sh "$FRONTEND_DIR" "$BACKUP_DIR" "${ASSETS[@]}"

echo
success "$PROJECT_NAME successfully uninstalled."
success "Original NPM frontend restored."
success "Official NPM image remains unchanged."
success "No container restart required."

echo
info "Refresh your browser using Ctrl+F5."

