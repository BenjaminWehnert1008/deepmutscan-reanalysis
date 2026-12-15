#!/bin/bash
#SBATCH --partition=local
#SBATCH --cpus-per-task=4
#SBATCH --mem=4gb
#SBATCH --job-name=stage_reads
# Stage paired FASTQs for one study into ~/deepmutscan_repro/reads/<study>/, verified against ENA fastq_md5.
# Existing copies under ~/deepmutscan_repro/<study>/raw are hardlinked when their MD5 matches; otherwise downloaded.
# MD5s come from the live ENA filereport; if ENA's API fails, from the ENA filereport cached in
# ~/deepmutscan_repro/env/ena_runs.tsv (fetched 2026-11-24). The md5_source column says which.
set -uo pipefail
STUDY="$1"
R=~/deepmutscan_repro/reads; D="$R/$STUDY"; mkdir -p "$D"
OLD=${OLD_RAW:-~/deepmutscan_repro/$STUDY/raw}   # OLD_RAW: a raw folder named differently from the study (X25_UBE2I, X22_OCT1)
LOG="$D/stage.log"; : > "$LOG"
printf 'run\tfile\tena_md5\tverified_md5\tfile_source\tmd5_source\n' > "$D/md5.tsv.tmp"
check() { # run idx url md5 md5src
  local run=$1 i=$2 url=$3 md5=$4 msrc=$5 f="$D/${1}_${2}.fastq.gz" src got
  if [[ -s "$f" ]]; then src=present
  elif [[ -s "$OLD/${run}_${i}.fastq.gz" ]]; then ln "$OLD/${run}_${i}.fastq.gz" "$f" && src=reused_existing_copy
  else src=""; fi
  if [[ -n "$src" ]]; then got=$(md5sum "$f" | cut -d' ' -f1); [[ "$got" == "$md5" ]] || { echo "MISMATCH existing $f ($got vs $md5), re-downloading" >> "$LOG"; rm -f "$f"; src=""; }; fi
  if [[ -z "$src" ]]; then
    # -C - resumes a .part left by an interrupted transfer instead of restarting it, which matters for the
    # multi-gigabyte NovaSeq runs: without it every timeout threw away the whole file and re-downloaded it
    # (X52, 15 Dec 2026, ~800 MB per attempt against an ENA that was timing out mid-transfer). The speed
    # floor aborts a stalled transfer in a minute so a retry starts instead of hanging for the full timeout,
    # and the third attempt starts clean in case the .part itself is the problem.
    for t in 1 2 3 4; do
      (( t == 3 )) && rm -f "$f.part"
      curl -fsSL --retry 3 --retry-delay 5 --speed-limit 1024 --speed-time 60 -C - -o "$f.part" "https://$url" \
        && mv "$f.part" "$f" && break
      sleep $((t*10))
    done
    got=$(md5sum "$f" 2>/dev/null | cut -d' ' -f1); src=downloaded_ena
    # An empty got means md5sum found no file at all - the download never finished - which reads very
    # differently from a checksum that disagrees, so say which it is.
    if [[ -z "$got" ]]; then
      echo "INCOMPLETE $f - no finished download$( [[ -s "$f.part" ]] && echo " ($(stat -c %s "$f.part") bytes in $f.part, resumable)")" >> "$LOG"
    elif [[ "$got" != "$md5" ]]; then
      echo "FAIL $f md5 $got != $md5 - deleting, the next pass re-downloads it" >> "$LOG"; rm -f "$f"; got=""
    fi
  fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$run" "${run}_${i}.fastq.gz" "$md5" "$got" "$src" "$msrc"
}
export -f check; export D OLD LOG
while read -r run; do
  rep=""; msrc=ena_api_$(date -u +%F)
  for t in 1 2 3; do
    rep=$(curl -fsS --max-time 30 "https://www.ebi.ac.uk/ena/portal/api/filereport?accession=${run}&result=read_run&fields=fastq_ftp,fastq_md5&format=tsv" 2>/dev/null | tail -n +2)
    [[ "$rep" == ${run}$'\t'* ]] && break; rep=""; sleep 5
  done
  if [[ -n "$rep" ]]; then ftp=$(cut -f2 <<<"$rep"); md5=$(cut -f3 <<<"$rep")
  else
    c=$(awk -F'\t' -v r="$run" '$1==r' ~/deepmutscan_repro/env/ena_runs.tsv)
    ftp=$(cut -f7 <<<"$c"); md5=$(cut -f9 <<<"$c"); msrc=ena_filereport_cached_2026-11-24
  fi
  IFS=';' read -ra U <<<"$ftp"; IFS=';' read -ra M <<<"$md5"
  if [[ ${#U[@]} -ne 2 ]]; then echo "FAIL $run: expected 2 fastq files, ENA lists ${#U[@]}: $ftp" >> "$LOG"; continue; fi
  for i in 1 2; do
    idx=$(sed -n 's/.*_\([12]\)\.fastq\.gz$/\1/p' <<<"${U[$((i-1))]}")
    echo "$run $idx ${U[$((i-1))]} ${M[$((i-1))]} $msrc"
  done
done < "$R/$STUDY.runs" > "$D/.jobs"
xargs -P 4 -L 1 bash -c 'check "$@"' _ < "$D/.jobs" >> "$D/md5.tsv.tmp"
{ head -1 "$D/md5.tsv.tmp"; tail -n +2 "$D/md5.tsv.tmp" | sort; } > "$D/md5.tsv"; rm -f "$D/md5.tsv.tmp" "$D/.jobs"
n=$(tail -n +2 "$D/md5.tsv" | awk -F'\t' '$3==$4' | wc -l); echo "verified $n of $(( $(wc -l < "$R/$STUDY.runs") * 2 )) files" | tee -a "$LOG"
cat "$LOG"
