# Aggregates CDC PLACES tract outcomes to CBSA obesity prevalence.

source(here::here("scripts", "_pipeline-helpers.R"))

import_cache <- cache_path("cdc_health_outcomes_raw.rds")
should_import_raw <- getOption("pipeline.import_raw", FALSE)

if (!file.exists(import_cache) || should_import_raw) {
  cdc_health_outcomes <- readr::read_csv(
    raw_path("PLACES__Local_Data_for_Better_Health,_Census_Tract_Data,_2025_release_20260215.csv"),
    show_col_types = FALSE
  )
  write_cache(cdc_health_outcomes, "cdc_health_outcomes_raw.rds")
} else {
  cdc_health_outcomes <- readRDS(import_cache)
}

crosswalk_metro <- readRDS(processed_path("crosswalk-metro.rds"))

health_outcomes_cbsa <- cdc_health_outcomes |>
  dplyr::mutate(
    CountyFIPS = stringr::str_pad(as.character(CountyFIPS), 5, pad = "0")
  ) |>
  dplyr::left_join(
    crosswalk_metro,
    by = c("CountyFIPS" = "county_fips")
  ) |>
  dplyr::select(
    cbsa_code,
    cbsa_title,
    Year,
    Measure,
    Data_Value,
    TotalPop18plus
  )

latest_year <- max(health_outcomes_cbsa$Year, na.rm = TRUE)

health_cbsa <- health_outcomes_cbsa |>
  dplyr::filter(
    Year == latest_year,
    Measure == "Obesity among adults"
  ) |>
  dplyr::group_by(cbsa_code, cbsa_title) |>
  dplyr::summarise(
    obesity_prevalence = weighted.mean(.data$Data_Value, .data$TotalPop18plus, na.rm = TRUE),
    .groups = "drop"
  )

write_processed_dataset(
  health_cbsa,
  "health-outcomes-cbsa.rds"
)
