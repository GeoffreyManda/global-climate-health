# Escalating heat warnings and seven-day mortality in metropolitan France

[Download the tables](https://github.com/GeoffreyManda/global-climate-health/releases/tag/v1.0.0) · [Reproduction instructions](../DATA.md)

## Study question

At the afternoon weather bulletin, when a department is already under yellow heat vigilance for tomorrow and has no current orange or red heat warning, how does seven-day resident mortality differ between escalation to orange or red and continuation below orange? The target comparison concerns escalation at this decision only. Subsequent bulletins can change either strategy. The analyses compare observed decisions. Officials may have had better forecasts or local information about vulnerability than the archived predictors capture.

## Eligibility and follow-up

We reconstructed the first scheduled morning and afternoon maps within 03:50–04:29 and 13:50–14:29 UTC and the last map from 03:50 up to 13:50 UTC on every day in June–August 2023–2025. The last pre-decision map establishes eligibility. The [Météo-France archive](https://www.data.gouv.fr/datasets/vigilance-meteorologique-archivee/) codes heat as phenomenon 6, with green, yellow, orange and red assigned values 1 through 4. We used the maximum heat colour in the current-day and following-day periods of each bulletin. When the morning map was also the last available map before the afternoon decision, both roles shared a file. The map register (`results/E1_decisions.csv`) records issue and update times.

There were 26,496 department-day opportunities across 96 departments. Among 1,384 eligible yellow decisions, 273 escalated. We required seven complete days of mortality before the bulletin and seven after it. We excluded the decision date from both windows. The resulting 1,323 decisions included 261 escalations. On 37 dates, both choices occurred in different departments. These dates contributed 261 escalations and 513 comparators before further matching. An absent department-day was treated as missing. Eligibility (`results/E1_flow.csv`) and losses by decision (`results/E1_missing.csv`) show where this restriction matters.

We counted deaths by residence using the INSEE [2023 file](https://www.insee.fr/fr/statistiques/6959517), [2024 register](https://www.insee.fr/fr/statistiques/8630202) and [2025 daily tables](https://www.insee.fr/fr/statistiques/8885057). The 2025 figures are provisional. The population denominator is a fixed sum of municipal populations from the [French geographic API](https://geo.api.gouv.fr/decoupage-administratif/communes), which also supplies the centres for population-weighted coordinates. These rates are crude. They do not adjust directly for age. Department and population boundaries may differ between the source releases.

## Matching decisions

We extracted [archived GFS temperature forecasts](https://open-meteo.com/en/docs/previous-runs-api) at a population-weighted centre for each department. We used 48-, 72- and 96-hour lead times respectively for the first, second and third days after the decision. For example, the last local hour of day one falls at 21:00 UTC. Subtracting 48 hours places the forecast before the afternoon decision. We converted summer times explicitly using UTC+2. The forecasts approximate information available before the decision. They are not the operational Météo-France forecast. The forecast register (`results/E1_forecasts.csv`) identifies the model requests and source digests.

Within each decision date and current-day vigilance colour, we required that the two departments differ by at most 2°C on four measures. These were the next day's forecast maximum and minimum, and the three-day means of the forecast maxima and minima. Among eligible comparators we chose the smallest sum of squared differences on these four measures, adding one quarter of the squared differences in the previous three days' average maxima and minima. Past weather comes from ERA5 (`results/E1_centres.csv`). Comparators could be reused. Decisions without a comparator contributed no estimate. The contrast is the mean escalation-minus-comparator difference in seven-day deaths per 100,000 for the matched escalations. A negative value indicates fewer deaths following escalation.

We repeated the comparison at 1°C and 3°C, restricted past temperatures, imposed geographical distance limits, removed comparator reuse, included prior mortality in matching and weighted by the population of the escalating department. Further analyses excluded provisional data and escalations accompanied by a same-day orange or red warning. For uncertainty we deleted calendar blocks of 14 days, recalculated the paired mean and used a t reference with one fewer degree of freedom than blocks. Matching is fixed in these calculations. Cross-block overlap, repeated departments and a small number of distinct heat episodes limit the intervals. We tested 7- and 28-day blocks, shifted block boundaries and omitted individual departments.

The regression sensitivity analysis (`results/E1_regression.csv`) uses department and date-by-current-colour fixed effects. We compare adjustment for prior and forecast temperatures with additional adjustment for realised weather, which was unavailable at the decision. The latter is a diagnostic only. The M1 analysis (`results/M1_support.csv`) estimates warning propensity and mortality in two summers and applies the models to the third, rotating across years. Both models use current colour, the four forecast variables, two recent temperature summaries, log population and prior mortality. We compare outcome regression, normalised inverse weighting and augmentation within three propensity ranges. These target the retained decision populations, which differ from the matched escalations.

## Results

The 2°C limit retained 140 of 261 escalations on 26 dates. These decisions occurred in 73 departments. They matched 82 distinct comparator decisions in 48 departments, with one comparator used six times. Of the matched escalations, 38 occurred in 2023, 52 in 2024 and 50 in 2025. All 774 department-days on dates with both decisions had complete three-day forecasts. Matched observations (`results/E1_pairs.csv`) · Forecast coverage (`results/E1_forecast_support.csv`)

The mean seven-day mortality rates were 19.82 following escalation and 19.78 following continued yellow vigilance per 100,000 residents. The difference was +0.04 deaths per 100,000 (approximate 95% interval −1.15 to +1.22). Only seven fortnightly blocks contributed to the interval. Omitting one block at a time gave differences from −0.30 to +0.40. With 28 complete follow-up days available in 134 pairs, the difference was −2.07 per 100,000 (−8.19 to +4.06).

| Comparison | Pairs | Seven-day difference per 100,000 (95% interval) |
|---|---:|---:|
| 1°C forecast limit | 36 | +0.09 (−1.87 to +2.05) |
| 2°C forecast limit | 140 | +0.04 (−1.15 to +1.22) |
| 3°C forecast limit | 198 | −0.33 (−1.81 to +1.16) |
| No reuse of comparator decisions | 102 | −0.67 (−1.56 to +0.22) |
| Excluding 2025 | 90 | +0.09 (−2.20 to +2.37) |
| Weighting pairs by the escalating department's population | 140 | −2.05 (−2.77 to −1.33) |

The population-weighted comparison initially suggests a benefit. The same departments already had 2.32 fewer deaths per 100,000 in the previous week under those weights. Subtracting the earlier difference gives a change of +0.27. In the equally weighted comparison the corresponding change was +0.24 (−0.65 to +1.13). This pattern is consistent with differences in baseline risk between departments. Sensitivity estimates (`results/E1_contrasts.csv`) · Block lengths and timing (`results/E1_dependence.csv`) · Department exclusions (`results/E1_omit.csv`)

Forecast matching left a further distinction between the groups. Their average predicted maxima over the next three days differed by −0.03°C. The realised maximum averaged 0.91°C higher and the minimum 0.55°C higher in departments where officials escalated. The decision therefore contained information about subsequent heat beyond the measured forecast. The balance results (`results/E1_balance.csv`) show why matching on these forecasts alone cannot separate an alert's protective effect from the severity of the heat that prompted it.

In the separate M1 analysis the augmented estimate changed from −0.26 to +0.08 per 100,000 as the permitted propensity range narrowed from 0.05–0.95 to 0.20–0.80. The sample fell from 685 to 504 decisions. Because these restrictions change the population, the estimates do not establish an optimum warning threshold. Cross-year prediction (`results/M1_prediction.csv`)

## Interpretation

The matched data are compatible with appreciable benefit or harm. A comparison of crude population-weighted rates would have suggested protection that was already apparent before the warning. The forecast discrepancy points to residual differences in heat severity. Department-wide warnings may also affect people across administrative boundaries. The next identification step requires the forecast vintages and operational vulnerability assessments used at each decision, together with age-specific denominators and outcomes. Restricting the comparison to yellow decisions leaves the effect of introducing warnings from green conditions unanswered.
