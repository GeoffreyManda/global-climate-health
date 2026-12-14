#!/bin/sh
set -eu
cd "$(dirname "$0")"
python3 code/extended_fetch.py
Rscript code/empirical.R
Rscript code/reanalyse.R
python3 code/audit_empirical.py
