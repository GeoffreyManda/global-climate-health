#!/bin/sh
# Run after sh run.sh. Reuse all unchanged releases.
set -eu
cd "$(dirname "$0")"
export VECLIB_MAXIMUM_THREADS=1
fetch(){ if [ ! -s "$2" ];then curl -fsSL --max-time 600 --retry 2 "$1" -o "$2.part"; mv "$2.part" "$2";fi; }
for yr in 1998 1999 2000; do fetch "https://aqs.epa.gov/aqsweb/airdata/daily_88101_$yr.zip" "data/PM$yr.zip";done
sh code/france.sh
fetch 'https://zenodo.org/api/records/4625804/files/irs-project-1.0.1.zip/content' data/IRS.zip
fetch 'https://www.ncei.noaa.gov/pub/data/ghcn/v4/ghcnm.tavg.latest.qcf.tar.gz' data/ghcn.tar.gz
fetch 'https://downloads.psl.noaa.gov/Datasets/ncep.reanalysis.derived/surface_gauss/air.2m.mon.mean.nc' data/tair.nc
shasum -a 256 -c extended.sha256
if [ ! -f data/monthly.csv.gz ];then python3 code/stations.py;fi
python3 code/market_panel.py
Rscript code/heat_sensitivity.R
Rscript code/c2.R
Rscript code/c3.R
Rscript code/d2.R
Rscript code/d3.R
Rscript code/d4.R
python3 code/check_empirical.py
