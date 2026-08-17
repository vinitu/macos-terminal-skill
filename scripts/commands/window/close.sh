#!/usr/bin/env bash
# Output: JSON {"success": true}.
# Requires: AppleScript backend. Closes the front window.
# Example: {"success": true}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0")" >&2; }

main() {
  [[ $# -gt 0 ]] && { usage; exit 1; }
  run_backend window close "$@"
}

main "$@"