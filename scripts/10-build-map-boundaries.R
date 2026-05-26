# Builds spatial boundary datasets used by the final report maps.

source(here::here("scripts", "_pipeline-helpers.R"))

cbsa_cache_name <- acs_cache_name("acs_cbsa_boundaries_raw")
state_cache_name <- acs_cache_name("acs_state_boundaries_raw")

cbsa_cache <- cache_path(cbsa_cache_name)
state_cache <- cache_path(state_cache_name)

should_import_raw <- getOption("pipeline.import_raw", FALSE)

if (!file.exists(cbsa_cache) || should_import_raw) {
  cbsa_boundaries <- tidycensus::get_acs(
    geography = "cbsa",
    variables = "B01003_001",
    year = acs_year(),
    geometry = TRUE,
    progress_bar = FALSE
  ) |>
    dplyr::select(GEOID, NAME, geometry) |>
    dplyr::distinct()

  write_cache(cbsa_boundaries, cbsa_cache_name)
} else {
  cbsa_boundaries <- readRDS(cbsa_cache)
}

if (!file.exists(state_cache) || should_import_raw) {
  state_boundaries_lower48 <- tidycensus::get_acs(
    geography = "state",
    variables = "B01003_001",
    year = acs_year(),
    geometry = TRUE,
    progress_bar = FALSE
  ) |>
    dplyr::select(GEOID, NAME, geometry) |>
    dplyr::distinct() |>
    dplyr::filter(!GEOID %in% c("02", "15", "60", "66", "69", "72", "78"))

  write_cache(state_boundaries_lower48, state_cache_name)
} else {
  state_boundaries_lower48 <- readRDS(state_cache)
}

write_processed_dataset(cbsa_boundaries, "cbsa-boundaries.rds")
write_processed_dataset(state_boundaries_lower48, "state-boundaries-lower48.rds")
