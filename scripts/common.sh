#!/usr/bin/env bash

set -euo pipefail

PROJECT_NAME="NPM Classic Dark"
PROJECT_VERSION="1.0.2"
SUPPORTED_NPM_VERSION="2.17.1"
FRONTEND_DIR="/app/frontend"
GITHUB_REPOSITORY="topa-LE/npm-classic-dark"

info() {
    printf '[INFO] %s\n' "$*"
}

success() {
    printf '[OK] %s\n' "$*"
}

fail() {
    printf '[ERROR] %s\n' "$*" >&2
    exit 1
}

require_docker() {
    command -v docker >/dev/null 2>&1 \
        || fail "Docker is not installed."

    docker info >/dev/null 2>&1 \
        || fail "Docker is not accessible."
}

is_official_npm() {
    local image

    image=$(docker inspect \
        --format '{{.Config.Image}}' "$1") || return 1

    case "$image" in
        jc21/nginx-proxy-manager|\
        jc21/nginx-proxy-manager:*|\
        jc21/nginx-proxy-manager@*|\
        docker.io/jc21/nginx-proxy-manager|\
        docker.io/jc21/nginx-proxy-manager:*|\
        docker.io/jc21/nginx-proxy-manager@*)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

discover_containers() {
    local container

    while IFS= read -r container
    do
        if is_official_npm "$container"
        then
            printf '%s\n' "$container"
        fi
    done < <(docker ps --format '{{.Names}}')
}

select_container() {
    local requested="${1:-}"
    local choice
    local -a candidates

    if [[ -n "$requested" ]]
    then
        CONTAINER="$requested"
    else
        mapfile -t candidates < <(discover_containers)

        case "${#candidates[@]}" in
            0)
                fail "No running official NPM container found."
                ;;
            1)
                CONTAINER="${candidates[0]}"
                ;;
            *)
                printf '\nAvailable NPM containers:\n' >&2

                for i in "${!candidates[@]}"
                do
                    printf '  %d) %s\n' \
                        "$((i + 1))" "${candidates[$i]}" >&2
                done

                read -r -p "Select container: " choice

                [[ "$choice" =~ ^[1-9][0-9]*$ ]] \
                    || fail "Invalid selection."

                (( choice <= ${#candidates[@]} )) \
                    || fail "Invalid selection."

                CONTAINER="${candidates[$((choice - 1))]}"
                ;;
        esac
    fi

    is_official_npm "$CONTAINER" \
        || fail "Container is not using an official NPM image reference."

    [[ "$(docker inspect \
        --format '{{.State.Running}}' "$CONTAINER")" == "true" ]] \
        || fail "Selected container is not running."

    info "Container: $CONTAINER"
}

check_compatibility() {
    NPM_VERSION=$(docker exec "$CONTAINER" node -p \
        "require('/app/package.json').version") \
        || fail "Unable to determine NPM version."

    info "NPM version: $NPM_VERSION"

    [[ "$NPM_VERSION" == "$SUPPORTED_NPM_VERSION" ]] \
        || fail "Unsupported NPM version: $NPM_VERSION. Supported: $SUPPORTED_NPM_VERSION"

    docker exec "$CONTAINER" test -f \
        "$FRONTEND_DIR/index.html" \
        || fail "NPM frontend not found."

    success "NPM compatibility check passed."
}

