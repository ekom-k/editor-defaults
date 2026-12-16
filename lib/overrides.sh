# shellcheck shell=bash

override_config_path() {
  local root="$1"
  printf '%s/config/overrides.yml\n' "$root"
}

override_languages() {
  local config="$1"
  [[ -f "$config" ]] || return 1
  awk '
    /^languages:[[:space:]]*$/ { in_lang = 1; next }
    in_lang && /^[^[:space:]]/ { in_lang = 0 }
    in_lang && /^  [a-z0-9_-]+:[[:space:]]*$/ {
      key = $1
      sub(/:$/, "", key)
      print key
    }
  ' "$config"
}

override_lookup() {
  local config="$1" lang="$2"
  [[ -f "$config" ]] || return 1
  awk -v wanted="$lang" '
    /^languages:[[:space:]]*$/ { in_lang = 1; next }
    in_lang && /^[^[:space:]]/ { in_lang = 0 }
    in_lang && /^  [a-z0-9_-]+:[[:space:]]*$/ {
      key = $1
      sub(/:$/, "", key)
      active = (key == wanted)
      if (active) print "language=" key
      next
    }
    in_lang && active && /^    [a-z_]+:[[:space:]]*/ {
      line = $0
      sub(/^    /, "", line)
      print line
    }
  ' "$config"
}

override_validate() {
  local root="$1" config="$2" editorconfig="$1/.editorconfig"
  [[ -f "$editorconfig" ]] || return 1
  [[ -f "$config" ]] || return 1
  grep -q '^root = true$' "$editorconfig" || return 1
  override_languages "$config" >/dev/null || return 1
  return 0
}
