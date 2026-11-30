#!/usr/bin/env bash

set -euo pipefail

REPOSITORY="topa-LE/npm-classic-dark"
INSTALL_DIR="${NPM_CLASSIC_INSTALL_DIR:-/opt/npm-classic-dark}"

info() {
    printf '[INFO] %s\n' "$*"
}

fail() {
    printf '[ERROR] %s\n' "$*" >&2
    exit 1
}

run_admin() {
    if [[ "$EUID" -eq 0 ]]; then
        "$@"
    else
        command -v sudo >/dev/null 2>&1 \
            || fail "Root privileges or sudo required."
        sudo "$@"
    fi
}

ensure_git() {
    if command -v git >/dev/null 2>&1; then
        info "Git is already installed."
        return
    fi

    info "Git is required but not installed."

    local answer

    read -r -p "Install Git now? [y/N]: " answer </dev/tty \
        || fail "Interactive confirmation required."

    case "$answer" in
        y|Y|yes|YES|Yes) ;;
        *) fail "Git installation declined." ;;
    esac

    if command -v apt-get >/dev/null 2>&1; then
        run_admin apt-get update
        run_admin apt-get install -y git
    elif command -v dnf >/dev/null 2>&1; then
        run_admin dnf install -y git
    elif command -v yum >/dev/null 2>&1; then
        run_admin yum install -y git
    elif command -v pacman >/dev/null 2>&1; then
        run_admin pacman -S --needed --noconfirm git
    elif command -v apk >/dev/null 2>&1; then
        run_admin apk add git
    elif command -v zypper >/dev/null 2>&1; then
        run_admin zypper --non-interactive install git
    else
        fail "Unsupported package manager. Install Git manually."
    fi

    command -v git >/dev/null 2>&1 \
        || fail "Git installation failed."

    info "Git installed successfully."
}

printf '\nNPM Classic Dark - Bootstrap Installer\n\n'

[[ $# -le 1 ]] \
    || fail "Usage: bootstrap.sh [container-name]"

command -v docker >/dev/null 2>&1 \
    || fail "Docker is not installed."

docker info >/dev/null 2>&1 \
    || fail "Docker is not accessible."

command -v curl >/dev/null 2>&1 \
    || fail "curl is required."

command -v tar >/dev/null 2>&1 \
    || fail "tar is required."

[[ ! -e "$INSTALL_DIR" && ! -L "$INSTALL_DIR" ]] \
    || fail "Installation directory already exists: $INSTALL_DIR"

PARENT_DIR="$(dirname -- "$INSTALL_DIR")"

[[ -d "$PARENT_DIR" && -w "$PARENT_DIR" ]] \
    || fail "Installation directory is not writable. Run with appropriate privileges."

ensure_git

info "Checking latest stable GitHub release."

RELEASE_URL=$(curl -fsSL \
    --connect-timeout 15 \
    --max-time 60 \
    -o /dev/null \
    -w '%{url_effective}' \
    "https://github.com/$REPOSITORY/releases/latest")

RELEASE_TAG="${RELEASE_URL##*/}"

[[ "$RELEASE_TAG" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] \
    || fail "No valid stable GitHub release found."

[[ "$RELEASE_URL" == "https://github.com/$REPOSITORY/releases/tag/$RELEASE_TAG" ]] \
    || fail "Unexpected release URL."

info "Available release: $RELEASE_TAG"
info "Installation directory: $INSTALL_DIR"

DOWNLOAD_DIR=$(mktemp -d "$PARENT_DIR/.npm-classic-dark.XXXXXXXX")

cleanup_download() {
    rm -rf -- "$DOWNLOAD_DIR"
}

trap cleanup_download EXIT

git clone --depth 1 \
    --branch "$RELEASE_TAG" \
    "https://github.com/$REPOSITORY.git" \
    "$DOWNLOAD_DIR/release"

test -s "$DOWNLOAD_DIR/release/install.sh" \
    || fail "Release installer missing."

test -s "$DOWNLOAD_DIR/release/scripts/common.sh" \
    || fail "Release metadata missing."

bash -n "$DOWNLOAD_DIR/release/install.sh"
bash -n "$DOWNLOAD_DIR/release/scripts/common.sh"

RELEASE_VERSION=$(
    source "$DOWNLOAD_DIR/release/scripts/common.sh"
    printf '%s' "$PROJECT_VERSION"
)

[[ "v$RELEASE_VERSION" == "$RELEASE_TAG" ]] \
    || fail "Release version mismatch."

info "Starting NPM Classic Dark installer."

mv -T --no-clobber "$DOWNLOAD_DIR/release" "$INSTALL_DIR"

[[ ! -e "$DOWNLOAD_DIR/release" ]] \
    || fail "Installation directory already exists."

cleanup_download
trap - EXIT

cd "$INSTALL_DIR"

if ( : </dev/tty ) 2>/dev/null; then
    bash ./install.sh "$@" </dev/tty
else
    bash ./install.sh "$@"
fi
