old <- read_csv("data/IHME-GBD_2023_DATA-572cb782-1.csv", show_col_types = FALSE)

check <- bind_rows(old, new) |>
  filter(metric_name == "Rate",
         age_name == "Age-standardized",
         sex_name == "Both",
         cause_name == "Diabetes mellitus type 2",
         grepl("DALY|YLL|YLD", measure_name)) |>
  select(location_name, year, measure_name, val) |>
  pivot_wider(names_from = measure_name, values_from = val) |>
  rename(daly = starts_with("DALYs"), yll = starts_with("YLLs"), yld = starts_with("YLDs")) |>
  mutate(diff = daly - (yll + yld))

nrow(check)
summary(check$diff)
check |>
  filter(year %in% c(1990, 2023)) |>
  mutate(yld_share = round(100 * yld / daly, 1)) |>
  select(location_name, year, yll, yld, yld_share)

setwd("~/Desktop/IHME/gbd-t2d") 
library(dplyr)
library(readr)
library(tidyr)
library(ggplot2)

ui_check <- bind_rows(old, new) |>
  filter(metric_name == "Rate",
         age_name == "Age-standardized",
         sex_name == "Both",
         cause_name == "Diabetes mellitus type 2",
         year %in% c(1990, 2023)) |>
  select(measure_name, location_name, year, val, lower, upper) |>
  pivot_wider(names_from = year, values_from = c(val, lower, upper)) |>
  mutate(overlap = lower_2023 <= upper_1990 & upper_2023 >= lower_1990) |>
  select(measure_name, location_name, val_1990, val_2023, overlap)

print(ui_check, width = Inf)