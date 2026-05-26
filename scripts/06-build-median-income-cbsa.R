# Builds ACS median household income data to CBSA-level income controls.

source(here::here("scripts", "_pipeline-helpers.R"))

cache_name <- acs_cache_name("acs_median_income_cbsa_raw")
import_cache <- cache_path(cache_name)
should_import_raw <- getOption("pipeline.import_raw", FALSE)

if (!file.exists(import_cache) || should_import_raw) {
  income_raw <- tidycensus::get_acs(
    geography = "cbsa",
    variables = c(median_household_income = "B19013_001"),
    year = acs_year(),
    survey = "acs5",
    cache_table = TRUE,
    output = "wide"
  ) |>
    filter_metro_cbsa()

  write_cache(income_raw, cache_name)
} else {
  income_raw <- readRDS(import_cache)
}

median_income_cbsa <- income_raw |>
  dplyr::transmute(
    cbsa_code = .data$GEOID,
    msa_name = .data$NAME,
    median_household_income = .data$median_household_incomeE,
    log_median_income = log(median_household_income)
  )

write_processed_dataset(
  median_income_cbsa,
  "median-income-cbsa.rds"
)
