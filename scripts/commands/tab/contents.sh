#!/usr/bin/env bash
# Output: JSON {"contents": "..."}.
# Requires: AppleScript backend. Returns contents of the selected tab.
# Example: {"contents": "last command output"}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0")" >&2; }

main() {
  [[ $# -gt 0 ]] && { usage; exit 1; }
  run_backend tab contents "$@"
}

main "$@"