#!/bin/sh
set -eu
mkdir -p data results
get() { if [ ! -s "$2" ]; then curl -fsSL --retry 2 --max-time 120 "$1" -o "$2.part"; mv "$2.part" "$2"; fi; }
get 'https://raw.githubusercontent.com/gasparrini/dlnm/master/data/chicagoNMMAPS.rda' data/chicago.rda
get 'https://fred.stlouisfed.org/graph/fredgraph.csv?id=ILCOOK1POP' data/pop.csv
get 'https://archive-api.open-meteo.com/v1/archive?latitude=41.87&longitude=-87.75&start_date=1986-07-01&end_date=2020-12-31&hourly=temperature_2m&models=era5_land&timezone=GMT&elevation=nan' data/weather.json
