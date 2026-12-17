# editor-defaults

Editor defaults for mixed-language repos. One `.editorconfig` for indentation and whitespace, plus small per-language overrides for Go, Makefiles, nginx logs, Markdown, and shell.

## Quick start

```sh
git clone https://github.com/ekom-k/editor-defaults.git
cd editor-defaults
./bin/editor-defaults --check
```

If you only need the rules, copy `.editorconfig` into the repository root. The CLI reads `config/overrides.yml` and does not touch editor state.

## Commands

| Flag | Meaning |
| --- | --- |
| `--check` | Validate `.editorconfig` and YAML overrides |
| `--list` | List configured language keys |
| `--lang NAME` | Print the override block for one language |
| `--print` | Print the default profile summary |
| `--config PATH` | Use an alternate YAML file |
| `-h`, `--help` | Show usage |

Exit codes: `0` success, `1` validation failure, `2` usage error.

## Sample run

```sh
$ ./bin/editor-defaults --lang nginx
language=nginx
indent_style: space
indent_size: 4
trim_trailing_whitespace: false
match: nginx.conf,access.log,error.log
```

The nginx block is intentionally not a full editorconfig match. It records the expected rules for log and conf files so the root `.editorconfig` can stay readable.

## Config shape

`config/overrides.yml` has a `defaults` map and a `languages` map. Keep keys unquoted and values scalar. The parser is line-oriented on purpose: no YAML library, no install step.

Known limits: nested maps deeper than one level are ignored, comments are not preserved in output, and `--lang` exits `1` for unknown names.

## Tests

```sh
bash tests/smoke.sh
```

The smoke test checks executable bits, validation, language listing, nginx output, defaults, and a missing-config failure.
