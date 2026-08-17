#!/usr/bin/env bash
# Output: JSON {"count": N}.
# Requires: AppleScript backend.
# Example: {"count": 3}
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_lib/common.sh"

usage() { echo "Usage: $(basename "$0")" >&2; }

main() {
  [[ $# -gt 0 ]] && { usage; exit 1; }
  run_backend window count "$@"
}

main "$@"