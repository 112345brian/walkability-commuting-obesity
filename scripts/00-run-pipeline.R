# Runs the full data pipeline from raw inputs to analysis outputs.

import_raw <- getOption("pipeline.import_raw", FALSE)
acs_year <- getOption("pipeline.acs_year", 2024)

source(here::here("scripts", "01-build-crosswalk-metro.R"))
source(here::here("scripts", "02-build-commuting-modes-cbsa.R"))
source(here::here("scripts", "03-build-acs-age-cbsa.R"))
source(here::here("scripts", "04-build-acs-race-ethnicity-cbsa.R"))
source(here::here("scripts", "05-build-acs-region-cbsa.R"))
source(here::here("scripts", "06-build-median-income-cbsa.R"))
source(here::here("scripts", "07-build-health-outcomes-cbsa.R"))
source(here::here("scripts", "08-build-walkability-cbsa.R"))
source(here::here("scripts", "09-build-analysis.R"))
source(here::here("scripts", "10-build-map-boundaries.R"))
source(here::here("scripts", "11-build-map-data.R"))
