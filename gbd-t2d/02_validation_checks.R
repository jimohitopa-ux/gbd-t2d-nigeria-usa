# ---------------------------------------------------------------------------
# Validation checks for the GBD 2023 type 2 diabetes analysis
# 1. YLLs + YLDs should equal DALYs
# 2. Do 1990 and 2023 uncertainty intervals overlap?
# Author: Itopa Jimoh
# ---------------------------------------------------------------------------

library(dplyr)
library(readr)
library(tidyr)

# Prevalence, deaths and DALYs; YLLs and YLDs (two GBD Results exports)
old <- read_csv("data/IHME-GBD_2023_DATA-572cb782-1.csv", show_col_types = FALSE)
new <- read_csv("data/IHME-GBD_2023_DATA-e51e5328-1.csv", show_col_types = FALSE)

t2d <- bind_rows(old, new) |>
  filter(metric_name == "Rate",
         age_name    == "Age-standardized",
         sex_name    == "Both",
         cause_name  == "Diabetes mellitus type 2")

# 1. YLLs + YLDs = DALYs ----------------------------------------------------
check <- t2d |>
  filter(grepl("DALY|YLL|YLD", measure_name)) |>
  select(location_name, year, measure_name, val) |>
  pivot_wider(names_from = measure_name, values_from = val) |>
  rename(daly = starts_with("DALYs"), yll = starts_with("YLLs"),
         yld = starts_with("YLDs")) |>
  mutate(diff = daly - (yll + yld))

summary(check$diff)   # should be ~0 in every year

check |>
  filter(year %in% c(1990, 2023)) |>
  mutate(yld_share = round(100 * yld / daly, 1)) |>
  select(location_name, year, yll, yld, yld_share)

# 2. Do 1990 and 2023 UIs overlap? ------------------------------------------
# Overlap is a conservative test: non-overlap suggests a real change, but
# overlap does not prove there was none. A proper UI for percent change
# needs GBD's draws; the public tools give change without UIs (checked Dec 2026).
ui_check <- t2d |>
  filter(year %in% c(1990, 2023)) |>
  select(measure_name, location_name, year, val, lower, upper) |>
  pivot_wider(names_from = year, values_from = c(val, lower, upper)) |>
  mutate(overlap = lower_2023 <= upper_1990 & upper_2023 >= lower_1990) |>
  select(measure_name, location_name, val_1990, val_2023, overlap)

print(ui_check, width = Inf)
