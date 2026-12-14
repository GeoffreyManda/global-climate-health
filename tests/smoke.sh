#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
Rscript -e 'for (p in system("git ls-files -- \"*.R\"", intern=TRUE)) parse(file=p)'
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/results"
cp methods/run.R "$work/run.R"
(cd "$work"; CORES=1 REPS=3 Rscript run.R
Rscript -e 'x=do.call(rbind,lapply(list.files("results",full.names=TRUE),read.csv));stopifnot(nrow(x)==90,all(x$runs==3),length(unique(x$study))==6)')
