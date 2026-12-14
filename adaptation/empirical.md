# Heat policy, mortality, and the limits of existing measurements

[Download the tables](https://github.com/GeoffreyManda/global-climate-health/releases/tag/v1.0.0) · [Reproduction instructions](../DATA.md)

## The European estimates need reconciliation

The [Urban et al. study](https://doi.org/10.1088/1748-9326/ae2775) reports 1.8 fewer deaths annually per 100,000 residents and a 25.2% reduction in excess deaths attributed to extreme heat. We recovered its [released country-level model results](https://github.com/urbanales/MCC-HEWS/tree/d12c2278890f206a42ea68693003b137020dd828/data) for 102 cities across 14 countries. The underlying daily deaths remain subject to data agreements. This analysis examines the published models and their consequences for policy. It provides no independent evidence of the causal effect of implementation.

**E2.** Using the authors’ [stage 4 grouping](https://github.com/urbanales/MCC-HEWS/blob/d12c2278890f206a42ea68693003b137020dd828/04.stage4_final_analysis_and_reporting.R) and weighting each country equally, mean annual heat-attributable mortality in the post-implementation study period was 7.043 per 100,000 in the modelled absence of the plans and 5.019 in the model with the plans. The difference was 2.024 per 100,000. Using the first 100 archived draws as in the released script yielded a central 95% interval of 1.533–2.597. Using all 1,000 draws yielded 1.481–2.623. The reduction calculated from the ratio of the two mean heat-attributable fractions was 27.76%. Its 1,000-draw interval was 20.85–35.60%.

A separate country metadata file gives an average difference of 1.823 per 100,000, close to the paper’s headline. Changing the number of draws did not explain the difference in point estimates. Omitting one country at a time gave annual differences of 1.851–2.101 per 100,000. Confirm the analysis version with the investigators before using a point estimate in a budget or a new burden assessment.

Of the 14 country labels, nine matched the global action plan registry after normalising UK to United Kingdom. In all nine the earliest listed document year was 7–18 years later than the study’s implementation year. A later municipal document may describe a different programme. This comparison illustrates how a trial using document dates could classify treated seasons as untreated.

Country estimates (`results/empirical/E2_released_contrasts.csv`) · Headline reconciliation (`results/empirical/E2_reconciliation.csv`) · Country exclusions (`results/empirical/E2_leave_one_out.csv`)

## How the choice of inequality measure changes interpretation

**F4.** In the same released estimates the between-country standard deviation fell from 2.856 to 2.512 deaths per 100,000, while the Gini coefficient rose from 0.219 to 0.275. The absolute dispersion fell more slowly than the mean. The apparent improvement in absolute inequality therefore coexists with greater relative inequality. Intervals for the changes from the paired published draws were −0.514 to −0.064 for the standard deviation and 0.025 to 0.131 for the Gini.

Both directions persisted when weighting countries by their study-city population sums and when substituting the metadata reductions while holding the reference rate fixed. The latter is a sensitivity calculation across conflicting releases. The units are country summaries of selected cities. These contrasts cannot identify income gradients within a city or how a local budget should be allocated.

Dispersion measures (`results/empirical/F4_country_dispersion.csv`) · Alternative metadata and weighting (`results/empirical/F4_metadata_sensitivity.csv`)

**F3.** For a local monetary valuation V per avoided fatality and an annual rate reduction d per 100,000, the mortality-only break-even annual cost per resident is d × V / 100,000. The country table (`results/empirical/F3_normalised_ceiling.csv`) supplies d and its paired-draw limits. For the UK study cities, the coefficient is 1.213 using the post-period table and 1.094 using the separate metadata. This is a threshold calculation conditional on accepting the modelled reduction. A local valuation, itemised incremental costs, mortality timing and health-system opportunity costs are still required. No cost-effectiveness or funding recommendation follows.

## Weather measurements linked to recorded decisions and locations

The [daily data](https://www.ncei.noaa.gov/pub/data/ghcn/daily/) and station selection are shared with [the programme’s measurement analysis](../methods/stations.R). A station qualified if it had at least 25 quality-screened daily maxima in every month of 2023. A maximum of 35°C is a descriptive outdoor cut-off.

**E1.** The 2023 US warning file yielded 463 distinct state and UTC start-date pairs for excessive heat warnings. Of these, 384 pairs in 38 states had eligible observations. On 378 of 384 dates, at least one station somewhere in the state recorded a maximum of at least 35°C. On average 58.0% of reporting stations met this cut-off on the start date, compared with 53.6% the day before and 56.9% the day after. This is a state-level coincidence measure. Stations may lie outside the warned zone. The preceding day shares the weather episode and cannot serve as a randomised comparison. Historical warning-zone boundaries, local issue times, predecision forecasts and subsequent mortality would be required to estimate impact.

Warning, advisory and timing comparisons (`results/empirical/E1_station_dates.csv`)

**E3.** We matched each geographically plausible location in the historical [facility inventory](https://doi.org/10.6084/m9.figshare.c.4399445) to its nearest eligible station using great-circle distance. Only 308 of 96,395 locations fell within 25 km of such a station. They shared 19 stations across six countries. Of the 308 locations, 189 were near a station recording at least 30 days at or above 35°C. Coverage ranged from 128 locations at 10 km to 2,581 at 100 km. The sparse, uneven network and repeated use of the same station rule out a representative estimate across the inventory. No ward temperature or neonatal exposure was observed.

Distance sensitivity (`results/empirical/E3_facility_station.csv`) · Shared stations (`results/empirical/E3_station_clusters.csv`)

**E4.** We linked uniquely reported annual nonfatal occupational injury rates to country-level fractions of days reaching 35°C, averaged equally across eligible stations. We removed ambiguous code matches. With one or more eligible stations, 25 reporting areas overlapped and the Spearman correlation was −0.31. Requiring at least 20 stations reduced this to nine areas and a correlation of −0.08. The sample changes across thresholds. Differences in surveillance, employment and spatial coverage preclude interpreting the sign as a protective effect. The annual records contain neither worker heat exposure nor rest policy receipt.

Area matches (`results/empirical/E4_area_overlap.csv`) · Station threshold sensitivity (`results/empirical/E4_ecological_sensitivity.csv`)

## How much of the globe exceeded 30°C in one climate model?

**F1 and F2.** For each model day or month, we used [the programme’s area-weighted temperature extraction](../methods/climate.py) to calculate the fraction of the Earth’s surface where mean near-surface air temperature exceeded 30°C. We multiplied this fraction by interval length and summed it within each year. One equivalent day could represent one day across the whole globe or ten days across a tenth of it. The denominator includes ocean cells. Population exposure remains unknown.

For 2010–2014, the GFDL-ESM4 single-member historical run averaged 8.34 equivalent days per year above 30°C compared with 6.24 under natural-only forcing. At monthly resolution the 1995–2014 historical reference was 6.83 equivalent days. During 2081–2100 the same monthly metric reached 13.40 under SSP2-4.5 and 31.89 under SSP3-7.0. Daily and monthly means address different questions. Neither contrast estimates attributable deaths. A health assessment requires validated local response curves, population distributions and multiple model realisations.

Area and time summaries (`results/empirical/F1_F2_area_days.csv`)

## Reproduction

Run `sh empirical.sh` after the programme’s public sources, station summaries and GFDL-ESM4 extraction are ready. The additional R dependency is FNN. See the versioned input list (`results/empirical_sources.json`), [linkage methods](code/empirical.R), [model reanalysis](code/reanalyse.R) and [independent Python calculations](code/audit_empirical.py). No synthetic individual records or simulated trial fixtures enter these results. The European analyses use the original investigators’ modelled results and uncertainty draws. The climate comparison uses model experiments.
