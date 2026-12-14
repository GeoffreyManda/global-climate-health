# Data access and reproduction

## Check the archived analyses

Download the [aggregate results](https://github.com/GeoffreyManda/global-climate-health/releases/tag/v1.0.0) with `make results` from the repository root. This verifies the [SHA-256 checksum](aggregate-results.sha256) before restoring tables beside the analysis scripts. Existing files with different content are never replaced. For offline use, run `python3 restore.py /path/to/aggregate-results-v1.0.0.zip` with the downloaded archive.

Run `make check` at the repository root with Python 3.11 or later, Git and Bash. This checks the published tables, study coverage, internal links and statistical identities offline. It does not refit the models. The [global checks](global/check.py) include the five differences between published totals and age-specific reconstructions.

Run `make smoke` with R and data.table. This parses the R scripts and runs the six simulations with three replications in a disposable directory. For the full simulations, run `Rscript methods/run.R` in a separate checkout. The default of 1,000 replications replaces the simulation tables. Elapsed times depend on the machine.

## Reproduce the temperature bands example

[Study question and interpretation](interventions/heat_bands.md) · [Analysis](interventions/heat_bands.R)

From the repository root, run the following in a POSIX shell with curl and a working R package library.

```sh
cd interventions
python3 example_inputs.py
Rscript -e 'install.packages(c("data.table","lubridate","mixmeta","tsModel","dlnm"), repos="https://cloud.r-project.org")'
Rscript heat_bands.R
```

The downloader checks Git object hashes at the pinned [upstream revision](https://github.com/anavica/mcc_ccattr_NCC/tree/5f719165ec26fa7c8913736af9ffc2067660d516). The ten example cities are hypothetical. This example does not require the 732-location mortality records.

## Prepare the full analysis

Use a separate working copy. The full pipeline retrieves large files and replaces local results. Use the R and Python dependencies listed in the [README](README.md), plus sandwich, splines, MASS, unzip, GNU-compatible command-line tools and system libraries for spatial analysis. The source scripts specify the individual endpoints. `methods/climate.py` uses uv with inline dependency versions. The full run depends on upstream services and on authorised access to the following files. The inputs directory is ignored by Git.

| Directory under inputs | Required source |
|---|---|
| maled | [ClinEpiDB](https://clinepidb.org/) MAL-ED 0–60 months release 0021. Retain the four original zipped tables listed in the [checksum file](cohorts/inputs.sha256). |
| mango | [MANGO main trial data](https://doi.org/10.5281/zenodo.3256555). Save MANGO_database.dta under the local filename in the checksum file. |
| tanzania | [NPS wave 5](https://microdata.worldbank.org/catalog/5639), version 02, Stata 14 archive. |
| nigeria | [GHS Panel wave 4](https://microdata.worldbank.org/catalog/3557), NGA_2018_GHSP-W4_v03_M_CSV.zip. Alternatively set GHS_W4 to an absolute path. |

Check the local copies with `(cd cohorts && shasum -a 256 -c inputs.sha256)`. Run `bash run.sh` followed by `bash methods/verify.sh`. The temperature bands example runs separately. The input manifests (`sources/manifest.csv`), market screen (`mortality_food/results/D3_screen.csv`), global sources (`global/results/source_hashes.csv`) and intervention receipts (`interventions/results/source_receipts.csv`) identify the source versions. A changed upstream file may stop an exact reproduction. Record the new version and compare it with the original before treating results as comparable.

## Scope of redistribution

This repository publishes analysis code, research drafts, source references and selected derived outputs. It omits participant records, local caches and restricted survey archives. Public access to the repository does not grant access to data held by study teams. Follow the terms of each provider and cite the underlying study for each analysis. No additional licence is granted here for third-party materials.

Report reproducibility problems through GitHub issues. Include the command, software versions and an aggregate or synthetic example. Keep participant details and access credentials out of issues and pull requests.
