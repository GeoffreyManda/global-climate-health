#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash -n run.sh
(cd cohorts && shasum -a 256 -c inputs.sha256)
(cd mortality_food && python3 code/check_empirical.py)
(cd adaptation && python3 code/audit_empirical.py)
(cd maternal_nutrition && python3 code/09_check.py)
(cd global && python3 check.py)
(cd interventions && python3 validate.py)
python3 methods/integrate.py
python3 methods/empirical_check.py
python3 methods/check_release.py
