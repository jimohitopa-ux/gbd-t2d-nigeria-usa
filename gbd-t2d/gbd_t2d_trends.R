# ---------------------------------------------------------------------------
# Type 2 diabetes burden in Nigeria and the United States, 1990-2023
# Data: GBD Results tool export (IHME), age-standardised rates, both sexes
# Author: Itopa Jimoh
#
# What this script does
#   1. Reads one or more CSV files exported from the GBD Results tool
#   2. Keeps age-standardised rates for type 2 diabetes
#   3. Plots trends with 95% uncertainty intervals (UIs) by location
#   4. Tabulates 1990 vs latest-year rates and point percent change
#
# Work through it line by line. Before you list R on your CV you should be
# able to explain every function call here and change it without help.
# ---------------------------------------------------------------------------

# Packages ------------------------------------------------------------------
# install.packages(c("dplyr", "readr", "tidyr", "ggplot2"))  # run once
library(dplyr)
library(readr)
library(tidyr)
library(ggplot2)

# Settings ------------------------------------------------------------------
data_dir   <- "data"      # put the unzipped GBD CSV file(s) here
output_dir <- "output"
dir.create(output_dir, showWarnings = FALSE)

cause_of_interest <- "Diabetes mellitus type 2"
baseline_year     <- 1990

# 1. Read data --------------------------------------------------------------
# The Results tool may split a large query into several CSVs; read them all.
files <- list.files(data_dir, pattern = "\\.csv$", full.names = TRUE)
if (length(files) == 0) stop("No CSV files found in '", data_dir, "'.")

gbd_raw <- files |>
  lapply(read_csv, show_col_types = FALSE) |>
  bind_rows()

# Check the columns you expect are there (the "name" export style)
needed <- c("measure_name", "location_name", "sex_name", "age_name",
            "cause_name", "metric_name", "year", "val", "upper", "lower")
missing_cols <- setdiff(needed, names(gbd_raw))
if (length(missing_cols) > 0) {
  stop("Missing columns: ", paste(missing_cols, collapse = ", "),
       ". Re-export with 'names' (not only IDs) selected.")
}

# 2. Keep what we need ------------------------------------------------------
t2d <- gbd_raw |>
  filter(cause_name  == cause_of_interest,
         age_name    == "Age-standardized",
         metric_name == "Rate",
         sex_name    == "Both") |>
  select(measure_name, location_name, year, val, lower, upper) |>
  arrange(measure_name, location_name, year)

if (nrow(t2d) == 0) stop("No rows left after filtering. Check the spelling of ",
                         "cause, age group, metric and sex in your export.")

# Quick sanity checks: one row per measure-location-year, bounds in order
stopifnot(!any(duplicated(t2d[, c("measure_name", "location_name", "year")])))
stopifnot(all(t2d$lower <= t2d$val & t2d$val <= t2d$upper))

# 3. Trend plots with 95% UIs ----------------------------------------------
trend_plot <- ggplot(t2d, aes(x = year, y = val,
                              colour = location_name, fill = location_name)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), alpha = 0.2, colour = NA) +
  geom_line(linewidth = 0.8) +
  facet_wrap(~ measure_name, scales = "free_y") +
  labs(title    = "Type 2 diabetes, age-standardised rates per 100,000",
       subtitle = "Both sexes. Shaded bands are 95% uncertainty intervals.",
       x = NULL, y = "Rate per 100,000",
       colour = NULL, fill = NULL,
       caption = "Source: IHME Global Burden of Disease Results tool") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

ggsave(file.path(output_dir, "t2d_trends.png"), trend_plot,
       width = 10, height = 6, dpi = 300, bg = "white")

# 4. Baseline vs latest year ------------------------------------------------
latest_year <- max(t2d$year)

fmt <- function(v, l, u) sprintf("%.1f (%.1f to %.1f)", v, l, u)

change_table <- t2d |>
  filter(year %in% c(baseline_year, latest_year)) |>
  mutate(rate_ui = fmt(val, lower, upper)) |>
  select(measure_name, location_name, year, val, rate_ui) |>
  pivot_wider(names_from = year, values_from = c(val, rate_ui)) |>
  mutate(pct_change = 100 * (.data[[paste0("val_", latest_year)]] /
                               .data[[paste0("val_", baseline_year)]] - 1)) |>
  select(measure_name, location_name,
         starts_with("rate_ui_"), pct_change) |>
  mutate(pct_change = round(pct_change, 1))

# NOTE on uncertainty: a proper UI for percent change needs the 500/1000
# draws, not the summary bounds. GBD publishes those UIs in its papers;
# the Results tool can also return "Percent change" as a metric. Do NOT
# compute a UI for change by subtracting lowers and uppers.

write_csv(change_table, file.path(output_dir, "t2d_change_table.csv"))
print(change_table, width = Inf)

message("Done. See the '", output_dir, "' folder.")
