# Adaptation, attribution and allocation

[Download the tables](https://github.com/GeoffreyManda/global-climate-health/releases/tag/v1.0.0) · [Reproduction instructions](../DATA.md)

[Empirical analyses, weather linkages and European policy replication](empirical.md)

The [programme plan](../PROTOCOLS.md) defines the eight main questions. Each has a public-data feasibility analysis and a separate statistical function. The public data retrieved here support descriptions of records, populations and financing. They do not yet identify mortality prevented by an intervention, deaths attributable to climate change or a preferred allocation. No synthetic observations enter the public results.

## Reproduction

Run `sh run.sh` from this folder. The script reuses the 13 inputs in source manifest (`results/sources.json`), checks SHA-256, regenerates the observed summaries, verifies them with a separate Python implementation and runs the estimator checks in memory. The tested environment used R 4.5.3 with data.table 1.18.4, jsonlite 2.0.0 and readxl 1.5.0, plus Python 3 and curl. Keep the dated source manifest with the analysis. Several APIs revise data retrospectively. A changed file hash requires a new release review.

[Source processing](code/public.R) · [Statistical functions](code/estimators.R) · [Independent checks](code/verify.py) · [Synthetic test cases](code/checks.R)

## What the public records establish

### E1. Time between a heat bulletin and the start of its validity

The [Iowa Environmental Mesonet archive](https://mesonet.agron.iastate.edu/nws/) yielded 3,998 warning or advisory events across the 2023 and 2024 US archive queries. Among excessive heat warnings, 247 of 607 in 2023 and 148 of 352 in 2024 had less than 12 hours between the earliest product time and the first associated valid start. This is a US archive pilot within a global search. It measures the timing of the archived products. Public receipt, staff response, contemporaneous forecasts and linked mortality remain unobserved.

Events (`results/E1_warning_events.csv`) · Summary (`results/E1_warning_summary.csv`) · Lead times (`results/E1_lead_times.csv`)

Group records by VTEC year, office, phenomenon, significance and event ID. EH/W denotes an excessive heat warning and HT/Y a heat advisory. Within the earliest product timestamp, use the earliest start. Retain cancellation codes and nonpositive leads for review against the original bulletins. The 6, 12 and 24 hour cut-offs are descriptive. The 2,000 office bootstrap draws show sensitivity to office composition. They do not account for storms spanning multiple offices.

### E2. Policy documentation

The [global registry](https://github.com/sparklabnyc/heat_health_action_plan_registry/tree/c8515fe706745c4cfa5a2c3ed5e5e7c9f6f44141) contains 240 entries across 36 country labels. Of those entries, 189 carry an occupational tag and 213 an institutional tag. Different entries can describe one programme. Fifteen entries lack a source URL in the URL field. Publication year and subject tags cannot establish whether a service operated.

Document-level review list (`results/E2_document_review.csv`) · Jurisdictions (`results/E2_registry.csv`) · Subject tags (`results/E2_metadata_tags.csv`)

Review repeated titles and country, state, city and year matches before assigning a policy identifier. Retrieve dated notices, implementation and budget records for each component. Record a first active season only after verifying delivery. Leave unknown status unresolved. Never code a missing registry entry as an untreated jurisdiction.

### E3. Facility locations

The [2019 Maina inventory](https://doi.org/10.6084/m9.figshare.c.4399445) supplies a historical African pilot of 98,745 records across 50 countries. In 96,395 records both coordinates passed a global range check and were not jointly zero. The remaining 2,350 require review. Even a plausible coordinate cannot verify neonatal care, current operation, cooling equipment or travel time. The hospital-label field uses limited language matching solely to help triage source review.

Location screening (`results/E3_geolocation_audit.csv`) · Inventory (`results/E3_inventory.csv`)

### E4. Injury reporting

[ILOSTAT](https://ilostat.ilo.org/databases/osh/) supplies all-sex, all-migration-status nonfatal occupational injury rates in 125 reporting areas across available years. Only 16 areas met the conservative comparison rule for 2019 and 2023, requiring one rate in each year and identical source and note codes. Six showed a higher recorded rate in 2023. Missing note codes can agree even when documentation is weak. These annual data cannot distinguish heat-related injuries or work–rest policy effects.

Coverage (`results/E4_injury_data.csv`) · Matched rates (`results/E4_same_source_nonfatal.csv`)

### F1 and F2. Climate model and population coverage

Within the [Google Cloud CMIP6 catalogue](https://storage.googleapis.com/cmip6/pangeo-cmip6.csv), only GFDL-ESM4 had daily near-surface air temperature in both historical and natural-only experiments with a common grid label. Fifteen models met the corresponding monthly criterion. The historical, SSP2-4.5 and SSP3-7.0 intersection included 30 daily and 38 monthly models. These counts apply to this catalogue snapshot. They are not counts of all CMIP6 holdings. Confirm time coverage, coordinate identity, calendars, ensemble membership and valid chunks before using each pair. A monthly series cannot recover daily extremes.

Model matches (`results/F1_F2_CMIP6_models.csv`) · Versioned source paths (`results/F1_F2_CMIP6_sources.csv`)

The [World Bank neonatal](https://data.worldbank.org/indicator/SH.DYN.NMRT) and [under-five](https://data.worldbank.org/indicator/SH.DYN.MORT) series both reported 2023 rates for 196 of 217 nonaggregate economies in the World Bank frame. Sixty-four exceeded both [SDG 3.2 thresholds](https://sdgs.un.org/goals/goal3) in 2023. For each reported rate above target, the required annual proportional decline equals one minus the seventh root of the target divided by the rate. Zero denotes that the 2023 value already met the target. Missing outcomes are excluded from this calculation. No climate effect or 2030 risk is inferred.

Economy-level inputs (`results/F2_F3_economies_2023.csv`) · Regional coverage (`results/F2_baseline.csv`) · Annual decline required (`results/F2_required_decline_2023_2030.csv`)

### F3 and F4. Financing context

Of the same 217 economies, 191 reported [domestic general government health expenditure per person](https://data.worldbank.org/indicator/SH.XPD.GHED.PC.CD) in 2023. The scenario table applies 0.1%, 0.5% and 1% to that spending in current US dollars to show financial scale. These shares are illustrative. No authority has committed them. Population-weighted averages use 2023 populations and the income categories returned by the country API at retrieval. Differences across economies do not measure income inequalities within a country.

Illustrative spending shares (`results/F3_financing_scenarios.csv`) · Income groups (`results/F4_public_finance_2023.csv`)

## Applying the estimators when approved inputs become available

Source `code/estimators.R`. Use the examples in `code/checks.R` for field names and types. The following functions require harmonised inputs and explicit review of eligibility, missingness, measurement and identification before use.

| Study | Function and target | Additional requirements |
|---|---|---|
| E1, E3, E4 | `initiation` returns the cross-fitted augmented inverse-probability estimate under control minus initiation per 100,000 residents or patients, or per 10,000 scheduled shifts. | Supply binary initiation, complete event counts, at-risk denominators, prespecified baseline covariates, time stamps and dependence groups. For E1 use only eligible decisions without active warnings and seven complete days. For E3 use complete linked 28-day follow-up of patients present before activation. E4 counts stopped shifts. Assess overlap and balance. Two-way sandwich intervals require sufficient clusters. Add a weather-block bootstrap, spillover analysis and formal missing-outcome model before inference. |
| E2 | `staggered` computes baseline-weighted changes against contemporaneously untreated jurisdictions with a pre-period placebo. | Supply independently verified first adoption year or 0 for never treated and rates standardised to the same heat distribution. The procedure assumes absorbing activation. Check anticipation, pre-trends, common support and clustering before pooling. |
| E3 | `travel` reports birth-weighted fractions beyond 30, 60 and 120 minutes, by quintile and disruption. | Supply independently verified service and routing data. Births without known travel times are counted separately. |
| F1 | `attribution` subtracts natural-only from all-forcing ensemble means of precomputed heat and cold deaths. | Supply nonoverlapping signed components from the C1 risk functions with a common population, baseline and adaptation. Keep models separate. |
| F2 | `decompose` allocates the change across climate, demography and adaptation using all eight factorial cells. `sdg` integrates neonatal and conditional subsequent death risk. | Supply annualised deaths, population, proportions outside support and joint uncertainty draws. Use equally weighted draws within each scenario. Climate fields alone cannot produce deaths. |
| F3 | `economic` discounts incremental cost and DALY streams, estimates two-strategy value of perfect information, net monetary benefit, cost-effectiveness probability, break-even DALYs and budget impact. | Supply lifetime paired draws including the ten-year programme and downstream costs. Year zero is the first programme year. The five-year budget covers years 0–4. Thresholds must match local currency and price year. No health opportunity cost is inferred from national spending. |
| F4 | `portfolio` enumerates up to 16 incremental options subject to budget and prerequisites, comparing unweighted net gains and equally distributed equivalent health. | Supply mutually consistent incremental costs, positive baseline health, gains and displaced health for each stratum. Spend is the option total repeated across groups. Represent diminishing returns with dependent increments. Interacting benefits and joint uncertainty require explicit additional modelling. |

The synthetic tests use known effects, missing follow-up, invalid decision timing, incomplete climate pairs and budget constraints. They test software behaviour. They cannot establish that the observational assumptions hold in real populations.
