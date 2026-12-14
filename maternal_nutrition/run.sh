#!/bin/sh
set -eu
cd "$(dirname "$0")"
export OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
mkdir -p data results
python3 code/01_sources.py
Rscript code/02_audit.R
Rscript code/04_tests.R
python3 code/05_check.py
python3 code/06_extend.py
mkdir -p data/library
if ! Rscript -e '.libPaths(c("data/library",.libPaths())); stopifnot(requireNamespace("read.dbc",quietly=TRUE))' 2>/dev/null; then
 R CMD INSTALL -l data/library data/read.dbc_1.2.0.tar.gz
fi
Rscript code/07_observed.R
Rscript code/08_sens.R
python3 code/09_check.py
Rscript code/10_validate.R
python3 code/11_summary.py
python3 code/12_release.py
