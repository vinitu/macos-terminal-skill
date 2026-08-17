#!/usr/bin/env bash
# Shared helpers for macos-terminal skill commands.
# All public commands produce JSON on stdout via json_wrap.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

# jq is required to build JSON output.
JQ_BIN="${JQ_BIN:-}"
if [[ -z "$JQ_BIN" ]]; then
  if JQ_BIN="$(command -v jq 2>/dev/null)"; then
    :
  elif [[ -x "/opt/homebrew/bin/jq" ]]; then
    JQ_BIN="/opt/homebrew/bin/jq"
  else
    JQ_BIN=""
  fi
fi

json_fail() {
  local msg="$1"
  printf '{"success":false,"error":"%s"}\n' "$msg"
  exit 1
}

json_ok() {
  local payload="${1:-{}}"
  printf '{"success":true,"data":%s}\n' "$payload"
}

require_arg() {
  local v="${1:-}" l="$2"
  [[ -z "$v" ]] && json_fail "missing ${l}"
}

backend_script() {
  local e="$1" a="$2"
  printf '%s/scripts/applescripts/%s/%s.applescript' "$ROOT_DIR" "$e" "$a"
}

# JSON-encode a string read from stdin as a JSON string literal (with quotes).
json_string() {
  [[ -n "$JQ_BIN" ]] || json_fail "jq is required for JSON output"
  "$JQ_BIN" -Rs .
}

# Convert AppleScript boolean text ("true"/"false") to a JSON boolean literal.
json_bool() {
  local v
  v="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
  if [[ "$v" == "true" || "$v" == "1" ]]; then
    printf 'true'
  else
    printf 'false'
  fi
}

# Wrap raw AppleScript backend output in a JSON envelope for the given entity/action.
# Extra args (the original command args) are passed through so get/set commands can
# be distinguished.
json_wrap() {
  local e="$1" a="$2" raw="$3"; shift 3
  local first_arg="${1:-}"

  # Trim trailing CR/LF.
  raw="${raw%$'\n'}"; raw="${raw%$'\r'}"

  # Common AppleScript error passthroughs — surface as JSON errors.
  case "$raw" in
    "No window"*) json_fail "$raw" ;;
    "Usage:"*) json_fail "$raw" ;;
  esac

  case "$e/$a" in
    window/count)
      [[ "$raw" =~ ^[0-9]+$ ]] || json_fail "unexpected count output: ${raw}"
      printf '{"count": %s}\n' "$raw"
      ;;
    window/close)
      printf '{"success": true}\n'
      ;;
    window/run-script)
      printf '{"success": true, "data": %s}\n' "$(printf '%s' "$raw" | json_string)"
      ;;
    window/bounds)
      if [[ "$first_arg" == "set" ]]; then
        printf '{"success": true}\n'
      else
        local arr
        arr="$(printf '%s' "$raw" | "$JQ_BIN" -c 'split(",") | map(gsub("^\\s+|\\s+$";"") | tonumber)')"
        printf '{"bounds": %s}\n' "$arr"
      fi
      ;;
    window/miniaturized)
      if [[ "$first_arg" == "set" ]]; then
        printf '{"success": true}\n'
      else
        printf '{"miniaturized": %s}\n' "$(json_bool "$raw")"
      fi
      ;;
    window/zoomed)
      if [[ "$first_arg" == "set" ]]; then
        printf '{"success": true}\n'
      else
        printf '{"zoomed": %s}\n' "$(json_bool "$raw")"
      fi
      ;;
    window/name)
      printf '{"name": %s}\n' "$(printf '%s' "$raw" | json_string)"
      ;;
    tab/busy)
      printf '{"busy": %s}\n' "$(json_bool "$raw")"
      ;;
    tab/contents)
      printf '{"contents": %s}\n' "$(printf '%s' "$raw" | json_string)"
      ;;
    tab/history)
      printf '{"history": %s}\n' "$(printf '%s' "$raw" | json_string)"
      ;;
    *)
      printf '{"success": true, "data": %s}\n' "$(printf '%s' "$raw" | json_string)"
      ;;
  esac
}

# Reject known destructive or long-running command patterns before run-script execution.
# This is a guardrail, not a sandbox; callers must still avoid destructive commands.
reject_unsafe_command() {
  local cmd="$1"
  # Destructive: rm -rf variants, mkfs, dd to devices, shutdown/reboot/halt.
  if printf '%s' "$cmd" | grep -qiE 'rm[[:space:]]+(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r)|mkfs|dd[[:space:]]+[^|;&]*(if=|of=/dev/)|(^|[^a-z])shutdown([^a-z]|$)|(^|[^a-z])reboot([^a-z]|$)|(^|[^a-z])halt([^a-z]|$)'; then
    json_fail "rejected: command matches a destructive pattern"
  fi
  # Long-running / blocking: tail -f, infinite loops, fork bombs, watch, bare yes.
  if printf '%s' "$cmd" | grep -qiE 'tail[[:space:]]+(-[a-z]*f|--follow)|while[[:space:]]+(true|:)|:[[:space:]]*\([[:space:]]*\)|(^|[^a-z])yes([^a-z]|$)|(^|[^a-z])watch[[:space:]]'; then
    json_fail "rejected: command matches a long-running pattern"
  fi
}

# Run an AppleScript backend and wrap its output as JSON.
run_backend() {
  local e="$1" a="$2"; shift 2
  local sp raw rc
  sp="$(backend_script "$e" "$a")"
  [[ -f "$sp" ]] || json_fail "backend script not found: ${sp}"
  raw="$(osascript "$sp" "$@" 2>/dev/null)" && rc=0 || rc=$?
  if [[ $rc -ne 0 ]]; then
    json_fail "osascript failed for ${e}/${a}"
  fi
  json_wrap "$e" "$a" "$raw" "$@"
}