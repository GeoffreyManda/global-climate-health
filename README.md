# Global climate and health

How do climate exposures, access to food and public health responses relate to health across populations? This repository brings together 24 empirical studies and six methods studies. Each project reports the population and time period its data cover. The study register (`results/study_by_area.csv`) distinguishes available evidence from the intended causal estimands.

**Research release 1.0.0** · [Protocols](PROTOCOLS.md) · [Data access and reproduction](DATA.md) · [Additional checks](interventions/sensitivity.md) · [Temperature bands](interventions/heat_bands.md)

[Download the aggregate tables](https://github.com/GeoffreyManda/global-climate-health/releases/download/v1.0.0/aggregate-results-v1.0.0.zip) or run `make results` in a fresh checkout. Then run `make check` to validate the published results without downloading any source records. Run `make smoke` to exercise all six simulation studies in a temporary directory. The manuscript and study reports are research drafts.

## Where to start

| Research question | Evidence and analysis |
|---|---|
| How does weather station coverage change estimates of diet affordability? | [Manuscript](global/D3_manuscript.md) · [Global comparisons](global/README.md) |
| What changes after a heat warning is escalated? | [French warning decisions](interventions/warnings.md) · [Intervention studies](interventions/README.md) |
| How sensitive are pregnancy and growth estimates to measurement and timing? | [Vital records](maternal_nutrition/README.md) · [Child cohorts](cohorts/README.md) |
| Where do mortality, infection and food price data support comparisons? | [Local studies](mortality_food/README.md) · Source coverage (`results/screened_sources.csv`) |
| How do policy timing, costs and delivery constraints affect interpretation? | [Adaptation](adaptation/README.md) · [Policy analysis](adaptation/empirical.md) |
| Which estimators recover known effects in simulations? | [Statistical designs](methods/design.md) · [Simulation code](methods/run.R) |

## Intervention comparisons

The [policy analyses](interventions/README.md) include a [French heat-warning study](interventions/warnings.md), a comparison of spraying dates and malaria incidence in Malawi, and a reanalysis of rest breaks and construction claims in Texas. The trial and hospital data also clarify which clinical outcomes can be measured. Only 57 of the 433 MANGO recoveries occurred late enough for the planned follow-up to reach day 180 from admission.

## Empirical findings and limits

The [diet affordability manuscript](global/D3_manuscript.md) compares 150 reporting areas. Requiring continuous weather records excluded 77 areas and changed the estimated association with temperature. The relationship weakened after accounting for area-specific trends. The [global analyses](global/README.md) also cover 67,099 paired growth scores, published historical mortality estimates from 732 locations and projections for 854 European cities.

The [cohort and household analyses](cohorts/README.md) found concurrent maternal overweight and child stunting in an estimated 9.03% of eligible pairs in Tanzania. Across eight MAL-ED sites, weather comparisons for food access and diarrhoea were imprecise. In São Paulo, small changes to reconstructed gestational dates reversed the direction of two associations. In Cook County, the reference season changed the direction of the estimated association with mortality.

The [policy reanalysis](adaptation/empirical.md) found that the released European country tables imply 2.02 fewer deaths per 100,000 annually under the fitted heat plans. The publication reports 1.8. The discrepancy matters for estimates of the amount a health system could reasonably spend on these plans.

The analyses below answer narrower questions than the global protocols. The population-wide effects of assigning heat protection, warnings, spraying or facility upgrades remain unidentified. Differences between weather histories do not measure those programme effects. The register keeps this distinction explicit.

The global screening frame includes 249 ISO reporting areas plus Kosovo as a separate World Bank reporting unit. A catalogue hit identifies a source to inspect. A blank outcome means unavailable or unresolved. The register keeps every study–area combination, including those without a usable record. It does not allocate global climate fields to individual countries or count each registry listing as a study population. The World Bank Channel Islands aggregate is excluded to avoid overlap with separate territories.

## Study decisions

### [Pregnancy, child survival and nutrition](maternal_nutrition/README.md)

| Study | Evidence available | What would permit the planned analysis |
|---|---|---|
| A1 | São Paulo mortality analysis (`maternal_nutrition/results/A1_calendar_cohort.csv`) counted 1,316 deaths among 372,213 reconstructed day-three survivors. | Verify person-level survival and residence from birth. |
| A2 | Competing risks (`maternal_nutrition/results/A2_competing.csv`) covered 310,871 registered singleton outcomes, including 29,719 preterm births. | Resolve gestational dating and losses before registration. |
| A3 | Joint model (`maternal_nutrition/results/A3_competing.csv`) linked 247,914 outcomes to heat and CAMS PM₂.₅. | Validate modelled pollution against monitors. The direction depended on dating. |
| A4 | Fetal mortality (`maternal_nutrition/results/A4_competing.csv`) included 1,333 deaths in 3,710,555 pregnancy-weeks. | Establish timing of death. A three-day change reversed the association. |
| B1 | Growth analysis (`cohorts/results/B1_flow.csv`) included 1,486 children at seven sites, with an eighth in sensitivity analysis. | WHO recalculation and attendance weighting (`global/results/B1_weighted.csv`) are complete. Survival to 24 months requires verified deaths. |
| B2 | Trial follow-up (`interventions/results/B2_status.csv`) reconciles 433 recoveries with nine recorded relapses. | Thermal protection was unassigned. Twelve weeks after recovery usually ended before day 180. |
| B3 | [Food insecurity](cohorts/README.md) affected 35.30% of 8,542 household visits. | Annual models (`global/results/nutrition_models.csv`) cover 157 areas. The agricultural estimand requires planting and harvest dates. |
| B4 | Tanzania survey (`cohorts/results/B4_states.csv`) provided 2,140 linked pairs from 31 regions. | Verify finer exposure locations, sample selection and full survey strata. |

### [Mortality, infections and food markets](mortality_food/README.md)

| Study | Evidence available | What would permit the planned analysis |
|---|---|---|
| C1 | Summer comparisons (`mortality_food/results/C1_summer.csv`) reversed both main contrasts in Cook County. | Establish joint seasonal support across independent settings. |
| C2 | EPA linkage (`mortality_food/results/C2_joint_support.csv`) provided 720 eligible days. | Requiring two monitors left inadequate support. |
| C3 | French records (`mortality_food/results/C3_older_counts.csv`) included 131,942 older resident deaths across three cities. | Individual diagnoses, admissions and population denominators are missing. |
| C4 | Excluding July 1995 (`mortality_food/results/C4_noJuly1995.csv`) reduced the seven-day estimate from 0.85 to 0.42 excess deaths per 100,000 per spell. | Independent event series are needed to assess stability. |
| D1 | [Eight sites](cohorts/README.md) contributed 46,256 full surveillance windows among 2,101 children. | Quantify date displacement and validate against representative surveys. |
| D2 | Malawi (`interventions/results/D2_timing.csv`) contributed 21 complete catchment-rounds and Uganda (`mortality_food/results/D2_positivity.csv`) contributed 90 paired months. | Forecast-triggered implementation cannot be distinguished from routine logistics. |
| D3 | Price models (`mortality_food/results/D3_local_prices.csv`) included 761 markets across 48 releases at 100 km. | [National affordability comparisons](global/D3_manuscript.md) cover 150 areas. Local production origins and household budgets are needed for the six-month effect. |
| D4 | Nigeria (`mortality_food/results/D4_gridded.csv`) included 123 wasting events among 1,064 children in 26 climate cells. | The slope changed sign when omitting one cell. Repeated mediator and outcome measurements are needed. |

### [Adaptation, attribution and economic decisions](adaptation/README.md)

| Study | Evidence available | What would permit the planned analysis |
|---|---|---|
| E1 | [France](interventions/warnings.md) contributed 1,384 eligible decisions over three summers. | Validate the forecast proxies against the information available to decision makers. |
| E2 | Country comparison (`interventions/results/E2_attribution.csv`) locates 68.4% of the discrepancy in Sweden. | The published table (`interventions/results/E2_publication.csv`) agrees with all 14 metadata estimates. The period files reproduce seven. |
| E3 | Hospital temperatures (`interventions/results/E3_hours.csv`) cover 58 rooms in four wards. | Cooling status is constant within each ward. Patient outcomes and commissioning dates are unavailable. |
| E4 | Dallas (`interventions/results/E4_comparisons.csv`) claims results change direction with the comparator county. | Link worksite location, shift exposure and compliance records. |
| F1 | GFDL-ESM4 climate inputs (`results/F1_F2_global_temperature.csv`) compare historical and natural-only simulations for 1995–2014 at monthly resolution and 2010–14 at daily resolution. | Published attribution estimates (`global/results/F1_attribution.csv`) cover 732 locations. A new attribution model needs matched local response functions. |
| F2 | Climate contrasts (`results/climate_contrasts.csv`) cover both 2031–50 and 2081–2100 under SSP2-4.5 and SSP3-7.0. Daily and monthly aggregations agreed to within 0.001°C over common years. | [European mortality projections](global/README.md) cover 19 climate models. The source ends in 2099. |
| F3 | Mozambique (`interventions/results/F3_tradeoffs.csv`) supplies measured campaign costs and published lifetime benefit projections. | Effects concern adding spraying. Scheduling and local public cash flows require separate data. |
| F4 | Geographic variation (`interventions/results/F4_geography.csv`) includes increases and decreases within 93 country codes. Village allocation (`interventions/results/F4_priority.csv`) compares 120 optimised selections with 24 observed scenarios. | The release contains 82 national estimates outside their local ranges. Verify aggregation and spending constraints. |

The area-day calculations (`adaptation/results/empirical/F1_F2_area_days.csv`) quantify climate exposure for F1 and F2. They contain no morbidity or mortality estimates.

## [Methods and validation](methods/design.md)

Each of the 19 core simulation scenarios ran 1,000 times. Effects below are properties of the simulated systems. The additional spatial comparisons use measured weather. None of the simulations establishes clinical efficacy.

| Project | Test and result |
|---|---|
| M1 (`results/M1_simulation.csv`) | The augmented estimator recovered the specified effect in the baseline scenario. Introducing post-decision information or a hidden shared exposure biased it. The deterministic design withholds the population effect. |
| M2 (`results/M2_simulation.csv`) | Paired climate, warning and heat-shift contrasts recovered separate analytical references. The contrast changes when warning uptake changes. |
| M3 (`results/M3_simulation.csv`) | Withholding ten trial centres in turn (`cohorts/results/M3_centres.csv`) gave a mean absolute error of 9.76 percentage points with covariate adjustment and 9.21 without it. Hiding an effect modifier biased transport even with augmentation. In a separate spatial test (`results/M3_spatial_holdout.csv`), withholding entire reporting areas raised mean absolute error in minimum temperature from 1.20°C to 3.49°C compared with randomly withholding locations. |
| M4 (`results/M4_simulation.csv`) | An independent Python check reproduced 17,714 eligible NOAA station series. Five-fold prediction used 8,689 minimum and 8,961 maximum temperature locations after combining co-located instruments. Distance-specific errors (`results/M4_distance.csv`) apply to annual summaries, not individual nights. |
| M5 (`results/M5_simulation.csv`) | A two-stage g-computation model recovered the joint reference in the baseline setting. Measurement error increased bias. |
| M6 (`results/M6_simulation.csv`) | Under the additive payoff, independent and coupled draws led to the same choice. A partial-delivery experiment (`results/M6_partial_delivery.csv`) showed how that conclusion changes when overspending reduces benefits. |

## Reproduce the work

After completing [input preparation](DATA.md), run **bash run.sh** from this directory. The six concurrent branches cover the four substantive workstreams, global source checks and simulation. The second phase runs the policy, intervention and global analyses concurrently. The integration step requires all branches to finish successfully. Inspect component-specific documentation for field definitions and rejection tests. The two extensions to the methods experiments are included in the script.

The tested environment uses R 4.5.3 with data.table, FNN, jsonlite, readxl, timeDate, mgcv, nnet, survey, lpSolve, haven, R.utils, sf, ncdf4, rnaturalearth, rnaturalearthdata, anthro and fixest, Python 3.13 with DuckDB, pdftotext, uv, curl, gzip, awk and shasum. The climate decoder declares its Python dependencies in the script. Existing data are reused. The core source manifest (`sources/manifest.csv`), survey inventory (`sources/dhs_manifest.csv`) and registry inventory (`sources/registry_manifest.csv`) contain retrieval addresses and hashes. The climate receipts retain source hashes and derived values. The market screen caches aggregate counts. Live portals may change releases. Keep the current source receipts when refreshing.

The [intervention screen](global/README.md#intervention-evidence) tested descriptions and outcome fields in 257 unique registry records. The broader trial search (`results/registry_candidates.csv`) includes broad matches by design. A study entry, a data sharing intention and access to individual records are distinct. The DHS file catalogue supplies metadata and aggregate benchmarks. No restricted application was submitted. Only aggregate outputs should be considered for circulation after licence, disclosure and scientific review. Local extracts contain individual vital records and must stay out of public releases.
