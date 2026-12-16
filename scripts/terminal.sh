#!/usr/bin/env bash
set -euo pipefail

# DP-0(4K) -> youcheng-4k 18.45pt；DP-7(2K) 及其他 -> youcheng 12pt
output=$(i3-msg -t get_workspaces | python3 -c '
import json, sys
for workspace in json.load(sys.stdin):
    if workspace["focused"]:
        print(workspace["output"])
        break
')

case "$output" in
    DP-0) profile=9c8f65e6-1e17-4e7a-a5b8-747cb1f7d6b6 ;;
    *) profile=b1dcc9dd-5262-4d8d-a863-c897e6d979b9 ;;
esac

exec gnome-terminal --window --profile="$profile"
