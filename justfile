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

solve day part="1":
    @nix eval --impure --expr "import ./$(printf "day%02d" {{day}})/part{{part}}.nix (builtins.readFile ./$(printf "day%02d" {{day}})/input.txt)"

example day:
    #!/usr/bin/env bash
    set -euo pipefail
    d=$(printf "day%02d" {{day}})
    for p in 1 2; do
      printf "example part %s: " "$p"
      if out=$(nix eval --impure --expr "import ./$d/part$p.nix (builtins.readFile ./$d/example.txt)" 2>&1); then
        echo "$out"
      else
        echo "(failed: $(echo "$out" | tail -1 | sed 's/^[[:space:]]*//'))"
      fi
    done

# Update the flake lock (toolchain refresh)
update:
    nix flake update
