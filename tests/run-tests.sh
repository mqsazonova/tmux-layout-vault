#!/usr/bin/env bash
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
entry=$root/bin/tmux-up
config=$root/layouts

failures=0

check() {
    if [ "$1" -ne 0 ]; then
        printf 'not ok: %s\n' "$2"
        failures=$((failures + 1))
    else
        printf 'ok: %s\n' "$2"
    fi
}

output=$("$entry" --list --config "$config")
case $output in
    *work*) check 0 "list includes work" ;;
    *) check 1 "list includes work" ;;
esac
case $output in
    *monitor*) check 0 "list includes monitor" ;;
    *) check 1 "list includes monitor" ;;
esac

if "$entry" --check work --config "$config" >/dev/null 2>&1; then
    check 0 "work layout validates"
else
    check 1 "work layout validates"
fi

if "$entry" --check missing --config "$config" >/dev/null 2>&1; then
    check 1 "missing layout fails"
else
    check 0 "missing layout fails"
fi

dry=$("$entry" --layout work --session demo --dry-run --config "$config")
case $dry in
    *"new-session -d -s demo"*) check 0 "dry run prints session" ;;
    *) check 1 "dry run prints session" ;;
esac

count=$(printf '%s\n' "$dry" | grep -c 'new-window' || true)
if [ "$count" -eq 2 ]; then
    check 0 "dry run prints two extra windows"
else
    check 1 "dry run prints two extra windows"
fi

if [ "$failures" -ne 0 ]; then
    printf '%s checks failed\n' "$failures" >&2
    exit 1
fi
printf 'all checks passed\n'
