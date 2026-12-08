#!/bin/bash
# Headless demo of "Active target tracking with self-triggered communications"
# (Zhou & Tokekar, ICRA 2017) in GNU Octave.
#  1. Stationary target (paper Fig. 8): self-triggered vs periodic (constant)
#     communication for several team sizes; upstream selffun.m/periodicfun.m.
#  2. Moving target: the four strategies of
#     comparison_of_four_cases_for_moving_target_tracking (centralized /
#     decentralized KF x periodic / self-triggered).
# Env: NLIST (Octave range, default 3:3:30), TRIALS (default 10), JOBS
# (parallel Octave processes, default 3), FULL=1 -> paper setting
# (N=3:30, 30 trials, as in mainselfper.m), SEED (default 1), OUT (default /out).
set -u
REPO=/repo
DEMO=$REPO/docker/demo
OUT=${OUT:-/out}; mkdir -p "$OUT"
JOBS=${JOBS:-3}; SEED=${SEED:-1}
if [ "${FULL:-0}" = "1" ]; then NLIST="3:30"; TRIALS=30; else NLIST=${NLIST:-3:3:30}; TRIALS=${TRIALS:-10}; fi
OCT="octave-cli --norc --no-history"
STAT="$REPO/comparison_self&periodic_different_number_robots"
MOV="$REPO/comparison_of_four_cases_for_moving_target_tracking"

echo "[demo] Octave: $(octave-cli --version | head -1)"
echo "[demo] part 1: stationary target, N=$NLIST, trials=$TRIALS, jobs=$JOBS"
start=$(date +%s)
pids=()
for j in $(seq 1 "$JOBS"); do
  ( cd "$STAT" && $OCT --eval "addpath('$DEMO'); Ns=($NLIST); Ns=Ns($j:$JOBS:end); if ~isempty(Ns), stationary_sweep(Ns, $TRIALS, $SEED*100+$j, '$OUT/stationary_$j.csv'); end" ) &
  pids+=($!)
done
fail=0
for p in "${pids[@]}"; do wait "$p" || fail=1; done
echo "[demo] part 1 took $(( $(date +%s) - start )) s"
files=$(ls "$OUT"/stationary_*.csv 2>/dev/null | sed "s/.*/'&'/" | paste -sd, -)
( cd "$STAT" && $OCT --eval "addpath('$DEMO'); ok=summarize_stationary({$files}, '$OUT/fig8_stationary.png'); exit(~ok)" ) | tee "$OUT/summary.txt"
ok1=${PIPESTATUS[0]}

echo
echo "[demo] part 2: moving target, four strategies (N=6, 2000 steps)"
( cd "$MOV" && $OCT --eval "addpath('$DEMO'); moving_target(6, 2000, $SEED)" ) | tee "$OUT/moving_target.txt"
ok2=${PIPESTATUS[0]}

if [ "$fail" = 0 ] && [ "$ok1" = 0 ] && [ "$ok2" = 0 ] && ! grep -q WARNING "$OUT/moving_target.txt"; then
  echo "[demo] RESULT: PASS (code runs; see CLAIM lines for the paper's quantitative claims)"
else
  echo "[demo] RESULT: FAIL"; exit 1
fi
