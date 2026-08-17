#!/usr/bin/env bash
# Output: JSON {"success": true, "data": "..."}.
# Requires: AppleScript backend.
# Safety: rejects known destructive and long-running command patterns before
# execution. This is a guardrail, not a sandbox.
# Example: scripts/commands/window/run-script.sh "echo hello"
#          -> {"success": true, "data": "done"}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0") <command> [front-window|new-window]" >&2; }

main() {
  [[ $# -lt 1 || $# -gt 2 ]] && { usage; exit 1; }
  reject_unsafe_command "$1"
  local target="${2:-new-window}"
  [[ "$target" == "front-window" || "$target" == "new-window" ]] || { usage; exit 1; }
  run_backend window run-script "$@"
}

main "$@"