#!/usr/bin/env bash
# Layout discovery and a small YAML reader for the restricted schema used here.

layout_dir_default() {
    printf '%s/layouts\n' "$1"
}

layout_names() {
    local dir=$1
    local file
    for file in "$dir"/*.yml; do
        [ -e "$file" ] || continue
        basename "$file" .yml
    done
}

layout_path() {
    local dir=$1
    local name=$2
    printf '%s/%s.yml\n' "$dir" "$name"
}

layout_field() {
    local file=$1
    local key=$2
    awk -v key="$key" '
        $1 == key ":" { sub(/^[^:]*:[[:space:]]*/, ""); print; exit }
    ' "$file"
}

layout_windows() {
    local file=$1
    awk '
        /^[[:space:]]*-[[:space:]]*name:/ {
            sub(/^[^:]*:[[:space:]]*/, "")
            name = $0
            next
        }
        /^[[:space:]]*command:/ {
            sub(/^[^:]*:[[:space:]]*/, "")
            if (name != "") {
                print name "\t" $0
            }
            name = ""
        }
    ' "$file"
}

layout_window_count() {
    layout_windows "$1" | wc -l | tr -d ' '
}

layout_validate() {
    local file=$1
    local name root count
    name=$(layout_field "$file" name)
    root=$(layout_field "$file" root)
    count=$(layout_window_count "$file")
    if [ -z "$name" ]; then
        printf 'missing name in %s\n' "$file" >&2
        return 1
    fi
    if [ -z "$root" ]; then
        printf 'missing root in %s\n' "$file" >&2
        return 1
    fi
    if [ "$count" -eq 0 ]; then
        printf 'no windows in %s\n' "$file" >&2
        return 1
    fi
    return 0
}
