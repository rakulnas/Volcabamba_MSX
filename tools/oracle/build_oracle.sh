#!/bin/sh
# PC-logic oracle: FIX23's transliteration of the original HSP code, compiled headless.
# Usage: tools/oracle/build_oracle.sh  ->  out/oracle ; out/oracle STAGE TICKS [invincible] > trace
set -eu
cd "$(dirname "$0")/../.."
mkdir -p out
S=reference/fix23_src
gcc -O1 -w -I tools/oracle/inc -I $S -DVOLCA_TEST -o out/oracle tools/oracle/host.c $S/hspdx.c $S/gen/*.c
