#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CLI="$ROOT_DIR/bin/editor-defaults"
CONFIG="$ROOT_DIR/config/overrides.yml"

fail() {
  printf 'not ok: %s\n' "$1" >&2
  exit 1
}

[[ -x "$CLI" ]] || fail "cli is not executable"
[[ -f "$CONFIG" ]] || fail "config missing"

"$CLI" --check >/dev/null || fail "check failed"

langs="$("$CLI" --list)"
grep -qx 'nginx' <<<"$langs" || fail "nginx missing from list"
grep -qx 'go' <<<"$langs" || fail "go missing from list"

block="$("$CLI" --lang nginx)"
grep -qx 'language=nginx' <<<"$block" || fail "nginx block missing"
grep -qx 'indent_size: 4' <<<"$block" || fail "nginx indent size"
grep -qx 'trim_trailing_whitespace: false' <<<"$block" || fail "nginx trim setting"

defaults="$("$CLI" --print)"
grep -qx 'default_indent_size=2' <<<"$defaults" || fail "default indent size"

"$CLI" --config "$ROOT_DIR/config/missing.yml" --check >/dev/null 2>&1 && fail "missing config accepted"

printf 'ok: smoke tests passed\n'
