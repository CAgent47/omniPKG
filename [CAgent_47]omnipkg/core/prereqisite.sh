#!/bin/bash

# shellcheck disable=SC1091
source /etc/os-release

case "$ID" in
    ubuntu)
        if [[ "$EUID" -eq 0 ]]; then
            apt install -y jq
        else
            sudo apt install -y jq
        fi;;
    debian)
        if [[ "$EUID" -eq 0 ]]; then
            apt install -y jq
        else
            sudo apt install -y jq
        fi;;
    fedora)
        if [[ "$EUID" -eq 0 ]]; then
            dnf install -y jq
        else
            sudo dnf install -y jq
        fi;;
    arch)
        if [[ "$EUID" -eq 0 ]]; then
            pacman -S --noconfirm jq
        else
            sudo pacman -S --noconfirm jq
        fi;;
esac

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