#!/usr/bin/env bash
# Output: JSON {"bounds": [left, top, right, bottom]} or {"success": true} on set.
# Requires: AppleScript backend.
# Example: scripts/commands/window/bounds.sh get
#          -> {"bounds": [0, 0, 800, 600]}
#          scripts/commands/window/bounds.sh set 0 0 800 600
#          -> {"success": true}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0") <get|set> [x y w h]" >&2; }

main() {
  [[ $# -lt 1 ]] && { usage; exit 1; }
  local cmd="$1"
  if [[ "$cmd" == "set" ]]; then
    [[ $# -eq 5 ]] || { usage; exit 1; }
  elif [[ "$cmd" == "get" ]]; then
    [[ $# -eq 1 ]] || { usage; exit 1; }
  else
    usage; exit 1
  fi
  run_backend window bounds "$@"
}

main "$@"