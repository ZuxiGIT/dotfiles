#!/bin/bash

set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

# Seed Pi's real agent directory with repo-managed configuration files.
function install_pi_config() {
    local agent_dir="$HOME/.pi/agent"
    local link_target profile profile_dir

    if [ -L "$agent_dir" ]; then
        link_target=$(realpath -m -- "$agent_dir")
        case "$link_target" in
            "$repo_dir/pi"|"$repo_dir/.pi/agent"|"$repo_dir/stow/pi/.pi/agent")
                unlink "$agent_dir"
                ;;
            *)
                printf 'Pi config symlink points to %s. Leaving it in place.\n' "$link_target" >&2
                return 0
                ;;
        esac
    fi

    if [ -L "$agent_dir/profiles" ]; then
        printf 'Pi profiles path is a symlink. Leaving the existing configuration in place.\n' >&2
        return 0
    fi

    mkdir -p "$agent_dir"
    link_pi_config "$repo_dir/pi/settings.json" "$agent_dir/settings.json"
    mkdir -p "$agent_dir/extensions"
    link_pi_config "$repo_dir/pi/pi-footer.json" "$agent_dir/extensions/pi-footer.json"
    for profile in orchestrator executor reviewer researcher; do
        profile_dir="$agent_dir/profiles/$profile"
        if [ -L "$profile_dir" ]; then
            printf 'Skipping Pi profile symlink %s.\n' "$profile_dir" >&2
            continue
        fi
        mkdir -p "$profile_dir"
        link_pi_config "$repo_dir/pi/profiles/$profile/settings.json" "$profile_dir/settings.json"
        link_pi_config "$repo_dir/pi/profiles/$profile/APPEND_SYSTEM.md" "$profile_dir/APPEND_SYSTEM.md"

        if [ "$profile" = researcher ] &&
            [ ! -e "$profile_dir/web-search.json" ] && [ ! -L "$profile_dir/web-search.json" ]; then
            cp -- "$repo_dir/pi/profiles/researcher/web-search.example.json" "$profile_dir/web-search.json"
        fi
    done
}

function link_pi_config() {
    local source_file="$1" target_file="$2"

    if [ -L "$target_file" ]; then
        return 0
    fi
    if [ ! -e "$target_file" ]; then
        ln -sT -- "$source_file" "$target_file"
    elif [ -f "$target_file" ] && cmp -s -- "$source_file" "$target_file"; then
        ln -sfT -- "$source_file" "$target_file"
    else
        printf 'Keeping local Pi config %s.\n' "$target_file" >&2
    fi
}

install_pi_config
