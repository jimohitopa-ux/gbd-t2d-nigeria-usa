# gbd-t2d-nigeria-usa
Type 2 diabetes burden in Nigeria vs the USA, 1990–2023: an R analysis of GBD 2023 age-standardized prevalence, deaths, DALYs, YLLs and YLDs with 95% uncertainty intervals.

# Type 2 diabetes burden in Nigeria and the USA, 1990–2023

My first R project (December 2026): a comparison of type 2 diabetes burden in
Nigeria and the United States using Global Burden of Disease (GBD) 2023 estimates.

## Question
How do type 2 diabetes prevalence, deaths and disability compare between Nigeria
and the USA, and how did they change from 1990 to 2023?

## Data
GBD 2023 estimates from the IHME GBD Results tool: age-standardized rates per
100,000, both sexes, for prevalence, deaths, DALYs, YLLs and YLDs, with 95%
uncertainty intervals (UIs). Downloaded December 7. The data files are not included
here; to reproduce, export these measures from https://vizhub.healthdata.org/gbd-results/
with names selected, and unzip them into `data/`.

## Files
- `gbd_t2d_trends.R`: trend plots with 95% UIs and a 1990 vs 2023 table
- `02_validation_checks.R`: checks that YLLs + YLDs = DALYs, and whether
  1990 and 2023 UIs overlap
- `output/`: the plot and tables

## Key findings
- In 2023, Nigeria's age-standardized prevalence was lower than the USA's
  (4,152 vs 7,414 per 100,000), but its death rate was more than twice as high
  (28.1 vs 12.2 per 100,000).
- From 1990 to 2023, the death rate fell about 14% in the USA and rose about 11%
  in Nigeria.
- The share of DALYs from disability (YLDs) rose in both countries: USA 51.5% to
  66.3%, Nigeria 30.8% to 38.4%. Nigeria's burden remains dominated by early death.

## Uncertainty
The 1990 and 2023 UIs overlap for every measure except prevalence. Overlap is a
conservative test: it does not prove there was no change, but I do not claim
changes the intervals cannot support. A proper UI for percent change requires
GBD's draws, which the public tools do not provide.

## Notes
Written while learning R, with AI-assisted guidance; the validation checks are
my own code. I ran and checked every step.

## Citation
[Copy the exact citation shown in the GBD Results tool.] Used under IHME's
terms for non-commercial use.
