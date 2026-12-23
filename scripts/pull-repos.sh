#!/bin/bash
# Clone or update repos/ from the workspaces listed in catalogue/clones.tsv, and
# show what is not merged yet. Reads the workspaces, writes only to repos/.
#
# Roles: main      the clone's main branch is fast-forwarded to it when possible
#        merge     to be merged into main by the workspace's own session
#        separate  kept as a remote branch only
#
# Usage: scripts/pull-repos.sh [clone...]
# NOAH_HOME: directory holding the workspaces (default $HOME)
set -uo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
base=${NOAH_HOME:-$HOME}
export GIT_OPTIONAL_LOCKS=0
mkdir -p "$root/repos"

rc=0
while IFS=$'\t' read -r name remote src branch role; do
    case $name in ''|'#'*) continue ;; esac
    [ $# -eq 0 ] || [[ " $* " == *" $name "* ]] || continue
    d=$root/repos/$name ref=refs/remotes/$remote/$branch
    [ -e "$d" ] || git init -q -b main "$d"
    git -C "$d" remote get-url "$remote" >/dev/null 2>&1 ||
        git -C "$d" remote add "$remote" "$base/$src"
    if ! nice git -C "$d" fetch -q --no-tags "$base/$src" "+refs/heads/$branch:$ref"; then
        echo "$name: cannot fetch $remote/$branch"; rc=1; continue
    fi
    if [ "$role" = main ]; then
        if ! git -C "$d" rev-parse -q --verify refs/heads/main >/dev/null; then
            git -C "$d" checkout -q -B main --no-track "$ref"
        elif git -C "$d" merge-base --is-ancestor main "$ref"; then
            [ "$(git -C "$d" branch --show-current)" = main ] &&
                git -C "$d" merge -q --ff-only "$ref" >/dev/null || { echo "$name: cannot update main"; rc=1; }
        fi
    fi
    n=$(git -C "$d" rev-list --count "main..$ref")
    if [ "$role" = separate ]; then state="separate, $n commits of its own"
    elif [ "$n" -eq 0 ]; then state=merged
    else state="$n commits NOT in main"; fi
    printf '%-18s %-26s %s\n' "$name" "$remote/$branch" "$state"
done < "$root/catalogue/clones.tsv"
exit $rc
