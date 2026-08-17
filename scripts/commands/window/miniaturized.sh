#!/usr/bin/env bash
# Output: JSON {"miniaturized": true|false} or {"success": true} on set.
# Requires: AppleScript backend.
# Example: scripts/commands/window/miniaturized.sh get
#          -> {"miniaturized": false}
#          scripts/commands/window/miniaturized.sh set true
#          -> {"success": true}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0") <get|set> [true|false]" >&2; }

main() {
  [[ $# -lt 1 ]] && { usage; exit 1; }
  local cmd="$1"
  if [[ "$cmd" == "set" ]]; then
    [[ $# -eq 2 ]] || { usage; exit 1; }
    [[ "$2" == "true" || "$2" == "false" ]] || { usage; exit 1; }
  elif [[ "$cmd" == "get" ]]; then
    [[ $# -eq 1 ]] || { usage; exit 1; }
  else
    usage; exit 1
  fi
  run_backend window miniaturized "$@"
}

main "$@"