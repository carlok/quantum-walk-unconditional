#!/bin/bash
# Compile QuantumWalkUnconditional.lean and run scripts/Check.lean against .olean files of the port compiled elsewhere.
# This does not build the OpenAI modules. Usage: scripts/check_prebuilt.sh [DIR holding OAI/**/*.olean, default .oai-olean]
set -euo pipefail
cd "$(dirname "$0")/.."
oai=$(cd "${1:-.oai-olean}" && pwd)
out="$PWD/.lake/prebuilt"
mkdir -p "$out"
lake build QuantumWalkMixing
# LEAN_PATH: the bridge's output, then the port's .olean files, then Lake's own paths.
run() { lake env sh -c 'LEAN_PATH="$0:$1:$LEAN_PATH"; export LEAN_PATH; shift; exec lean "$@"' "$out" "$oai" "$@"; }
run -DautoImplicit=false -o "$out/QuantumWalkUnconditional.olean" QuantumWalkUnconditional.lean
run scripts/Check.lean
