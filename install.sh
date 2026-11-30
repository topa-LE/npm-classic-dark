#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

source "$ROOT_DIR/scripts/common.sh"

BACKUP_DIR="/app/npm-classic-dark"
STAGING_DIR=""
INSTALL_STARTED=0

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

cleanup() {
    local result=$?

    trap - EXIT
    set +e

    if (( result != 0 && INSTALL_STARTED == 1 ))
    then
        info "Installation failed. Restoring original frontend."

        if docker exec -u 0 "$CONTAINER" sh -ec '
            frontend="$1"
            backup="$2"
            shift 2

            cp -p "$backup/index.html.original" \
                "$frontend/index.html"

            for asset in "$@"
            do
                rm -rf -- "$frontend/$asset"
            done

            rm -rf -- "$backup"
        ' sh "$FRONTEND_DIR" "$BACKUP_DIR" "${ASSETS[@]}"
        then
            success "Original frontend restored."
        else
            printf "[ERROR] Automatic rollback failed. Check %s\n" \
                "$BACKUP_DIR" >&2
        fi
    fi

    if [[ -n "$STAGING_DIR" ]]
    then
        docker exec -u 0 "$CONTAINER" \
            rm -rf -- "$STAGING_DIR" >/dev/null 2>&1
    fi

    exit "$result"
}

printf '\n%s v%s - Installer\n\n' \
    "$PROJECT_NAME" "$PROJECT_VERSION"

[[ $# -le 1 ]] \
    || fail "Usage: ./install.sh [container-name]"

require_docker
select_container "${1:-}"
check_compatibility

echo
info "Checking existing frontend."

docker exec -u 0 "$CONTAINER" sh -ec '
    frontend="$1"
    backup="$2"
    shift 2

    if [ -e "$backup" ]
    then
        echo "Existing installation or backup detected." >&2
        exit 1
    fi

    for asset in "$@"
    do
        if [ -e "$frontend/$asset" ] || [ -L "$frontend/$asset" ]
        then
            echo "Existing asset detected: $asset" >&2
            exit 1
        fi
    done

    if grep -q "NPM Classic Dark:" "$frontend/index.html"
    then
        echo "Existing theme integration detected." >&2
        exit 1
    fi
' sh "$FRONTEND_DIR" "$BACKUP_DIR" "${ASSETS[@]}" \
    || fail "Frontend is not clean. Installation aborted."

echo
info "Preparing installation files."

STAGING_DIR=$(docker exec -u 0 "$CONTAINER" \
    mktemp -d /tmp/npm-classic-dark.XXXXXXXX)

trap cleanup EXIT

docker exec -u 0 "$CONTAINER" \
    mkdir -p "$STAGING_DIR/src"

tar -C "$ROOT_DIR/src" -cf - \
    npm-theme-base.css \
    npm-classic-fonts.css \
    npm-switcher-core.js \
    npm-theme-switcher.js \
    npm-font-switcher.js \
    themes/classic-blue-dark.css \
    themes/anthracite-dark.css \
    themes/petrol-gray-dark.css \
    | docker exec -i -u 0 "$CONTAINER" \
        tar -xf - -C "$STAGING_DIR/src"

FONT_LIST=$(mktemp)

(
    cd "$ROOT_DIR/src"

    grep -oE '/fonts/[^"]+\.woff2' npm-classic-fonts.css \
        | sed 's|^/||' \
        | sort -u

    find fonts/tp7-library -type f -name '*.txt' \
        | sort
) > "$FONT_LIST"

if [[ "$(wc -l < "$FONT_LIST")" -ne 35 ]]
then
    rm -f "$FONT_LIST"
    fail "Unexpected font library inventory."
fi

if ! tar -C "$ROOT_DIR/src" -cf - -T "$FONT_LIST" \
    | docker exec -i -u 0 "$CONTAINER" \
        tar -xf - -C "$STAGING_DIR/src"
then
    rm -f "$FONT_LIST"
    fail "Unable to transfer font library."
fi

rm -f "$FONT_LIST"

docker cp "$ROOT_DIR/scripts/integrate-theme.cjs" \
    "$CONTAINER:$STAGING_DIR/integrate-theme.cjs"

echo
info "Saving original frontend."

docker exec -u 0 "$CONTAINER" sh -ec '
    mkdir "$1"
    cp -p "$2/index.html" "$1/index.html.original"
' sh "$BACKUP_DIR" "$FRONTEND_DIR"

INSTALL_STARTED=1

echo
info "Installing theme assets."

docker exec -u 0 "$CONTAINER" sh -ec '
    cp -R "$1/src/." "$2/"
' sh "$STAGING_DIR" "$FRONTEND_DIR"

echo
info "Integrating themes into NPM frontend."

docker exec -u 0 "$CONTAINER" \
    node "$STAGING_DIR/integrate-theme.cjs"

echo
info "Recording installed version."

docker exec -u 0 "$CONTAINER" sh -ec '
    printf "%s\n" "$2" > "$1/version"
    printf "%s\n" "$3" > "$1/npm-version"
' sh "$BACKUP_DIR" "$PROJECT_VERSION" "$NPM_VERSION"

INSTALL_STARTED=0

echo
success "$PROJECT_NAME v$PROJECT_VERSION installed."
success "Official NPM image remains unchanged."
success "No container restart required."

echo
info "Refresh your browser using Ctrl+F5."

