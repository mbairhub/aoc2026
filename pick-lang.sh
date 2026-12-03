#!/usr/bin/env bash
langs=(APL BQN J Uiua Factor Forth Prolog SQL Haskell Idris Elm Gleam Racket Janet awk sed jq Perl Tcl m4 Pony Eiffel Ada COBOL Fortran Smalltalk Lua Crystal Nim Zig Odin Brainfuck Befunge Piet Nix Excel)
RANDOM=$(( $1 * 2026 ))
echo "Day $1: ${langs[RANDOM % ${#langs[@]}]}"