# Weather station coverage and the association between temperature and the affordability of a healthy diet across 150 reporting areas

[Download the tables](https://github.com/GeoffreyManda/global-climate-health/releases/tag/v1.0.0) · [Reproduction instructions](../DATA.md)

## Abstract

A requirement for continuous weather observations can change which populations contribute to an analysis of food affordability. We estimated the association between mean temperature in the preceding year and the percentage of people unable to afford a healthy diet during 2017–2024. We compared gridded temperatures across all eligible areas with estimates restricted to areas with continuous station records. We then changed the temperature source while retaining the same observations.

Of 150 reporting areas, 73 met the station criterion. The gridded association per 1°C was 0.71 percentage points (95% confidence interval 0.13 to 1.28) across all areas and 0.15 (−0.35 to 0.65) in the 73 retained areas. On the same observations, replacing the gridded estimates with station measurements changed the slope by −0.41 points (−1.00 to 0.18). The slope for the full sample approached zero after adjustment for area-specific trends. Temperature in the following year predicted affordability about as well as temperature in the preceding year. These findings limit the interpretation of a positive pooled association as a consequence of heat. They also show how restricting a study to continuously reporting stations changes its geographical scope.

## Introduction

The cost of a healthy diet and the ability to pay for it can move in different directions. Food prices determine the minimum expenditure required to meet dietary guidelines. Income and essential non-food expenditure determine whether people can meet that cost. Temperature could influence either side of this comparison. For example, a poor harvest could reduce farm earnings even where imports limit increases in food prices.

A second difficulty arises when studies link economic indicators to weather. Differences between a station analysis and a gridded analysis can reflect the places included in each study as well as the temperatures assigned to those places. We examined these two explanations separately. We also asked whether the timing of the association was consistent with a response to temperatures in the preceding year.

## Methods

### Outcomes and sample

We used the FAO and World Bank estimates of the [population share unable to afford a healthy diet](https://ourworldindata.org/grapher/share-healthy-diet-unaffordable) and the [daily cost of a healthy diet](https://ourworldindata.org/grapher/cost-healthy-diet) compiled by Our World in Data. The affordability indicator counts people whose income cannot cover the least expensive diet meeting food-based dietary guidelines after basic non-food needs. We analysed the percentage of people in this position and, separately, 100 times the natural logarithm of daily cost in 2021 international dollars. Each area-year received equal weight. The analysis therefore describes the average relationship across reporting units. Large populations do not receive additional weight.

We linked annual observations by three-letter area code and year. We excluded aggregate regions. Each fitted model required repeated observations within an area. No missing outcome or temperature was replaced with zero. Eligibility differed between the price and affordability analyses.

### Temperature assignment

We extracted monthly near-surface air temperatures from the [NCEP–NCAR reanalysis](https://psl.noaa.gov/data/gridded/data.ncep.reanalysis.derived.html). We approximated the area of each grid cell within each [Natural Earth](https://www.naturalearthdata.com/) boundary by weighting the intersected angular area by the cosine of cell latitude. We averaged monthly means equally and subtracted the area's 1991–2020 mean. The exposure for each outcome year was the anomaly in the preceding calendar year.

We obtained an alternative exposure from the adjusted [Global Historical Climatology Network monthly series](https://www.ncei.noaa.gov/products/land-based-station/global-historical-climatology-network-monthly). We excluded flagged monthly temperatures. Each calendar month required at least 20 reference observations during 1991–2016, and each station required at least 18 complete reference years and all twelve months in every year from 2016 through 2024. We averaged anomalies across qualifying stations within each area. The two sources use different reference periods. Subtracting a fixed area-specific baseline changes the intercept and leaves the within-area slope unchanged when the station set is fixed.

### Estimation

The estimand was the linear difference in the population percentage unable to afford a healthy diet per 1°C higher annual temperature, conditional on reporting-area and calendar-year fixed effects. We clustered standard errors by reporting area. We first fitted the gridded model across all eligible areas. We then allowed slopes and calendar effects to differ between areas with and without continuous station coverage. Finally, among the same area-years with both sources, we stacked the two exposure series and estimated separate area and calendar effects for each source. Clustering both copies within the original area allowed for their common outcome.

We tested sensitivity to area-specific linear trends, first differences, region-specific calendar effects and omission of individual years, regions and areas. To examine timing, we included the temperatures of the preceding and following years together. Future temperature cannot cause a past affordability outcome, although serial dependence can make both temperatures informative about shared trends. These analyses were exploratory. The intervals describe uncertainty conditional on each specification and do not account for model selection.

## Results

The affordability analysis included 1,199 observations from 150 reporting areas. Continuous station coverage retained 584 observations from 73 areas. It retained 34 of 38 European areas and seven of 49 African areas. The 77 excluded areas contributed 615 observations. The price analysis included 1,391 observations from 175 areas.

| Temperature source and sample | Areas | Area-years | Difference in unaffordability, percentage points per °C (95% CI) |
|---|---:|---:|---:|
| Grid, all eligible areas | 150 | 1,199 | 0.71 (0.13 to 1.28) |
| Grid, areas meeting station criteria | 73 | 584 | 0.15 (−0.35 to 0.65) |
| Stations, same observations | 73 | 584 | −0.26 (−0.79 to 0.26) |
| Grid, areas outside station criteria | 77 | 615 | 1.41 (0.55 to 2.26) |

The gridded slope was 1.26 percentage points higher in areas outside the station criteria than in areas meeting them (95% CI 0.28 to 2.24). In the matched sample, the station estimate was 0.41 points lower than the gridded estimate (95% CI −1.00 to 0.18 for station minus grid). These differences answer separate questions. The first compares groups of places and the second compares measurement sources within places.

Omitting individual areas gave pooled slopes from 0.47 to 0.76 points. Omitting individual years gave slopes from 0.52 to 0.90. Omitting Asia changed the pooled slope to −0.13 and the slope in areas outside station criteria from 1.41 to 0.04. Omitting Europe increased the pooled slope to 1.29. The geographical pattern therefore cannot be explained by the under-representation of African areas alone.

The pooled slope was −0.05 points (−0.38 to 0.28) after adjustment for area-specific trends and 0.09 (−0.15 to 0.34) in first differences. Among 1,050 observations with both temperature windows, the slope was 0.65 (0.22 to 1.07) for the preceding year and 0.68 (0.05 to 1.31) for the following year.

The cost series showed a different pattern. Across 175 areas the gridded slope was 0.46 log points after multiplication by 100 (−0.12 to 1.03). The difference between areas outside and inside the station criteria was −0.22 (−1.42 to 0.98). We found little evidence that the geographical difference in affordability was also present in the cost of the diet.

## Discussion

The populations represented by continuous weather records differed substantially from those represented by the food affordability data. Restricting the analysis to these records removed more than half of eligible areas. Even when both groups received temperatures from the same grid, the group excluded by the station criterion showed a stronger association with unaffordability. This pattern depended on the inclusion of Asian areas.

The timing analysis weakens a causal interpretation. A future temperature measure retained a similar association when entered alongside the preceding year's temperature. The relationship also diminished after allowing each area its own trend. A common time trend across all areas appears inadequate over these eight years. Area-specific trends may also absorb genuine gradual changes, so the results cannot rule out effects operating over longer periods.

### Strengths and limitations

Matching the observations before comparing temperature sources separates changes in geographical coverage from changes in measurement. An independent implementation reproduced the three gridded affordability slopes. Neither source measures the weather experienced by a household or by the farms supplying its food. The grid assigns substantial weight to sparsely populated land, while the station average gives each instrument equal weight. Areas failing the continuity requirement can still have extensive local weather observations. National annual estimates obscure harvest seasons, prices within the year and variation in purchasing power. Regional dependence may further widen uncertainty beyond the reported intervals.

### Implications

An analysis restricted to stations should report who was excluded and repeat the gridded analysis on exactly the same observations. Estimating the effect of a crop-season shock on the cost of food six months later requires information on supply origins, harvest dates, monthly prices and household resources. The annual results support a study of geographical selection and exposure measurement. They cannot establish that crop-season effect.

## Data and reproducibility

The area-year panel (`results/nutrition_panel.csv`), coverage counts (`results/D3_coverage.csv`), matched comparisons (`results/D3_checks.csv`), differences between slopes (`results/D3_differences.csv`) and omission estimates (`results/D3_omissions.csv`) accompany the [analysis scripts](run.sh). The source manifest (`results/source_hashes.csv`) records the retrieved diet data and metadata. The independent [Python implementation](replicate.py) removes area and year means iteratively before estimating each gridded slope.
