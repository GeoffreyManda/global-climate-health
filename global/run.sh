#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p data results
python3 fetch.py
python3 frame.py
python3 trials.py
growth(){
 if [[ ! -s data/growth.gz ]]; then
 unzip -p ../inputs/maled/*Participant_repeated_measures.txt.zip | LC_ALL=C cut -f2,4,351,413,423,445,448 | awk -F'\t' 'NR==1||$5!=""||$3!=""'|gzip >data/growth.part
 mv data/growth.part data/growth.gz
 fi
 Rscript growth.R
}
growth & a=$!
python3 future.py & b=$!
python3 history.py & c=$!
Rscript diet.R
Rscript grid.R
Rscript stress.R
wait "$a"
wait "$b"
wait "$c"
python3 replicate.py
python3 age.py
python3 check.py
