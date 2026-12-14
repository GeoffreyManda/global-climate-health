#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p data results
shasum -a 256 -c inputs.sha256
python3 code/weather.py
python3 code/rain.py
if [ ! -s data/measurements.tsv.gz ]; then
 unzip -p ../inputs/maled/*_Participant_repeated_measures.txt.zip | LC_ALL=C cut -f2,4,307,328,351,391,425 | gzip -c >data/measurements.tsv.gz
fi
Rscript code/panel.R
python3 code/region.py
Rscript code/tza.R
python3 code/check.py
