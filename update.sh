#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

source "$ROOT_DIR/scripts/common.sh"

BACKUP_DIR="/app/npm-classic-dark"
WORK_DIR=""
ROLLBACK_REQUIRED=0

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

    if (( result != 0 && ROLLBACK_REQUIRED == 1 ))
    then
        info "Update failed. Restoring previous installation."

        if docker exec -u 0 "$CONTAINER" sh -ec '
            frontend="$1"
            backup="$2"
            shift 2

            for asset in "$@"
            do
                rm -rf -- "$frontend/$asset"
            done

            rm -rf -- "$backup"
        ' sh "$FRONTEND_DIR" "$BACKUP_DIR" "${ASSETS[@]}" \
        && docker exec -i -u 0 "$CONTAINER" \
            tar -xf - -C / < "$WORK_DIR/rollback.tar"
        then
            success "Previous installation restored."
        else
            printf "[ERROR] Rollback failed. Backup retained: %s\n" \
                "$WORK_DIR/rollback.tar" >&2

            exit "$result"
        fi
    fi

    if [[ -n "$WORK_DIR" ]]
    then
        rm -rf -- "$WORK_DIR"
    fi

    exit "$result"
}

printf '\n%s - Updater\n\n' "$PROJECT_NAME"

LOCAL_SOURCE=0

if [[ "${1:-}" == "--local" ]]
then
    LOCAL_SOURCE=1
    shift
fi

[[ $# -le 1 ]] \
    || fail "Usage: ./update.sh [--local] [container-name]"

require_docker
select_container "${1:-}"
check_compatibility

WORK_DIR=$(mktemp -d)
trap cleanup EXIT

if (( LOCAL_SOURCE == 1 ))
then
    info "Using local project files."
    RELEASE_DIR="$ROOT_DIR"
else
    command -v curl >/dev/null 2>&1 \
        || fail "curl is required."

    command -v git >/dev/null 2>&1 \
        || fail "Git is required."

    info "Checking latest GitHub release."

    RELEASE_TAG=$(curl -fsSL \
        --connect-timeout 15 \
        --max-time 60 \
        -o /dev/null \
        -w '%{url_effective}' \
        "https://github.com/$GITHUB_REPOSITORY/releases/latest")

    RELEASE_TAG="${RELEASE_TAG##*/}"

    [[ "$RELEASE_TAG" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] \
        || fail "No valid stable GitHub release found."

    info "Available release: $RELEASE_TAG"

    RELEASE_DIR="$WORK_DIR/release"

    git clone --quiet --depth 1 \
        --branch "$RELEASE_TAG" \
        "https://github.com/$GITHUB_REPOSITORY.git" \
        "$RELEASE_DIR"
fi

for file in install.sh uninstall.sh scripts/common.sh
do
    test -s "$RELEASE_DIR/$file" \
        || fail "Missing release file: $file"
done

bash -n "$RELEASE_DIR/install.sh"
bash -n "$RELEASE_DIR/uninstall.sh"
bash -n "$RELEASE_DIR/scripts/common.sh"

TARGET_VERSION=$(
    source "$RELEASE_DIR/scripts/common.sh"
    printf '%s' "$PROJECT_VERSION"
)

TARGET_NPM_VERSION=$(
    source "$RELEASE_DIR/scripts/common.sh"
    printf '%s' "$SUPPORTED_NPM_VERSION"
)

[[ "$TARGET_NPM_VERSION" == "$NPM_VERSION" ]] \
    || fail "Target release does not support NPM $NPM_VERSION."

if (( LOCAL_SOURCE == 0 ))
then
    [[ "v$TARGET_VERSION" == "$RELEASE_TAG" ]] \
        || fail "Release version mismatch."
fi

info "Target theme version: $TARGET_VERSION"

if ! docker exec "$CONTAINER" test -e "$BACKUP_DIR"
then
    info "No existing installation found."
    info "Installing theme extension."

    bash "$RELEASE_DIR/install.sh" "$CONTAINER"

    success "Installation completed."
    exit 0
fi

INSTALLED_VERSION=$(docker exec "$CONTAINER" \
    cat "$BACKUP_DIR/version")

info "Installed theme version: $INSTALLED_VERSION"

if [[ "$INSTALLED_VERSION" == "$TARGET_VERSION" ]] \
    && (( LOCAL_SOURCE == 0 ))
then
    success "Already up to date."
    exit 0
fi

if [[ "$(printf '%s\n' \
    "$INSTALLED_VERSION" "$TARGET_VERSION" \
    | sort -V | tail -n 1)" != "$TARGET_VERSION" ]]
then
    fail "Automatic downgrade is not supported."
fi

echo
info "Backing up current theme installation."

ARCHIVE_PATHS=(
    app/frontend/index.html
    app/npm-classic-dark
)

for asset in "${ASSETS[@]}"
do
    ARCHIVE_PATHS+=("app/frontend/$asset")
done

docker exec -u 0 "$CONTAINER" \
    tar -cf - -C / "${ARCHIVE_PATHS[@]}" \
    > "$WORK_DIR/rollback.tar"

test -s "$WORK_DIR/rollback.tar"

tar -tf "$WORK_DIR/rollback.tar" >/dev/null

ROLLBACK_REQUIRED=1

echo
info "Replacing previous theme installation."

bash "$ROOT_DIR/uninstall.sh" "$CONTAINER"

bash "$RELEASE_DIR/install.sh" "$CONTAINER"

ACTUAL_VERSION=$(docker exec "$CONTAINER" \
    cat "$BACKUP_DIR/version")

[[ "$ACTUAL_VERSION" == "$TARGET_VERSION" ]] \
    || fail "Installed version verification failed."

ROLLBACK_REQUIRED=0

echo
success "$PROJECT_NAME updated to v$TARGET_VERSION."
success "Official NPM image remains unchanged."

info "Refresh your browser using Ctrl+F5."

