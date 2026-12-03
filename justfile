dev := if env_var_or_default("IN_NIX_SHELL", "") == "" { "nix develop -c --" } else { "" }

default:
    @just --list

shell:
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -n "${IN_NIX_SHELL:-}" ]; then
      echo "Already inside the dev shell."
      exit 0
    fi
    exec nix develop

new-day day lang="":
    #!/usr/bin/env bash
    set -euo pipefail
    day='{{day}}'
    lang='{{lang}}'
    if ! [[ "$day" =~ ^[0-9]+$ ]] || [ "$day" -lt 1 ] || [ "$day" -gt 25 ]; then
      echo "error: day must be a number between 1 and 25" >&2
      exit 1
    fi
    if [ -z "$lang" ]; then
      pick=$(bash pick-lang.sh "$day")
      lang=$(echo "${pick##* }" | tr '[:upper:]' '[:lower:]')
      echo "language picked: $pick"
    fi
    if [ "$lang" != nix ] && [ "$lang" != lua ]; then
      echo "error: no scaffolding for \"$lang\" (implemented: nix, lua)" >&2
      exit 1
    fi
    d=$(printf "day%02d" "$day")
    mkdir -p "$d"
    touch "$d/input.txt" "$d/example.txt"
    for p in 1 2; do
      f="$d/part$p.$lang"
      if [ -f "$f" ]; then
        echo "kept existing $f"
      elif [ "$lang" = lua ]; then
        printf '%s\n' \
          "-- Advent of Code 2026 — day $day, part $p" \
          'local dir = arg[0]:match("^(.*/)") or "./"' \
          'assert(io.open(dir .. "input.txt")):read("a")' \
          "error(\"day $day part $p: not implemented yet\")" \
          >"$f"
      else
        printf '%s\n' \
          "# Advent of Code 2026 — day $day, part $p" \
          'input:' \
          "throw \"day $day part $p: not implemented yet\"" \
          >"$f"
      fi
      echo "created $f"
    done
    echo "day $day ready — put the example in $d/example.txt and solve $d/part1.$lang"

alias day := new-day

lang day:
    #!/usr/bin/env bash
    set -euo pipefail
    day='{{day}}'
    if ! [[ "$day" =~ ^[0-9]+$ ]] || [ "$day" -lt 1 ] || [ "$day" -gt 25 ]; then
      echo "error: day must be a number between 1 and 25" >&2
      exit 1
    fi
    bash pick-lang.sh "$day"

solve day part="1":
    #!/usr/bin/env bash
    set -euo pipefail
    d=$(printf "day%02d" '{{day}}')
    p='{{part}}'
    if [ -f "$d/part$p.nix" ]; then
      nix eval --impure --expr "import ./$d/part$p.nix (builtins.readFile ./$d/input.txt)"
    elif [ -f "$d/part$p.lua" ]; then
      {{dev}} lua "$d/part$p.lua"
    else
      echo "error: no part $p implementation in $d/ (partN.nix or partN.lua)" >&2
      exit 1
    fi

example day:
    #!/usr/bin/env bash
    set -euo pipefail
    d=$(printf "day%02d" '{{day}}')
    run_part() { # dir part input-file
      local d="$1" p="$2" f="$3"
      if [ -f "$d/part$p.nix" ]; then
        nix eval --impure --expr "import ./$d/part$p.nix (builtins.readFile ./$f)"
      elif [ -f "$d/part$p.lua" ]; then
        {{dev}} lua "$d/part$p.lua" "$f"
      else
        echo "error: no part $p implementation in $d/ (partN.nix or partN.lua)" >&2
        return 1
      fi
    }
    for p in 1 2; do
      printf "example part %s: " "$p"
      if out=$(run_part "$d" "$p" "$d/example.txt" 2>/dev/null); then
        echo "$out"
      else
        out=$(run_part "$d" "$p" "$d/example.txt" 2>&1 || true)
        msg=$(echo "$out" | grep -Ev '^(warning:|stack traceback:|\s|\[C:)' | tail -1 | sed 's/^[[:space:]]*//')
        echo "(failed: $msg)"
      fi
    done

update:
    nix flake update
