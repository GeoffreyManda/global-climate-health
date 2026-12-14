# Population coverage, child growth and temperature-related mortality

[Download the tables](https://github.com/GeoffreyManda/global-climate-health/releases/tag/v1.0.0) · [Reproduction instructions](../DATA.md)

## Diet affordability

The [D3 research manuscript](D3_manuscript.md) compares annual food affordability and temperature in 150 reporting areas. Seven of 49 African areas and 34 of 38 European areas had a station meeting the continuity requirement. When both groups received gridded temperatures, the slope differed by 1.26 percentage points per degree between the areas excluded and retained (95% interval 0.28 to 2.24). Temperature in the following year also predicted the outcome. The evidence supports concern about geographical selection. It does not isolate a causal effect of heat on purchasing power.

## Growth and food insecurity

**B1.** Across eight [MAL-ED sites](https://pmc.ncbi.nlm.nih.gov/articles/PMC6024078/), 67,099 visits had a released and a recalculated length or height z score. No pair differed by more than 0.1 standard deviations. The [calculation](growth.R) used recorded sex, age in days, measured stature, measurement position and weight with the WHO anthro package. Agreement checks coding consistency. They cannot detect systematic error in the original measurement. The primary growth estimate retains the [seven sites in the cohort analysis](../cohorts/README.md).

Of 1,868 children at those sites, 1,486 had a valid measurement near 24 months and 908 measured children were free of stunting. Counting all 382 missing assessments as stunted or all as free of stunting gives limits of 48.6% and 69.1% for the proportion with a non-stunted assessment under those assumptions. These limits concern ascertainment at the visit. They cannot determine who survived to day 730. The site-specific bounds (`results/B1_bounds.csv`) show why an analysis confined to attendees needs an explicit target population.

We modelled attendance with logistic regression using site, sex, birthweight, a missing-birthweight indicator, month and year of birth, first-year hot days and precipitation. Missing birthweights took the cohort median for prediction. Inverse attendance weights changed the estimated difference per ten additional hot days from +0.0045 to −0.0057 z scores (95% interval −0.273 to 0.262). Capping weights at the 99th percentile gave −0.0056. We refitted the attendance model within each leave-one-site-out sample. The estimate assumes that conditioning on measured predictors accounts for selection. It cannot resolve absence due to death. Score comparisons (`results/B1_agreement.csv`) · Attendance models (`results/B1_weighted.csv`) · Wasting by age (`results/B1_wasting.csv`). Wasting is the proportion of eligible visits below −2 weight-for-length or height z scores after excluding scores outside −5 to 5. Children can contribute multiple visits.

**B1 and B3 across countries.** The annual linkage (`results/nutrition_panel.csv`) uses [joint malnutrition estimates](https://www.who.int/teams/nutrition-and-food-safety/monitoring-nutritional-status-and-food-safety-and-events/joint-child-malnutrition-estimates) and the [World Bank food insecurity series](https://data.worldbank.org/indicator/SN.ITK.MSFI.ZS). We used survey totals, averaged duplicate survey estimates within reporting area and year, and matched temperature in the previous calendar year. Each fitted observation carries equal weight. The area and calendar-year effects remove time-invariant geographical differences and common year shocks. Intervals use area-clustered standard errors.

| Outcome | Areas | Area-years | Difference in percentage points per 1°C (95% interval) |
|---|---:|---:|---:|
| Stunting | 150 | 1,115 | −0.22 (−1.06 to 0.63) |
| Wasting | 150 | 1,113 | 0.23 (−0.17 to 0.63) |
| Moderate or severe food insecurity | 157 | 1,280 | 0.27 (−0.36 to 0.89) |

Survey coverage varies over time. Agricultural seasons cross calendar years, and national food insecurity estimates can pool observations over time. The sensitivity analyses (`results/nutrition_models.csv`) use regional time effects, area trends, a three-year temperature average and a future exposure comparison. Interpret these as ecological associations separately from the household panels.

## Deaths associated with past warming

**F1.** We extracted the 732 location rows in Table S5 of [Vicedo-Cabrera et al.](https://doi.org/10.1038/s41558-021-01058-x) from the [archived manuscript](https://researchonline.lshtm.ac.uk/4660970/1/Vicedo-Cabrera_etal_2021-The%20burden_of_heat-related_mortality.pdf). The rounded location estimates sum to 9,699 annual warm-season deaths attributable to human-induced warming during 1991–2018. The publication gives 9,702 (95% interval 4,005 to 19,135). The three-death difference is compatible with rounding. We retained 20 negative location-level fraction estimates. The printed lower confidence limit was above zero in 132 locations. These counts describe the precision of the published estimates and do not classify cities as safe or unsafe.

The 43 reporting areas (`results/F1_attribution.csv`) include only the study locations. Removing the US locations reduces the sum to 8,551. We did not add confidence limits across locations because dependence between locations matters for the aggregate uncertainty. The underlying daily mortality series were not refitted.

## Future mortality and age inequalities

**F2 and F4.** We reanalysed the [archived projections](https://doi.org/10.5281/zenodo.14004322) from [Masselot et al.](https://doi.org/10.1038/s41591-024-03452-2) for 854 European cities, 30 countries, five adult age groups, three emissions pathways, four heat adaptation assumptions and 19 climate models. Each year label identifies the start of a five-year interval. The available periods end in 2099. We retained the released periods rather than interpolating into 2100.

The comparison subtracts projected temperature-related deaths under demographic change alone from deaths under both demographic and climate change. For 2095–2099 with no additional adaptation, SSP3-7.0 gave 148,560 additional heat deaths and 68,550 fewer cold deaths annually. The estimated net increase was 80,010 (empirical 95% interval 1,312 to 186,821). Under SSP2-4.5 it was 17,856 (−16,885 to 60,303). The net intervals come directly from the ensemble. Subtracting separate endpoint limits would ignore their dependence.

Under SSP3-7.0, all 19 climate models gave a positive net change without additional adaptation. With the source's 50% adaptation assumption, 17 did. In that scenario annual net deaths among adults aged 85 or older fell from 66,586 to 26,956, a modelled difference of 39,630. The corresponding change in the projected rate was 203.94 per 100,000. These assumptions describe reductions in heat risk. No particular programme has demonstrated these gains in this comparison. Age comparisons (`results/F4_age.csv`) · Model spread (`results/F2_spread.csv`) · Scenario decomposition (`results/F2_components.csv`)

### Reconciling national and European projections

For each of 204 combinations of period, pathway and adaptation, the 854 city estimates summed to the European point estimate within 0.001 deaths. In five of 6,120 country combinations the published all-age total differed from the sum of its five age groups. The largest absolute discrepancy was 248.43 annual deaths for Germany in 2060–2064 under SSP3-7.0 and 90% adaptation. Summing age-specific estimates instead reproduced all 204 European totals. The five discrepancies (`results/F2_age_check.csv`) are preserved alongside the original and reconstructed totals (`results/F2_reconstruction.csv`). Their cause cannot be established from the result tables. Use the released European intervals, since reconstructing a national interval requires the joint uncertainty draws.

## Reproduction

Run bash global/run.sh after the upstream cohort, mortality and maternal inputs have been created. The download manifest (`results/source_hashes.csv`) records the source files and checksums. The geographical weights (`results/area_weights.csv`) cover 237 reporting areas and sum to one within each. The [validation script](check.py) checks score agreement, sample sizes, station comparisons, historical coverage and consistency across geographical and age aggregations. The second implementation of the affordability models also omits individual areas, years and regions. All outputs are aggregates. The intermediate growth extract must stay in the local data directory.

## Intervention evidence

A ClinicalTrials.gov search (`results/trial_search.csv`) across the six intervention protocols identified 258 records representing 257 unique trial identifiers. We compared intervention terms in brief titles, summaries and intervention fields with outcome terms in primary and secondary measure names. The screen (`results/trial_trials.csv`) found no record matching both filters for its protocol. All queries and response digests (`results/trial_receipts.csv`) are retained. The screen does not cover every registry, unregistered implementation study, synonym or unpublished outcome.

| Protocol | Search records | Intervention terms present | Evidence needed to estimate the policy effect |
|---|---:|---:|---|
| B2 | 193 | 0 | Treatment-centre cooling assignment, discharge, deaths and relapse through day 180 |
| D2 | 26 | 0 | Forecast available at decision, calendar comparator, actual start and 180-day case counts with person-time |
| E1 | 4 | 3 | Eligible decisions including days without a warning, forecasts and linked daily deaths |
| E2 | 0 | 0 | Jurisdiction-level delivery dates, deferred comparators, mortality and concurrent changes |
| E3 | 12 | 7 | Commissioning dates, admissions already present and mortality through transfers and discharge |
| E4 | 23 | 12 | Scheduled shifts, policy assignment, weather and injuries through shift end |

For example, the [primary care messaging study](https://clinicaltrials.gov/study/NCT07024628) appears in two searches. It cannot supply jurisdiction-level warning decisions or cooling commissioning dates. The [occupational heat study](https://clinicaltrials.gov/study/NCT06543719) reports initial stay time, which cannot substitute for injury incidence. These data gaps also prevent estimation of intervention-specific DALYs, costs of displaced services and budget allocations in F3 and F4.
