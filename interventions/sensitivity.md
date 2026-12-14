# What changes when the data limitations are tested?

[Download the tables](https://github.com/GeoffreyManda/global-climate-health/releases/tag/v1.0.0) · [Reproduction instructions](../DATA.md)

## Pregnancy and pollution

São Paulo’s air monitoring records support a check on the ordering of polluted days. Across 869 days with both sources, the rank correlation (`results/A3_rank.csv`) between CAMS PM₂.₅ and the city’s median station index was 0.62 in 2022, 0.53 in 2023 and 0.61 in 2024. The first comparison starts in August. Subtracting each series’ monthly mean before ranking gave 0.52, 0.58 and 0.53. The [Brazilian MonitorAr archive](https://dados.mma.gov.br/dataset/ar-puro-monitorar) recorded indices but left the concentration field empty for every selected PM₂.₅ row. We took station medians within each recorded day before taking the median across stations. An index cannot calibrate a dose in µg/m³.

For a separate check in concentration units, we extracted the 18 São Paulo municipality columns from [CETESB’s 2024 report, Tables 5.8, 5.12 and 5.16](https://cetesb.sp.gov.br/ar/wp-content/uploads/sites/28/2025/06/Relatorio-de-Qualidade-do-Ar-no-Estado-de-Sao-Paulo-2024.pdf). We averaged reporting stations on each of 49 selected days and compared them with the CAMS grid cell aggregated to local days. CAMS averaged 35.50 µg/m³ and monitors 35.02 (`results/A3_cams.csv`), yet the mean absolute error was 12.01 µg/m³. The mean error (`results/A3_validation.csv`) changed from −5.14 in the first episode to −4.12 in the second and became positive in the third. The close overall means conceal substantial daily errors. Applying a single correction to all pregnancies would assume those selected episodes represent the entire pregnancy calendar.

The registry cannot locate unregistered losses or supply the date of death from the date of delivery. Until these are established, A1 describes a reconstructed risk set, A2 registered outcomes and A4 sensitivity to the timing assumption.

## Children, diet and agriculture

Across eight MAL-ED sites, 626 of 2,145 enrolled children had recorded stunting at assessment and 564 lacked a measurement. Assigning all unmeasured children first to an unfavourable outcome and then to a favourable one gives bounds by site (`results/B1_bounds.csv`). Across sites the fraction with an unfavourable outcome ranges from 29.2% to 55.5% if recorded stunting counts as unfavourable and all other measured children count as favourable. This calculation cannot establish survival at an exact age. The date checks (`../cohorts/results/date_check.csv`) quantify discrepancies between the age and calendar clocks. Both dates may share a displacement, so their difference cannot recover the true interview day. The data do not establish planting or harvest dates.

In Tanzania, the joint outcome occurred in a weighted 14.84% of pairs with missing survey strata and 8.80% of those with recorded strata. Dropping the 199 affected pairs (`../cohorts/results/B4_missing_strata.csv`) changes the sample. In the complete records (`../cohorts/results/B4_strata.csv`), the adjusted difference per degree was −7.40 percentage points (95% interval −21.78 to 6.97). Using region by rural residence as a proxy stratum for all pairs yielded −8.36 (−21.74 to 5.03). Neither analysis establishes the survey design. A retail market location alone cannot establish where food was grown.

## Heat and mortality

The independent French series (`results/C1_C4_france.csv`) uses the 2023–2025 summers. Each department contributes its own summer percentiles. With the 90th percentile as the threshold, the following eight days had 0.37 additional deaths per 100,000 after high daily maxima and minima together and 0.27 after high maxima alone, relative to days with both measures in their middle halves. All 96 departments contributed. Daily minima may precede the maximum, so this is a calendar-day sensitivity analysis.

For spells of at least three hot days, the seven-day difference following onset was 0.69 deaths per 100,000 across 345 onsets. Requiring all 90 subsequent days reduced the comparison to 113 onsets in 84 departments. In that same sample, differences at 7, 28 and 90 days were 0.24, −0.21 and −0.32 per 100,000, with standard errors of 0.43, 0.60 and 0.73. The calendar ends in September, favouring early spells in this comparison. These differences cannot establish mortality displacement. We fitted linear models with department-by-year and date effects, clustering by department and date. Control days required moderate conditions and no hot day immediately before or in the next two days. The analysis retains overlapping follow-up and excludes windows with missing counts. It does not simulate removing all spells.

In Cook County the smallest two-monitor comparison (`results/C2_overlap.csv`) contained three days at the 95th percentile and 13 at the 90th. Refitting the original quasi-Poisson model at the latter threshold gave an additive interaction (`results/C2_two_sites.csv`) of 0.002 cardiovascular deaths per 100,000 over seven days (95% interval −0.078 to 0.082). Changing the time spline basis from 15 to 21 gave −0.011 (−0.082 to 0.060). The 90th percentile answers a less extreme question. Additional modelling cannot create observations in the original sparse comparison.

C3 requires admissions by diagnosis and residence. The [French access instructions](https://www.health-data-hub.fr/sites/default/files/2026-02/202602-%20Formation%20SNDS%20et%20modalit%C3%A9%20d%27acc%C3%A8s%20-%20PDS%20V2%20MAJ%20202602.pptx.pdf) describe institutional declarations for the formal route.

## Prevention, projections and resource use

Across all 1,384 eligible French decisions (`results/E1_all_forecasts.csv`), forecast daily maxima differed from ERA5 by an average absolute 1.98°C one day after escalation and 2.35°C without escalation. At three days these errors reached 2.52°C and 2.65°C. This comparison uses all 4,152 forecast days, including decisions with incomplete mortality windows. ERA5 is a reanalysis. It cannot establish the forecasts officials saw.

The [temperature band analysis](heat_bands.md) uses hypothetical cities.

## Reproduction

Run the cohort and intervention branches from the [programme directory](../README.md). [Monitor extraction](monitor.py) reads the three archived ZIP files and records source hashes (`results/A3_sources.csv`). [Analysis code](robustness.R) uses the [daily CETESB summary](CETESB.csv). [Survey sensitivity code](../cohorts/code/strata.R) runs inside the existing Tanzania analysis.
