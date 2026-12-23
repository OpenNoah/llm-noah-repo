#!/bin/bash
# Clone or update repos/ from the workspaces listed in catalogue/clones.tsv, and
# show what is not merged yet. Reads the workspaces, writes only to repos/.
#
# "into branch" is the clone's branch that unites the sources; qemu has one per
# QEMU version. Roles:
#        main      "into" starts from it and is fast-forwarded to it when possible
#        merge     to be merged into "into" by the workspace's own session
#        layer     a project's own changes on top of main, which stays pure: "into" is
#                  a copy of the source branch, also after the project rebased it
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
while IFS=$'\t' read -r name into remote src branch role; do
    case $name in ''|'#'*) continue ;; esac
    [ $# -eq 0 ] || [[ " $* " == *" $name "* ]] || continue
    case $src in https://*) ;; *) src=$base/$src ;; esac
    d=$root/repos/$name ref=refs/remotes/$remote/$branch
    [ -e "$d" ] || git init -q -b "$into" "$d"
    git -C "$d" remote get-url "$remote" >/dev/null 2>&1 ||
        git -C "$d" remote add "$remote" "$src"
    if ! nice git -C "$d" fetch -q --no-tags "$src" "+refs/heads/$branch:$ref"; then
        echo "$name: cannot fetch $remote/$branch"; rc=1; continue
    fi
    if [ "$role" = main ]; then
        if [ "$(git -C "$d" symbolic-ref --short HEAD)" = "$into" ]; then
            if ! git -C "$d" rev-parse -q --verify HEAD >/dev/null; then
                git -C "$d" reset -q --hard "$ref"
            elif git -C "$d" merge-base --is-ancestor HEAD "$ref"; then
                git -C "$d" merge -q --ff-only "$ref" >/dev/null || { echo "$name: cannot update $into"; rc=1; }
            fi
        elif ! git -C "$d" rev-parse -q --verify "refs/heads/$into" >/dev/null ||
             git -C "$d" merge-base --is-ancestor "$into" "$ref"; then
            git -C "$d" branch -q -f --no-track "$into" "$ref" || rc=1
        fi
    fi
    if [ "$role" = layer ]; then
        if [ "$(git -C "$d" symbolic-ref --short HEAD)" = "$into" ]; then
            echo "$name: $into is checked out, not updated"; rc=1
        else
            git -C "$d" branch -q -f --no-track "$into" "$ref" || rc=1
        fi
        state="$(git -C "$d" rev-list --count "main..$ref") commits on top of main"
        behind=$(git -C "$d" rev-list --count "$ref..main")
        [ "$behind" -eq 0 ] || state="$state, main is $behind ahead"
        printf '%-18s %-26s %s\n' "$name" "$remote/$branch" "$state"
        continue
    fi
    n=$(git -C "$d" rev-list --count "$into..$ref")
    if [ "$role" = separate ]; then state="separate, $n commits of its own"
    elif [ "$n" -eq 0 ]; then state="merged into $into"
    else state="$n commits NOT in $into"; fi
    printf '%-18s %-26s %s\n' "$name" "$remote/$branch" "$state"
done < "$root/catalogue/clones.tsv"
exit $rc
