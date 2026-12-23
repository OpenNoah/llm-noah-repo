#!/bin/bash
# Check the files listed in catalogue/assets.tsv. Read-only.
#
# Usage: scripts/check-assets.sh [--hash]
#   --hash   also compare the SHA-256 sums (reads every file)
# NOAH_HOME: directory holding the workspaces (default $HOME)
set -uo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
base=${NOAH_HOME:-$HOME}
hash=
[ "${1:-}" = --hash ] && hash=1

n=0 bad=0
while IFS=$'\t' read -r sum size kind path; do
    case $sum in ''|'#'*) continue ;; esac
    n=$((n + 1))
    f=$base/$path
    if [ ! -f "$f" ]; then
        echo "missing: $path"
    elif [ "$(stat -c %s "$f")" != "$size" ]; then
        echo "size differs: $path"
    elif [ -n "$hash" ] && [ "$(sha256sum < "$f" | cut -d' ' -f1)" != "$sum" ]; then
        echo "contents differ: $path"
    else
        continue
    fi
    bad=$((bad + 1))
done < "$root/catalogue/assets.tsv"
echo "$n files, $bad problems"
[ "$bad" -eq 0 ]
