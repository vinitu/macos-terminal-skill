#!/usr/bin/env bash
# Output: JSON {"history": "..."}.
# Requires: AppleScript backend. Returns history of the selected tab, or the
# tab at the given 1-based index.
# Example: scripts/commands/tab/history.sh
#          -> {"history": "$ ls\n$ cd ~"}
#          scripts/commands/tab/history.sh 2
#          -> {"history": "..."}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0") [tab-index]" >&2; }

main() {
  [[ $# -gt 1 ]] && { usage; exit 1; }
  if [[ $# -eq 1 ]]; then
    [[ "$1" =~ ^[0-9]+$ ]] || { usage; exit 1; }
  fi
  run_backend tab history "$@"
}

main "$@"