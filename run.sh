#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export VECLIB_MAXIMUM_THREADS=1 OPENBLAS_NUM_THREADS=1 PYTHONDONTWRITEBYTECODE=1
mkdir -p results
(cd cohorts && shasum -a 256 -c inputs.sha256)
test -s "${GHS_W4:-inputs/nigeria/NGA_2018_GHSP-W4_v03_M_CSV.zip}" || { echo "See DATA.md for Nigeria GHS inputs" >&2; exit 1; }
pids=()
start() { (set -e; "$@") & pids+=("$!"); }
screen() {
 python3 sources/fetch.py
 python3 sources/survey.py
 python3 sources/registry.py
 Rscript methods/stations.R
 python3 sources/coverage.py
 python3 methods/station_check.py
}
climate() {
 sh adaptation/run.sh
 uv run methods/climate.py
}
start sh cohorts/run.sh
start sh maternal_nutrition/run.sh
mortality() { sh mortality_food/run.sh && sh mortality_food/run_empirical.sh; }
start mortality
start climate
start screen
start Rscript methods/run.R
rc=0
for id in "${pids[@]}"; do wait "$id" || rc=1; done
if [[ $rc != 0 ]]; then echo "At least one component failed. Integrated release withheld." >&2; exit 1;fi
sh adaptation/empirical.sh & policy_pid=$!
bash interventions/run.sh & intervention_pid=$!
bash global/run.sh
wait "$intervention_pid"
wait "$policy_pid"
python3 methods/integrate.py
Rscript methods/transport.R
Rscript methods/budget.R
python3 methods/empirical_check.py
python3 methods/check_release.py
