# Builds the tract-to-MSA crosswalk used by downstream CBSA aggregations.

source(here::here("scripts", "_pipeline-helpers.R"))

import_cache <- cache_path("crosswalk_tract_to_msa_raw.rds")
should_import_raw <- getOption("pipeline.import_raw", FALSE)

if (!file.exists(import_cache) || should_import_raw) {
  crosswalk_tract_to_msa <- readxl::read_excel(
    raw_path("crosswalk_tract_to_msa.xlsx")
  )
  write_cache(crosswalk_tract_to_msa, "crosswalk_tract_to_msa_raw.rds")
} else {
  crosswalk_tract_to_msa <- readRDS(import_cache)
}

crosswalk_metro <- crosswalk_tract_to_msa |>
  janitor::row_to_names(row_number = 2) |>
  janitor::clean_names() |>
  dplyr::filter(metropolitan_micropolitan_statistical_area == "Metropolitan Statistical Area") |>
  dplyr::mutate(
    fips_state_code = stringr::str_pad(as.character(fips_state_code), 2, pad = "0"),
    fips_county_code = stringr::str_pad(as.character(fips_county_code), 3, pad = "0"),
    county_fips = paste0(fips_state_code, fips_county_code),
    cbsa_code = as.character(cbsa_code)
  )

write_processed_dataset(
  crosswalk_metro,
  "crosswalk-metro.rds"
)
