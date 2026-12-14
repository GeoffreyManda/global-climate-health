#!/bin/sh
set -eu
cd "$(dirname "$0")"
python3 code/fetch.py
Rscript code/public.R
python3 code/verify.py
Rscript code/checks.R
