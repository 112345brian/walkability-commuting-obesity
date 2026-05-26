# Builds ACS race and ethnicity data to CBSA-level demographic controls.

source(here::here("scripts", "_pipeline-helpers.R"))

cache_name <- acs_cache_name("acs_race_ethnicity_cbsa_raw")
import_cache <- cache_path(cache_name)
should_import_raw <- getOption("pipeline.import_raw", FALSE)

if (!file.exists(import_cache) || should_import_raw) {
  race_raw <- tidycensus::get_acs(
    geography = "cbsa",
    variables = c(
      total = "B03002_001",
      nh_black = "B03002_004",
      hispanic = "B03002_012"
    ),
    year = acs_year(),
    survey = "acs5",
    cache_table = TRUE,
    output = "wide"
  ) |>
    filter_metro_cbsa()

  write_cache(race_raw, cache_name)
} else {
  race_raw <- readRDS(import_cache)
}

acs_race_cbsa <- race_raw |>
  dplyr::transmute(
    cbsa_code = .data$GEOID,
    msa_name = .data$NAME,
    total_pop = .data$totalE,
    nh_black_pop = .data$nh_blackE,
    hispanic_pop = .data$hispanicE,
    pct_nh_black = nh_black_pop / total_pop,
    pct_hispanic = hispanic_pop / total_pop
  )

write_processed_dataset(
  acs_race_cbsa,
  "acs-race-cbsa.rds"
)
