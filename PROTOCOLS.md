# Global climate change, human health and resilience

## Research implementation plan | 14 December 2026

**Programme question.** Which health losses could populations prevent by changing the timing, reach or design of climate adaptation, and how would the gains and costs be distributed?

The first decision is whether to invest in a particular intervention, improve the underlying evidence or collect missing observations. The programme links 24 empirical questions to six methodological studies. Several questions can share a cohort and a publication. Each retains its own population, contrast and interpretation.

**Scope.** Screen every country and territory, all sexes and every available historical year. Use the latest complete local release at each data freeze. Assess eligibility separately for each question and period. Preserve displaced populations, informal settlements and small island settings in the coverage assessment even when conventional national data omit them. Invite local analysts to interpret anomalies and lead analyses using their data. No collaboration, data permission or intervention rollout is assumed.

**Status.** These are proposed protocols for feasibility assessment. The catalogue links document candidate sources. No country has passed a record-level audit, and the programme has yet to establish power, novelty or causal identification for any study.

[Execution](#execution) · [Data](#data) · [Study design](#study-design) · [Pregnancy](#pregnancy) · [Nutrition](#nutrition) · [Mortality](#mortality) · [Infections and food](#infections-and-food) · [Adaptation](#adaptation) · [Attribution and economics](#attribution-and-economics) · [Methods](#methods) · [Validation](#validation)

## Execution

The timetable assumes parallel clinical, climate, statistical and economic teams. It gives elapsed time from commissioning. A single investigator should undertake the first three feasibility studies sequentially and defer expansion until there is capacity for independent checking.

| Period | Accountable lead | Work and evidence required to proceed |
|---|---|---|
| Weeks 1–2 | Principal investigator and information specialist | Assign leads, agree decision questions with affected communities, register competing interests and agree data custody, authorship, dissemination and compensation. Prepare a searchable evidence map covering every study. |
| Weeks 2–6 | Data lead and country investigators | Produce one row per country, source, release, period and study. Retrieve dictionaries and permissible extracts. Record denominators, missing dates, spatial precision, linkable variables, event counts, licence and restrictions. Retain exclusions and remedies. |
| Weeks 3–8 | Climate lead and epidemiologist | Test three contrasting designs in parallel. A2 tests gestational linkage, D3 tests observed market data, E1 tests policy identification. Select pilot locations on completeness and contrasting climates before examining effects. Replicate one published denominator per source. |
| Weeks 7–12 | Statistical lead with independent reviewer | Draw study-specific causal graphs, reconstruct time zero, simulate precision, test linkage and classify each question as estimable, repairable, descriptive only or requiring new data. Publish a coverage and feasibility assessment with unresolved issues. |
| Months 4–9 | Study leads | Register viable protocols and run first analyses. Open A1, B1, B3, C1 and D1 where data allow. In parallel request controlled records for A4, B2, C3 and E3. Record responses and alternative designs. |
| Months 10–18 | Regional teams | Expand eligible studies across regions. Run A3, B4, C2, C4, D2, D4 and E2–E4 once their prerequisites hold. Keep cohorts under common identifiers to avoid double counting. Conduct external replication in reserved regions and periods. |
| Months 19–30 | Climate attribution and health economics leads | Run F1–F4 only with independently checked exposure functions, intervention effects and costing inputs. Return country estimates for local review. Publish reusable methods, coverage gaps and reproducible outputs, including null findings. |

**First funding decision.** Cost each approved study from staff days at institutional rates, access fees, secure computing, storage, translation, local partner time and independent replication. Price three portfolios separately — open data alone, open plus licensed data, and prospective collection. A site cannot enter the prospective budget without a local investigator, expected event counts, a data path and a cost quotation.

**Evidence map.** Search MEDLINE, Embase, Global Index Medicus, Web of Science, EconLit, RePEc, trial registries, preprint servers, national statistics portals and local-language policy sources from inception. Combine hazard, outcome and design terms, without a country filter. For E1, for example, combine heatwave or extreme heat with alert, advisory or warning and mortality, admission or emergency attendance. Search neighbouring terms and citations separately. Save exact syntax, platform, date, counts, deduplication decisions and inaccessible sources. Two reviewers reconcile the eligible studies, overlapping populations and previous estimands. Update at protocol freeze and submission. A new country alone warrants a separate analysis only if it tests an important question about applicability or equity.

## Data

For each source distinguish unrestricted download, registration, project approval, secure analysis and unavailable data. Keep raw files immutable where licences permit. Record release, URL, retrieval date, checksum, revision history, coverage, sampling design, measurement units, suppression rules and permitted outputs. When data cannot travel, send the same tested analysis code to local custodians and pool approved summaries with covariance matrices.

| Resource | First retrieval and decision |
|---|---|
| [ERA5](https://cds.climate.copernicus.eu/datasets/reanalysis-era5-single-levels?tab=overview), [ERA5-Land](https://cds.climate.copernicus.eu/datasets/reanalysis-era5-land), [NOAA stations](https://www.ncei.noaa.gov/products/land-based-station/global-historical-climatology-network-daily) | Retrieve hourly temperature and dew point, time conventions, elevation and quality flags. Validate local extremes against stations. Identify station inputs shared with reanalysis before calling a comparison independent. |
| [CHIRPS](https://www.chc.ucsb.edu/data/chirps), [CAMS](https://ads.atmosphere.copernicus.eu/datasets/cams-global-reanalysis-eac4?tab=overview), [NASA Earthdata](https://www.earthdata.nasa.gov/) | Extract precipitation, particulate matter, fires and vegetation where relevant. Check geographic coverage, surface level, native resolution, units and model changes. Never assign zero to unavailable observations. |
| [Climaterna](https://doi.org/10.25824/redu/ZE4IJM), [Mexico death registrations](https://www.datos.gob.mx/dataset/registro_defunciones), [French daily deaths](https://www.insee.fr/fr/statistiques/7764286), [US vital statistics](https://www.cdc.gov/nchs/nvss/nvss-restricted-data.htm) | Inspect event versus registration date, residence versus occurrence, pregnancy dating, linkage identifiers, geography changes and restricted fields. Test each candidate before requesting confidential data. These are starting points for a worldwide civil registration inventory. |
| [DHS](https://dhsprogram.com/), [MICS](https://mics.unicef.org/), [INDEPTH](https://indepth-ishare.org/index.php/datasets-released), [WHO child growth standards](https://www.who.int/tools/child-growth-standards) | Check complete and imputed dates, child survival, recall windows, household membership, anthropometry, survey weights, strata and clusters. Request geodata separately where required. Apply each release’s [displacement procedure](https://dhsprogram.com/pubs/pdf/SAR7/SAR7.pdf). |
| [WHO mortality](https://www.who.int/data/data-collection-tools/who-mortality-database/), [short-term mortality](https://www.mortality.org/Data/STMF), [Eurostat](https://ec.europa.eu/eurostat/cache/metadata/en/demomwk_esms.htm), [UN IGME](https://childmortality.org/) | Reconcile age, sex, ICD revision, occurrence date and registration completeness. Weekly series support weekly models. Annual and modelled rates support benchmarking and burden scenarios. Neither reconstructs a daily outcome. |
| [LSMS](https://www.worldbank.org/en/programs/lsms), [household phone surveys](https://microdata.worldbank.org/catalog/hfps?view=v), [WFP](https://data.humdata.org/visualization/wfp-food-price/), [Food Prices for Nutrition](https://datacatalog.worldbank.org/search/dataset/0061222/food-prices-for-nutrition-fpn) | Check stable household IDs, repeat visits, dietary recall, market coordinates, product quality and edible units. Separate observed prices from [machine-learning estimates](https://datacatalog.worldbank.org/search/dataset/0060166/monthly-food-price-estimates-by-product-and-market). |
| [Malaria Atlas Project](https://data.malariaatlas.org/about), [ClinicalTrials.gov](https://clinicaltrials.gov/), [ILOSTAT](https://ilostat.ilo.org/databases/osh/), [WHO facilities](https://www.who.int/data/GIS/GHFD) | Seek original test, programme, nutrition trial, worker and facility records. Registries locate custodians. Maps of predicted prevalence, national injury totals and facility coordinates cannot establish individual treatment receipt or clinical follow-up. |
| [TIGGE forecasts](https://www.ecmwf.int/en/research/projects/tigge), [warning archives](https://mesonet.agron.iastate.edu/nws/), [heat action plan registry](https://sparklabnyc.github.io/heat_health_action_plan_registry/) | Obtain issue, dissemination, cancellation and valid times, geographic boundaries, operational forecasts, threshold versions and policy start dates. Corroborate implementation using decrees, budgets, staffing records and public notices. A global model run may differ from the forecast an official saw. |
| [DAMIP natural-forcing experiments](https://catalogue.ceda.ac.uk/uuid/332c526c76874cd7946fab1e2548902c/), [ISIMIP](https://www.isimip.org/gettingstarted/isimip3b-bias-adjustment/), [WorldPop](https://hub.worldpop.org/project/list), [UN population projections](https://population.un.org/wpp/) | Match ensemble, experiment, calendar, geography, age, base year and population scenario. Retain model genealogy. Check projected totals against national series and document how spatial populations were allocated. |

## Study design

**Unit of inference.** Define the individual, household, market, facility or jurisdiction at risk. Count people and events separately from repeated observations. Report a country-specific estimate first. For a pooled risk difference, standardise both strategies to the same eligible population and weight by people at risk. For a pooled rate, add expected events and divide by corresponding person-time. Report country-equal estimates separately. Present direct estimates, transported estimates and places without estimates on separate maps.

**Trial protocol.** For each intervention below, set the hypothetical randomisation at the stated decision time, among eligible units, to one of the specified actions. Record actual assignment, delivery, adherence and follow-up separately. In the primary initiation contrast allow subsequent changes in care after the initial decision. Estimate adherence to a sustained strategy separately if longitudinal predictors of deviations exist. Map each protocol component to a named data field and document departures before fitting a model. Use the [TARGET statement](https://www.bmj.com/content/390/bmj-2025-087179) and adapt [ICH E9(R1)](https://www.ema.europa.eu/en/scientific-guidelines/ich-e9-statistical-principles-clinical-trials) to specify how events after baseline affect each question.

**Identification.** Draw a temporal graph for each estimand. Identify common causes of treatment and outcome, mediators, colliders, measurement processes and selection into the sample. Specify whether neighbouring treatment or migration changes exposure. Estimate an initiation effect with standardisation or augmented inverse probability weighting only where exchangeability, consistency and overlap are defensible. Use longitudinal g-computation or marginal structural models if time-varying confounders respond to earlier treatment. Clone, censor on deviation and weight only when a unit initially satisfies multiple strategies. Preserve original-unit clustering. If assignment follows an inviolable threshold, restrict inference to a credible local discontinuity or forgo the treatment contrast.

**Exposure protocol.** Reconstruct local civil time, daylight saving, leap days and cross-midnight windows. Assign completed exposure intervals before the event. Use a fixed 1991–2020 local climatology for descriptive percentiles where coverage permits. For prospective decisions use only information then available. Retain physical units. Define a hot day as above the local 95th percentile of daily maximum and a warm night as above the 95th percentile of the 18:00–05:59 minimum unless specified otherwise. Use continuous exposure curves for estimation. Compare calendar-month thresholds, 90th and 99th percentiles, apparent temperature and alternative night windows. A percentile has no clinical meaning by itself.

**Spatial linkage.** Prefer residential histories. Flag hospital-only locations, migration and changing boundaries. Aggregate gridded fields using population or cropland weights appropriate to the mechanism. For displaced clusters repeatedly sample plausible locations under the documented displacement rules, propagate uncertainty and compare with administrative-area averages. Never reverse-engineer household locations.

**Interpretation.** Define a hypothetical change to weather using a feasible shift of the observed distribution, retaining joint support with other weather variables. A comparison between hot and moderate days estimates an exposure association unless its causal assumptions hold. No estimate of ambient heat alone measures the effectiveness of cooling, warnings or improved access to care.

## Pregnancy

### A1. Heat and neonatal survival

**Question.** Among all live births with linked follow-up, what difference in deaths per 100,000 births through day 27 would follow a 1°C reduction in overnight minima above the local 95th percentile, bounded below by that threshold, compared with observed conditions? Apply the shift only on supported combinations of temperature and humidity. Birth is time zero. Use clock times for same-day exposure. If only dates exist, analyse completed prior intervals among survivors to the next day and label the changed target.

**Analysis.** Link civil registrations, demographic surveillance and eligible birth histories. Fit daily pooled logistic hazards with age in days, seasonal and long-term trends, location, maternal factors, multiplicity and pre-exposure clinical risk. Simulate survival under each history and standardise. Separate days 0–6 and 7–27. Death is the event. Follow transfers and weight losses where justified. Check heaping at seven days, alternative residence assignments, unsupported shifts, modelled versus observed deaths and selection into a recorded live birth. Compare with [existing 29-country research](https://doi.org/10.1038/s41467-024-49890-x).

### A2. Timing of heat exposure and preterm delivery

**Question.** Among pregnancies ongoing at 22 completed weeks, estimate the risk difference per 1,000 pregnancies for live delivery before 37 weeks under a supported reduction in heat during weeks 22–27, 28–31 or 32–36 versus observed heat. Freeze one primary window before analysis. Begin with Climaterna and parallel registry searches. Require reliable gestational dating, fetal deaths and complete ascertainment of the conception cohorts.

**Analysis.** Construct gestational-week risk sets. Estimate cause-specific discrete hazards for live delivery and fetal death and integrate their cumulative incidence. Do not assign future exposure to delivered pregnancies. Separate spontaneous and medically indicated deliveries where recorded. Compare early ultrasound and menstrual dating, shift gestation by one week, trim calendar boundaries and test for heaping. With live births only, report a conditional live-birth association and quantify selection bias. A first-trimester study needs its own earlier recruitment frame.

### A3. Heat and particulate pollution during pregnancy

**Question.** At 28 weeks among ongoing pregnancies, estimate the joint difference in live preterm delivery risk through 36 weeks and six days under four trajectories. Compare observed conditions, the A1 heat reduction, a supported 10% reduction in daily PM₂.₅ and both changes. Estimate additive interaction as the joint risk minus each single-change risk plus observed risk.

**Analysis.** Link pregnancy records with ERA5 and CAMS. Use sequential g-computation with joint exposure histories, wildfire, season, humidity, baseline maternal factors and area deprivation. Model fetal loss explicitly. Distinguish shared causes from pollution on a pathway from heat. Validate PM₂.₅ against monitors, restrict to joint support and repeat excluding wildfire episodes. Estimates outside supported combinations remain unidentified.

### A4. Acute heat and stillbirth

**Question.** For pregnancies ongoing at each completed week from 28 through 41, compare seven-day stillbirth incidence per 10,000 pregnancies under reduced versus observed overnight heat. Live delivery is a competing event. Restrict primary inference to settings with consistent fetal-death definitions and timing.

**Analysis.** Pool sequential weekly cohorts with repeated-pregnancy clustering and standardise cumulative incidence by gestational week. Use the last documented fetal viability and death recognition to bound the event interval. Compare plausible death times, antepartum versus intrapartum deaths, registration thresholds and exclusion of uncertain dates. A delivery date alone supports a delivery-based analysis with explicit timing uncertainty.

## Nutrition

### B1. Growth faltering after prenatal and early-life heat

**Question.** In birth cohorts compare mean length-for-age z score at 24 months, allowing a one-month visit window, across supported first-year heat histories. Report mortality through 24 months and the probability of being alive without stunting alongside survivor means. Analyse wasting separately in children aged 6–59 months.

**Analysis.** Recalculate scores using WHO standards. Fit age splines and longitudinal growth models with child and site effects, then standardise by birth cohort. Address informative visit attendance. In DHS and MICS estimate survey-weighted prevalence associations by age and exposure window. A cross-section cannot establish within-child growth velocity. Reconcile published distributions, assess age heaping and examine selection from death and migration. Compare birth-season adjustment, GPS uncertainty and food-price pathways.

### B2. Thermal protection during treatment for severe wasting

**Trial.** At outpatient treatment initiation, assign eligible facilities to offer a locally specified shaded waiting area, cooler appointment hours and heat-day follow-up, or usual services. Include children aged 6–59 months who meet harmonised eligibility. Estimate the 180-day difference in the probability of being alive, having recovered by day 120 and remaining free of relapse through day 180. Define recovery, oedema resolution, repeated measurements and relapse consistently before pooling trials.

**Analysis.** Seek nutrition programme records, individual trial data and verified implementation dates. Model transitions among treatment, recovery, relapse and death. Follow hospital referrals, treat death as failure for the composite and investigate unobserved outcomes after default. Compare recovery definitions, visit intervals, dropout bounds and facility spillovers. Without actual package records, analyse ambient heat and recovery separately. A prospective cluster trial would then be needed for efficacy.

### B3. Climate shocks and household food insecurity

**Question.** Among households observed before planting, estimate the difference in moderate or severe food insecurity in the first 90 days after harvest between locally extreme and typical growing-season heat. Use comparable validated scales. Measure changes in dietary diversity separately.

**Analysis.** Link LSMS and eligible repeated household surveys to local crop calendars, rainfall and heat. Estimate a panel model with household and season-by-year effects where within-household variation supports it. Use survey and attrition weights, cluster by weather exposure area and test spatial correlation. Check household splits, changing questions, pre-shock outcomes, rainfall interactions and alternative harvest dates. Compare survey-specific estimates when scales cannot be equated.

### B4. The double burden of malnutrition

**Question.** For co-resident non-pregnant mothers aged 20–49 and children aged 6–59 months, estimate the standardised prevalence difference in maternal overweight and concurrent child stunting across high versus typical preceding 12-month heat exposure. Define overweight as BMI ≥25 kg/m² and stunting as height-for-age below −2 standard deviations. Use one eligible dyad per child with household clustering.

**Analysis.** Model the four joint nutritional states using survey-weighted multinomial regression and report marginal probabilities. Estimate the excess joint prevalence over the product of the two marginal prevalences. Examine lactation, time since delivery, sibling weighting, alternative adiposity thresholds and child wasting. Report cross-sectional associations. Extend to adult life-course trajectories only with repeated individual observations.

## Mortality

### C1. Daytime heat, overnight warmth and mortality

**Question.** Among residents of eligible areas, compare cumulative deaths per 100,000 over days 0–7 following locally hot days with and without warm nights, relative to moderate day–night pairs. Begin follow-up after the night ends. Use the next complete calendar day when death times are unavailable.

**Analysis.** Fit location-specific overdispersed Poisson time series with population offsets, day of week, holidays, season and long-term trend. Use a distributed lag nonlinear model with exposure knots fixed from the local distribution and lag knots spaced on the log scale. Check residual autocorrelation, overdispersion, day–night collinearity and sparse combinations. Pool coefficients with multivariate random effects. Compare monthly case-crossover strata, longer lags, station temperatures and alternative seasonal smoothness. Weekly records form a separate study.

**Adaptation over time.** Refit the same temperature contrasts across successive non-overlapping ten-year periods where data permit. Standardise to a common age distribution, weather distribution and geographic footprint. Estimate change in heat-associated excess deaths at the same physical temperatures. Check evolving registration, migration, cause coding and access to care. Attribute change to a specific adaptation policy only through an eligible policy comparison.

### C2. Compound heat, air pollution and cardiovascular deaths

**Question.** Estimate seven-day cardiovascular mortality rate differences for high heat and high PM₂.₅ jointly and separately, relative to locally moderate exposure. Calculate additive excess deaths per 100,000. Use harmonised ICD-10 I00–I99 codes and validated revision mappings.

**Analysis.** Extend C1 with a penalised interaction surface limited to observed support. Define the high and moderate contrasts at the local 95th and 50th percentiles respectively. Evaluate monitor error, smoke events, ozone, coding changes and competing causes. Validate against all-cause totals. When heat changes pollution, distinguish a joint intervention from a total effect of heat.

### C3. Older adults and multimorbidity

**Question.** At the start of each warm season, classify adults aged 65 or older using a preceding 12-month diagnostic history. Compare the 30-day absolute difference in first emergency admission after extreme versus moderate heat across zero, one and at least two chronic conditions. Analyse 30-day mortality separately.

**Analysis.** Use linked administrative cohorts with stable enrolment and residential coverage. Construct daily eligible cohorts. Estimate admission cumulative incidence with death as a competing event, allowing repeated eligibility and clustering by individual and area. Test diagnostic look-back length, frailty, care-home residence, healthy-survivor selection and disenrolment. Aggregate age counts cannot identify multimorbidity.

### C4. Mortality displacement

**Question.** For all eligible populations, estimate cumulative excess deaths at 7, 28 and 90 days following a hot spell versus the same modelled period with the spell replaced by locally typical temperatures. Define a spell as at least three consecutive hot days. Use onset as the exposure index and treat overlapping spells jointly in the time series.

**Analysis.** Extend C1 to 90 days, reporting positive and negative lag contributions and their covariance. Test 60- and 120-day horizons, winter epidemics, pandemic years and alternative seasonal adjustment. Simulate series with known short-term displacement to detect artefacts from flexible trends. A later mortality deficit cannot reveal how long an individual would otherwise have lived. Estimate life-years only under separate survival assumptions.

## Infections and food

### D1. Heat, rainfall and childhood diarrhoea

**Question.** Among surveyed children aged 0–59 months, estimate the standardised difference in caregiver-reported diarrhoea prevalence during the preceding 14 days after high versus typical heat in days 15–28 before interview. Test modification by baseline water and sanitation access.

**Analysis.** Combine eligible DHS and MICS surveys with ERA5 and CHIRPS. Use survey-weighted regression and marginal standardisation within survey. Account for age, locality, interview season, household conditions and rainfall. Compare alternate preceding windows, survey timing, recall definitions, displacement and seasonally incomplete fieldwork. Where onset dates exist, analyse incidence separately. Avoid exposure windows that follow symptom onset.

### D2. Climate-informed malaria prevention

**Trial.** At each eligible district’s scheduled pre-season decision, compare initiation of indoor residual spraying within 30 days of a predefined climate-risk signal with initiation on the usual calendar. Both strategies must be permitted locally. Follow residents for 180 days from the decision. Estimate confirmed cases per 1,000 person-years and absolute cases prevented.

**Analysis.** Require dated decisions, coverage, diagnostic volumes, supply and staffing, previous transmission, contemporaneous forecasts, insecticide resistance and concurrent net campaigns. Use sequential trials with cloning for overlapping grace periods, censor deviations and weight by adherence probabilities. Compare test positivity, surveillance completeness, geographic buffers and delayed effects. If only modelled risk maps exist, evaluate prediction accuracy and leave intervention effectiveness open.

### D3. Climate shocks and nutritious food affordability

**Question.** Estimate the six-month change in the real local cost of a nutritionally adequate basket after a production-region growing season above the local 95th percentile of heat exposure, relative to typical seasons. Separately estimate the share of households unable to afford the basket where comparable disposable resources are measured.

**Analysis.** Link observed market prices to crop origins using pre-shock supply shares. Harmonise currency, edible portion, quality, pack size and nutrient composition. Cost the least expensive basket meeting a fixed set of dietary constraints. Fit local projections by horizon with market and calendar effects. Cluster by source region and market. Test pre-trends, alternative supply weights, conflict, transport disruption, missing products, basket substitution and inflation indices. If origin is unknown, estimate local market exposure separately. Benchmark annual values against Food Prices for Nutrition.

### D4. Agricultural shocks, diets and child health

**Question.** Among farming households enrolled before planting with children aged 6–35 months, estimate the difference in child wasting six months after harvest under observed versus reduced crop-season heat. Assess the component associated with shifting post-harvest diet toward the distribution observed after typical seasons.

**Analysis.** Require ordered measurements of shocks, income, prices, diet, illness and anthropometry. Estimate interventional indirect effects with longitudinal g-computation, explicitly modelling shock-induced changes in income that affect diet and growth. Follow death separately and present a death-or-wasting composite. Test unmeasured mediator–outcome confounding, diet recall error, changes in crops and migration. With concurrent diet and growth measurements retain the total association only.

## Adaptation

### E1. Heat warnings and short-term mortality

**Trial.** At a scheduled decision when no warning is active and both choices are plausible, assign each jurisdiction to issue a defined public heat warning immediately or withhold it at that decision. Include the same escalation opportunities thereafter. Estimate seven-day all-cause deaths prevented per 100,000 residents. Where outcomes are daily, restrict to decisions preceding the first outcome day and use seven complete days. Assess admissions and 28-day mortality separately.

**Analysis.** Reconstruct the information available before each decision, including forecasts, earlier warnings, local rules, baseline services, recent health events and calendar effects. Compare eligible days within jurisdiction and season using augmented weighting. Resample jurisdictions and contiguous weather episodes. Check forecast balance, residual serial dependence, spillovers, alert fatigue and placebo outcomes before issuance. Validate warning timestamps against bulletins. If a discontinuous assignment rule exists, test manipulation, continuity and alternative bandwidths. A threshold estimate applies locally. Compare with [earlier US evidence](https://pubmed.ncbi.nlm.nih.gov/34461376/).

### E2. Implementation of heat action plans

**Trial.** At each pre-season date compare eligible jurisdictions activating a specified package of warnings, outreach and service coordination with comparable jurisdictions deferring activation for at least that season. Estimate the first-season difference in mortality per 100,000, standardised to a common heat distribution. Follow the first three seasons separately.

**Analysis.** Verify component-level delivery dates, budgets and prior programmes. Estimate cohort-by-time effects against eligible untreated or not-yet-treated jurisdictions, excluding already treated controls. Check parallel trends, anticipation, adaptation after major disasters, air-conditioning trends and overlapping policy changes. Use synthetic controls for isolated adoption with adequate donors. Test false adoption dates and omit adjacent jurisdictions. A plan publication without delivery evidence supports a policy inventory only. Reconcile results with [European plan evaluations](https://doi.org/10.1088/1748-9326/ae2775).

### E3. Cooling infrastructure and inpatient outcomes

**Trial.** At the scheduled commissioning decision, compare facilities activating a specified cooling upgrade before the hot season with facilities on a documented deferred schedule. The primary cohort comprises patients present immediately before activation or the matched comparison date. Estimate 28-day all-cause mortality including deaths after transfer or discharge where linkage permits. A secondary catchment analysis includes later admissions and changes in referral.

**Analysis.** Obtain engineering logs, power availability, indoor temperature series, occupancy, baseline case mix and linked outcomes. Compare phased rollouts using eligible contemporaneous controls and pre-intervention trajectories. Examine patient selection, power failures, staffing changes and concurrent renovations. With inpatient records alone, estimate hospital deaths with discharge and transfer as competing exits. In neonatal units monitor cold exposure alongside overheating. Without a rollout, propose a prospective phased evaluation subject to local safety and ethics review.

**Access and equity.** For each populated grid cell estimate travel time over a dated road network to the nearest verified maternity or neonatal service. Intersect heat exposure with births, area deprivation and access under normal and disrupted transport conditions. Report the fraction of births more than 60 minutes from a service during extreme heat, the absolute poorest–richest gap and changes at 30 and 120 minutes. Validate travel times against independent routes and facility function against service audits. Missing service information remains unknown. Compare population-weighted results separately where birth surfaces are unavailable.

### E4. Work–rest policies and occupational injury

**Trial.** At shift start among adult workers aged 18 or older on eligible hot shifts, compare implementation of a specified local heat-triggered rest, water and shade policy with prevailing compliant practice. Compare injury risk per 10,000 scheduled shifts through shift end and illness within 24 hours. Evaluate paid hours and earnings separately.

**Analysis.** Obtain rosters, forecast and on-site heat, workload, acclimatisation, break records and injury surveillance. Estimate assignment effects at worksite level and adherence effects using time-varying weights. Include stopped shifts in the primary denominator. Check underreporting, heat-related absence, task reassignment, informal employment and interference between crews. Compare payroll with time logs. Where legal thresholds leave no treatment overlap, study changes at implementation or a credible discontinuity.

## Attribution and economics

### F1. Health burden attributable to anthropogenic warming

**Contrast.** Estimate annual deaths under historical all-forcing versus natural-only climate distributions over common years, holding population, baseline rates and adaptation fixed. Begin with all-cause mortality from C1. Report results by age, location and period. Neonatal deaths are a subset of all deaths.

**Analysis.** Pair historical and natural-forcing experiments by model and period. Compare ensemble expectations rather than matching individual storms. Apply a common calibration preserving the forced signal and lagged response functions to both worlds. Propagate uncertainty in exposure response, baseline mortality and internal variability. Test held-out climatology, model-family weighting, baseline period, alternative corrections and support restrictions. Quantify heat and cold separately before computing net burden.

### F2. Future mortality, adaptation and demographic change

**Contrast.** For 2031–2050 and 2081–2100 compare annual deaths per 100,000 and counts under SSP2-4.5 and SSP3-7.0 against 1995–2014. Cross climate trajectories with fixed versus changing demographics and no additional versus evidence-supported adaptation. Separate climate, demographic and adaptation contributions with a factorial decomposition.

**Analysis.** Use compatible ISIMIP or CMIP6 ensembles and population scenarios. Hindcast a reserved historical period and check daily extremes, spell duration, age counts and mortality calibration. Flag future population-time outside historical exposure support. Compare capped, linear-tail and externally justified response shapes. Keep scenario spread separate from statistical intervals. Avoid assigning probabilities to scenarios without an explicit decision model.

**Child survival targets.** For settings with supported neonatal and under-five estimates, calculate the probability of exceeding the [SDG 3.2 mortality targets](https://sdgs.un.org/goals/goal3) in 2030 under each climate and adaptation scenario. Use age-specific survival to avoid adding neonatal deaths twice. Compare within-country and between-country gaps against a common baseline, propagate birth projections and report where maternal outcomes lack suitable denominators.

### F3. Cost-effectiveness of adaptation

**Decision.** For each feasible intervention in D2 and E1–E4 compare expansion versus current practice in the eligible population over ten programme years with lifetime follow-up of consequential health effects. Estimate incremental public-sector costs, DALYs averted, net monetary benefit and five-year budget impact. Add societal costs in a separate perspective.

**Analysis.** Build a cohort model first and use microsimulation for history-dependent risks. Estimate equipment, maintenance, energy, training, outreach and care costs from country-specific inputs. Declare currency, price year, exchange and discount conventions. Use local guidance and compare 0%, 3% and 5% discounting. Calibrate baseline hazards, validate against held-out service use and test zero-effect and full-coverage limits. Propagate correlated costs and effects. Where effectiveness is unknown, estimate break-even effects and value of information. Do not rank such programmes as proven investments.

### F4. Equity and allocation under constrained budgets

**Decision.** For a fixed local budget compare current allocation, maximisation of total net health and maximisation of equity-weighted health. Report gains and displaced health by baseline income, age, sex, geography and vulnerability. Estimate changes in absolute inequality and equally distributed equivalent health over the F3 horizon.

**Analysis.** Fit a constrained allocation model using F3 draws, delivery limits, shared costs and diminishing returns. Estimate who bears opportunity costs. Verify the budget and reproduce small examples by enumeration. Vary inequality aversion, uptake gradients, opportunity-cost distribution, interactions between interventions and uncertainty about effectiveness. Present the efficiency–equity frontier for deliberation. Treat ethical weights as choices for decision makers.

## Methods

These six projects share an evaluation design. Specify the scientific failure, competing published methods, a known-truth simulation and a held-out application. Compare bias, root mean squared error, interval coverage, decision error, computation time and failures. Publish a distinct methods paper only where the contribution improves on existing work or establishes a useful limit.

| Study | Proposed contribution and benchmark | Validation and stress test |
|---|---|---|
| M1. Environmental target trials | Compare sequential initiation trials, dynamic strategies and threshold designs for E1 and D2. Simulate decisions driven by forecasts, prior policy and evolving risk. | Introduce deterministic thresholds, delayed warnings, leakage of observed weather and spillovers. Compare estimates only for common targets. Verify that unsupported effects are flagged. |
| M2. Climate estimands | Formalise how a temperature shift, a warning policy and natural-forcing attribution differ. Derive when substitution between them is defensible. | Use one structural model with known counterfactuals for A1, E1 and F1. Vary adherence and exposure pathways. Construct examples in which estimates differ in sign. |
| M3. Transport across populations | Compare multilevel prediction, inverse odds of sampling and doubly robust transport for C1 and F1. Define the recipient population and measured effect modifiers. | Hide complete countries and climate zones, then compare predictions with their direct estimates. Remove key modifiers and report overlap failure and partial-identification bounds. |
| M4. Exposure measurement | Compare point extraction, area averaging, repeated geolocation draws and measurement-error correction in A1, B1 and D1. | Displace known public station locations using survey-like rules. Add migration, topography and urban gradients separately. Evaluate temperature error, threshold misclassification and health-effect bias. |
| M5. Compound exposures | Compare joint stochastic interventions, interaction surfaces and distributed lag models in A3 and C2. | Vary correlation, lag structure, exposure-induced confounding and measurement error. Compare supported and unsupported joint shifts against simulated truth. |
| M6. Economic uncertainty | Compare independent parameter draws, joint uncertainty models and robust allocation under climate uncertainty in F3–F4. | Benchmark against exact small decisions. Measure regret, probability of budget overshoot, subgroup losses and value of resolving specific uncertainties. Repeat under alternative climate and equity assumptions. |

## Validation

### Precision and feasibility

Before estimating effects, ask each decision partner to define the smallest important absolute change and acceptable interval width. Estimate baseline risks, eligible clusters, adoption dates, intraclass correlation, serial dependence, expected exposure overlap and data loss using outcome-blinded summaries where feasible. For rare outcomes simulate observed calendar and geographic structures. The number of independent policy decisions often determines precision more than the population count.

Use at least 1,000 simulated datasets per core scenario and increase until Monte Carlo uncertainty is acceptable. For example, 2,000 replicates at nominal 95% coverage give a Monte Carlo standard error of approximately 0.49 percentage points. For intervention planning, propose 90% power at a two-sided 5% level for the agreed minimum effect. For estimation, prioritise interval width. Report the detectable difference under fixed data and the extra sites or years required. Retain imprecise studies as such, without interpreting a wide interval as evidence of no effect.

### Data and model checks

| Check | Evidence to retain and response to failure |
|---|---|
| Counts and dates | Reconstruct the cohort independently from raw data. Reconcile source totals, duplicate births, repeated episodes, person-time, losses and boundary dates. Resolve discrepancies before modelling. |
| Missing information | Separate structural absence, suppression, delayed reporting and measured zero. Use design-aware multilevel imputation where defensible. Compare complete cases, observation weights and departures from missing at random. Bound unlinked deaths. |
| Confounding and support | Plot treatment probabilities, covariate balance, effective sample size, influential clusters and weights. Investigate residual imbalance. Compare untruncated weights with 1st/99th and 5th/95th percentile truncation. Name any population changed by trimming. |
| Falsification | Prespecify placebo policy dates, pre-exposure outcomes or negative controls with a defensible causal rationale. Future weather can correlate with earlier weather. Test that dependence before treating it as a control. |
| Generalisation | Hold out contiguous years and whole regions before model selection. Measure calibration, prediction error, absolute risk error and subgroup performance. Compare transported results with withheld direct estimates. Prediction accuracy alone cannot establish exchangeability. |
| Inference | Retain survey weights, strata and primary sampling units. Resample at the assignment or exposure level while preserving shared weather episodes. With few clusters use justified small-sample or randomisation procedures. Report 95% intervals, between-location variation and prediction intervals. |
| Multiplicity | Freeze one primary endpoint, time window and contrast per decision. Define confirmatory families before testing. Use Holm adjustment within confirmatory families and report false discovery rates for exploratory screens. Report all prespecified results. |
| Robustness | Quantify residual confounding using plausible prevalence and outcome associations. Vary spatial assignment, lag windows, competing events, censoring, linkage error and influential locations. Distinguish sensitivity analyses for the same target from analyses answering a different question. |

### Reproducibility and release

Use version-controlled R scripts with a locked package environment, a dependency graph, fixed random streams and automated checks. Use a second implementation for essential denominators and one primary estimator. Store a machine-readable data dictionary, source hashes and licences, analysis exclusions, configuration, software versions and run logs. Include synthetic fixtures for missing nights, duplicated births, an alert issued after follow-up began, an interrupted policy and a site with no untreated observations. Do not publish identifiable locations or restricted microdata.

For each study deliver a protocol, estimand table, causal diagram, exposure specification, feasibility report, statistical analysis plan, code, cohort flow, main and sensitivity tables, uncertainty figures and an interpretation for decision makers. Date amendments and distinguish prespecified findings from exploratory work. Use TARGET for emulations, STROBE and RECORD where applicable, GATHER for population estimates and CHEERS for economic evaluations. A clinician, local data custodian, climate scientist and independent statistician should review the parts they can verify.

**First 90-day decision.** Advance A2 only where the pregnancy denominator is recoverable, D3 where observed prices support a stable basket, and E1 where forecasts, decisions and health records can be aligned. If a condition fails, report precisely which alternative estimand remains possible and what additional data would restore the original one. Continue screening every other study independently.
