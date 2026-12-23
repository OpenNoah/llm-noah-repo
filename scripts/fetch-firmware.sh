#!/bin/bash
# Download the firmware listed in catalogue/nas-firmware.tsv from the NAS into
# assets/firmware/. Resumes; files that are complete are skipped.
# local.env (not in git) sets NAS_URL, the address of the NAS's Noah directory.
#
# Usage: scripts/fetch-firmware.sh [model...]
set -uo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/local.env"
rc=0
while IFS=$'\t' read -r model size path; do
    case $model in ''|'#'*) continue ;; esac
    [ $# -eq 0 ] || [[ " $* " == *" $model "* ]] || continue
    out=$root/assets/firmware/$model/${path##*/}
    mkdir -p "${out%/*}"
    [ -f "$out" ] && continue
    url=$NAS_URL/$(python3 -I -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$path")
    if curl -sS -f --retry 5 --retry-delay 10 -C - -o "$out.part" "$url" &&
       [ "$(stat -c %s "$out.part")" = "$size" ]; then
        mv "$out.part" "$out"; echo "ok $(date +%T) $model ${path##*/}"
    else
        echo "FAILED $model ${path##*/}"; rc=1
    fi
done < "$root/catalogue/nas-firmware.tsv"
exit $rc
