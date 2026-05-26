# Builds ACS commuting mode data to CBSA-level commute shares.

source(here::here("scripts", "_pipeline-helpers.R"))

cache_name <- acs_cache_name("acs_commuting_modes_cbsa_raw")
import_cache <- cache_path(cache_name)
should_import_raw <- getOption("pipeline.import_raw", FALSE)

if (!file.exists(import_cache) || should_import_raw) {
  commuting_raw <- tidycensus::get_acs(
    geography = "cbsa",
    variables = c(
      total_workers = "B08301_001",
      drive = "B08301_002",
      transit = "B08301_010",
      bike = "B08301_018",
      walk = "B08301_019",
      wfh = "B08301_021"
    ),
    year = acs_year(),
    survey = "acs5",
    cache_table = TRUE,
    output = "wide"
  ) |>
    filter_metro_cbsa()

  write_cache(commuting_raw, cache_name)
} else {
  commuting_raw <- readRDS(import_cache)
}

commuting_modes_cbsa <- commuting_raw |>
  dplyr::transmute(
    cbsa_code = .data$GEOID,
    msa_name = .data$NAME,
    total_workers = .data$total_workersE,
    drive_share = .data$driveE / total_workers,
    transit_share = .data$transitE / total_workers,
    walk_share = .data$walkE / total_workers,
    bike_share = .data$bikeE / total_workers,
    wfh_share = .data$wfhE / total_workers
  )

write_processed_dataset(
  commuting_modes_cbsa,
  "commuting-modes-cbsa.rds"
)
