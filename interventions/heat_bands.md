# How much mortality attributable to warming occurs below local heat extremes?

[Download the tables](https://github.com/GeoffreyManda/global-climate-health/releases/tag/v1.0.0) · [Reproduction instructions](../DATA.md)

The [732-location analysis](https://doi.org/10.1038/s41558-021-01058-x) estimates the contribution of human-induced warming to heat-related mortality. A city with a large total could experience small excesses on many moderately hot days or a sharp concentration on extreme days. The two patterns have different implications for deciding which days to study in evaluations of heat protection.

## Proposed analysis

For 1991–2018, retain the original warm seasons, baseline deaths, temperature response functions and climate models. In each location fix a threshold at the observed warm-season 95th percentile and use that same temperature in both climate scenarios. Define the lower band as temperatures above the estimated minimum-mortality temperature and below the threshold. Assign all other temperatures above the minimum to the upper band. A lower band is empty if the threshold falls below the minimum.

In each scenario, multiply baseline daily deaths by one minus the inverse of the fitted cumulative relative risk. Sum over days in each band and divide by the number of years. Subtract the natural-only estimate from the factual estimate separately in each band, then average the contrasts across climate models. A day can change bands between scenarios. This decomposition describes how mortality is distributed across temperatures. It cannot identify deaths preventable by alerts or the effect of any particular warning threshold.

Report annual attributable deaths and rates per 100,000 where corresponding denominators are available. Show the number of days in each band to distinguish frequency from risk. Preserve signed estimates and avoid local shares when total contrasts approach zero or the two components have opposing signs. Repeat at the 90th, 97.5th and 99th percentiles. Use the same coefficient draw for both scenarios and both bands, calculate intervals from paired contrasts and report variation across climate models. Check sensitivity to the reference period, estimated minimum, calendar and model exclusion. Any population summary describes participating locations.

## Test on the public example

The [authors’ repository](https://github.com/anavica/mcc_ccattr_NCC/tree/5f719165ec26fa7c8913736af9ffc2067660d516) supplies ten hypothetical cities. The [R implementation](heat_bands.R) fits their two-stage model, applies their calibration and uses a month-and-day mortality baseline. The 400 calculations (`results/F1_example_bands.csv`) cover ten cities, ten climate models and four thresholds. In every calculation the two components reproduced the independently summed total within 0.00000001 annual deaths. This checks the arithmetic only. No population inference or uncertainty interval is drawn from the example.

For reproducibility, run `python3 example_inputs.py` and `Rscript heat_bands.R` from interventions. The [input check](example_inputs.py) verifies the upstream Git objects. The local R library used dlnm 2.4.10, mixmeta 1.2.2 and tsModel 0.6-2, with data.table, lubridate and splines. The code pairs simulations by climate model and calendar date. CNRM uses distinct forcing suffixes across scenarios. Duplicate model dates are averaged. A network implementation should retain the investigators’ approved member pairing and calendar conventions. The example uses no confidential mortality records.
