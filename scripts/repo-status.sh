#!/bin/bash
# Compare every checkout in catalogue/repos.tsv with where it is published,
# and print a Markdown table. Read-only: no fetch, no index refresh.
#
# Usage: scripts/repo-status.sh [--offline]
#   --offline   do not ask the remotes (git ls-remote)
# NOAH_HOME: directory holding the workspaces (default $HOME)
set -uo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_TERMINAL_PROMPT=0
root=$(cd "$(dirname "$0")/.." && pwd)
base=${NOAH_HOME:-$HOME}
offline=
[ "${1:-}" = --offline ] && offline=1

declare -A heads
echo "| checkout | branch | head | changed / untracked | published |"
echo "|---|---|---|---|---|"
while IFS=$'\t' read -r path branch url rbranch; do
    case $path in ''|'#'*) continue ;; esac
    d=$base/$path
    if ! head=$(git -C "$d" rev-parse --verify -q "$branch^{commit}" 2>/dev/null); then
        echo "| $path | $branch | **missing** | | |"
        continue
    fi
    st=$(git -C "$d" status --porcelain 2>/dev/null)
    un=$(grep -c '^??' <<<"$st")
    ch=$(grep -vc -e '^??' -e '^$' <<<"$st")
    if [ "$url" = - ]; then
        pub="**local only**"
    elif [ -n "$offline" ]; then
        pub="not checked"
    else
        [ -n "${heads[$url]+x}" ] ||
            heads[$url]=$(timeout 60 git ls-remote --heads "$url" </dev/null 2>/dev/null)
        r=$(awk -v b="refs/heads/$rbranch" '$2 == b {print $1}' <<<"${heads[$url]}")
        if [ -z "$r" ]; then
            pub="**remote branch not found or unreachable**"
        elif [ "$r" = "$head" ]; then
            pub="up to date"
        elif git -C "$d" cat-file -e "$r^{commit}" 2>/dev/null; then
            a=$(git -C "$d" rev-list --count "$r..$head")
            b=$(git -C "$d" rev-list --count "$head..$r")
            pub="**$a to push**, $b to pull"
        else
            pub="remote has commits not fetched here"
        fi
    fi
    echo "| $path | $branch | ${head:0:10} | $ch / $un | $pub |"
done < "$root/catalogue/repos.tsv"
