#!/bin/sh
# Stage-1 v4 regression: 5 input scenarios vs oracle
cd "$(dirname "$0")/../.."
ST=${1:-1}
for cfg in "1 0" "0 1" "1 1" "0 2" "1 2"; do
  set -- $cfg
  rm -f /tmp/v4_$ST_$1_$2.txt
  out/oracle $ST 12000 $1 $2 > /tmp/pc_$ST_$1_$2.txt
  python3 tools/v4/trace_v4.py 12000 /tmp/v4_$ST_$1_$2.txt C-BIOS_MSX2 $ST $1 $2 >/dev/null || { echo BUILD/RUN FAILED; exit 1; }
  printf "inv=%s in=%s: " $1 $2; python3 tools/v4/diff_trace.py /tmp/pc_$ST_$1_$2.txt /tmp/v4_$ST_$1_$2.txt 1 | head -6
done
