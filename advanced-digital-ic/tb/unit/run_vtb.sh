#!/usr/bin/env bash
# Build and run a self-checking Verilog testbench with Verilator.
#   run_vtb.sh TB_NAME LOG  -- source list comes from tb/unit/<TB_NAME>.f
set -euo pipefail
TB=$1 LOG=$2
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
BD=$ROOT/build/vtb/$TB
mkdir -p "$BD" "$(dirname "$LOG")"
SRCS=$(sed "s|^|$ROOT/|" "$ROOT/tb/unit/$TB.f" | tr '\n' ' ')
{
  echo "\$ verilator --binary --timing -Wno-fatal --top-module $TB $(cat "$ROOT/tb/unit/$TB.f" | tr '\n' ' ')"
  verilator --binary --timing -Wno-fatal -Wno-lint -Wno-style -O3 --top-module "$TB" \
      --Mdir "$BD" -o "V$TB" $SRCS >"$BD/build.log" 2>&1 || { cat "$BD/build.log"; exit 1; }
  echo "\$ ./V$TB"
  start=$(date +%s.%N)
  "$BD/V$TB"
  echo "runtime: $(python3 -c "print(round($(date +%s.%N)-$start,1))") s"
} 2>&1 | tee "$LOG"
grep -q "RESULT: PASS" "$LOG"
