#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p data results
python3 sources.py
python3 spray.py
Rscript b2.R
python3 economics.py
Rscript wards.R
Rscript spray.R
Rscript work.R
Rscript plans.R
Rscript cil.R
python3 maps.py
python3 weather.py
python3 forecast.py
Rscript outcomes.R
Rscript risk.R
Rscript match.R
Rscript diagnostics.R
python3 monitor.py
Rscript robustness.R
python3 review.py
python3 validate.py
