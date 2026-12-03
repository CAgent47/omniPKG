#!/bin/bash

# shellcheck disable=SC1091
#!/usr/bin/env bash
# Installs jq using whichever package manager is available.
set -euo pipefail

# Already installed? Nothing to do.
if command -v jq >/dev/null 2>&1; then
    echo "jq is already installed: $(jq --version)"
    exit 0
fi

# Use sudo only when not root.
if [[ "$EUID" -eq 0 ]]; then
    SUDO=""
elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
else
    echo "Error: run as root or install sudo." >&2
    exit 1
fi

install_jq() {
    if command -v apt-get >/dev/null 2>&1; then          # Debian, Ubuntu, Mint, Kali, ...
        $SUDO apt-get update
        $SUDO apt-get install -y jq
    elif command -v dnf >/dev/null 2>&1; then           # Fedora, RHEL 8+, Rocky, Alma
        $SUDO dnf install -y jq
    elif command -v yum >/dev/null 2>&1; then           # CentOS 7, old RHEL
        $SUDO yum install -y jq
    elif command -v pacman >/dev/null 2>&1; then         # Arch, Manjaro, EndeavourOS
        $SUDO pacman -S --noconfirm --needed jq
    elif command -v zypper >/dev/null 2>&1; then         # openSUSE, SLES
        $SUDO zypper --non-interactive install jq
    elif command -v apk >/dev/null 2>&1; then            # Alpine
        $SUDO apk add --no-cache jq
    elif command -v xbps-install >/dev/null 2>&1; then   # Void Linux
        $SUDO xbps-install -Sy jq
    elif command -v emerge >/dev/null 2>&1; then         # Gentoo
        $SUDO emerge --ask=n app-misc/jq
    elif command -v eopkg >/dev/null 2>&1; then          # Solus
        $SUDO eopkg install -y jq
    elif command -v nix-env >/dev/null 2>&1; then        # Nix / NixOS
        nix-env -iA nixpkgs.jq
    elif command -v brew >/dev/null 2>&1; then           # macOS / Linuxbrew
        brew install jq
    elif command -v pkg >/dev/null 2>&1; then            # FreeBSD / Termux
        if [[ -n "${TERMUX_VERSION:-}" ]]; then
            pkg install -y jq
        else
            $SUDO pkg install -y jq
        fi
    else
        return 1
    fi
}

if install_jq; then
    echo "jq installed: $(jq --version)"
else
    echo "Error: no supported package manager found. Install jq manually." >&2
    exit 1
fi


if command -v jq &> /dev/null; then

    JSON_FILE="core/prereqisite.json"

    # root OR user
    if [ "$(id -u)" -eq 0 ]; then
        MODE="root"
    else
        MODE="sudo"
    fi

    for pm in $(jq -r 'keys[]' "$JSON_FILE"); do
        if ! command -v "$pm" >/dev/null 2>&1; then
            continue
        fi

        cmd=$(jq -r --arg pm "$pm" --arg mode "$MODE" '.[$pm][$mode].prereqisite' "$JSON_FILE")

        echo ">>> $pm detect shod. Ejra: $cmd"
        bash -c "$cmd"
        break
    done
else
    echo "[ ERROR ]: Please Install <jq> In your system and try again!"
    exit 1
fi