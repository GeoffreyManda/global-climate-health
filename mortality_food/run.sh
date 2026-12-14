#!/bin/sh
set -eu
cd "$(dirname "$0")"
export VECLIB_MAXIMUM_THREADS=1
sh code/fetch.sh
shasum -a 256 -c checksums.sha256
Rscript code/heat.R
python3 code/market_screen.py
python3 code/audit.py
Rscript code/test.R
