#!/usr/bin/env bash
# Output: JSON {"name": "..."}.
# Requires: AppleScript backend. Returns the front window title.
# Example: {"name": "Window 1 — zsh"}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0")" >&2; }

main() {
  [[ $# -gt 0 ]] && { usage; exit 1; }
  run_backend window name "$@"
}

main "$@"