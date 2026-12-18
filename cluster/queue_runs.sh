#!/bin/bash
# Queue every arm that has a final params file (<sheet>__<arm>.yaml) for every samplesheet of the
# given studies, in order, through
# cluster/submit_run.sh (which enforces the 64-CPU cap). Waits while >= 56 CPUs are used/queued.
# Usage: queue_runs.sh STUDY [STUDY...]   (run with nohup on nightingale)
set -uo pipefail
REPO=~/deepmutscan_repro/deepmutscan-reanalysis
cd "$REPO"
used() { squeue -h -u "$USER" -t RUNNING,PENDING -o '%C' | awk '{s+=$1} END {print s+0}'; }
for STUDY in "$@"; do
  until grep -q "^verified \([0-9]*\) of \1 files" ~/deepmutscan_repro/reads/$STUDY/stage.log 2>/dev/null; do
    echo "$(date -u +%FT%TZ) waiting for verified reads of $STUDY"; sleep 120; done
  for sheet in $(ls studies/$STUDY/samplesheets/ | grep '\.csv$' | sort -V); do
    for pf in $(ls studies/$STUDY/params/ | grep "^${sheet%.csv}__[A-Za-z0-9-]*\.yaml$" | sort); do
      arm=${pf#${sheet%.csv}__}; arm=${arm%.yaml}
      # skip a sheet/arm already submitted from the current inputs commit
      head=$(git rev-parse HEAD)
      if grep -lqs "^INPUTS_COMMIT=${head}$" "$HOME"/deepmutscan_repro/state/runs/${sheet%.csv}__*__${arm}__*/record_meta.env \
         && compgen -G "$HOME/deepmutscan_repro/state/runs/${sheet%.csv}__*__${arm}__*/logs/*.out" >/dev/null; then
        echo "$(date -u +%FT%TZ) $STUDY $sheet $arm already submitted at ${head:0:7}, skipping"; continue; fi
      for try in 1 2 3 4 5 6 7 8 9 10; do
        while (( $(used) >= 56 )); do sleep 60; done
        out=$(cluster/submit_run.sh "$STUDY" "$sheet" "$pf" "$arm" --cpus-per-task=8 --mem=24gb 2>&1)
        rc=$?
        echo "$(date -u +%FT%TZ) $STUDY $sheet $arm try=$try rc=$rc $(echo "$out" | grep -E "Submitted|Run ID|REFUSED|MISSING|unbound|rror" | tr '\n' ' ')"
        (( rc == 0 )) && break
        echo "$out" | grep -q 'REFUSED: you already have' || break   # only retry the CPU-cap refusal
        sleep 120
      done
      sleep 2
    done
  done
done
echo "$(date -u +%FT%TZ) all submitted"
