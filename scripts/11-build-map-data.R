# Joins analysis data to CBSA boundaries for mapping.

source(here::here("scripts", "_pipeline-helpers.R"))

analysis <- readRDS(processed_path("analysis.rds"))
cbsa_boundaries <- readRDS(processed_path("cbsa-boundaries.rds"))

map_data <- sf::st_as_sf(cbsa_boundaries) |>
  dplyr::inner_join(
    analysis |>
      dplyr::mutate(GEOID = as.character(cbsa_code)) |>
      dplyr::select(
        GEOID, msa_name, obesity_prevalence, walkability, walk_share,
        drive_share, log_median_income, pct_65plus,
        pct_nh_black, pct_hispanic, census_division
      ),
    by = "GEOID"
  ) |>
  dplyr::filter(!substr(GEOID, 1, 2) %in% c("02", "15", "72"))

write_processed_dataset(map_data, "map-data.rds")
