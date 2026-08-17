#!/usr/bin/env bash
# Output: JSON {"busy": true|false}.
# Requires: AppleScript backend. Checks the selected tab of the front window.
# Example: {"busy": false}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0")" >&2; }

main() {
  [[ $# -gt 0 ]] && { usage; exit 1; }
  run_backend tab busy "$@"
}

main "$@"