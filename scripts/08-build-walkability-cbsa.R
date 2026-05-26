# Aggregates tract walkability scores to CBSA-weighted means.

source(here::here("scripts", "_pipeline-helpers.R"))

import_cache <- cache_path("walkability_raw.rds")
should_import_raw <- getOption("pipeline.import_raw", FALSE)

if (!file.exists(import_cache) || should_import_raw) {
  walkability <- sf::st_read(
    dsn = raw_path("WalkabilityIndex", "Natl_WI.gdb"),
    layer = "NationalWalkabilityIndex",
    quiet = TRUE
  )
  write_cache(walkability, "walkability_raw.rds")
} else {
  walkability <- readRDS(import_cache)
}

crosswalk_metro <- readRDS(processed_path("crosswalk-metro.rds"))

walkability_cbsa <- walkability |>
  sf::st_drop_geometry() |>
  janitor::clean_names() |>
  dplyr::mutate(
    statefp = stringr::str_pad(as.character(statefp), 2, pad = "0"),
    countyfp = stringr::str_pad(as.character(countyfp), 3, pad = "0"),
    county_fips = paste0(statefp, countyfp)
  ) |>
  dplyr::left_join(
    crosswalk_metro,
    by = "county_fips"
  ) |>
  dplyr::group_by(cbsa_code, cbsa_title) |>
  dplyr::summarise(
    walkability = weighted.mean(.data$nat_walk_ind, .data$tot_pop, na.rm = TRUE),
    .groups = "drop"
  )

write_processed_dataset(
  walkability_cbsa,
  "walkability-cbsa.rds"
)
