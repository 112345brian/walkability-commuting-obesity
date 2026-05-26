# Joins processed CBSA datasets into the analysis-ready output.

source(here::here("scripts", "_pipeline-helpers.R"))

commuting_modes_cbsa <- readRDS(processed_path("commuting-modes-cbsa.rds"))
acs_age_cbsa <- readRDS(processed_path("acs-age-cbsa.rds"))
acs_race_cbsa <- readRDS(processed_path("acs-race-cbsa.rds"))
acs_region_cbsa <- readRDS(processed_path("acs-region-cbsa.rds"))
median_income_cbsa <- readRDS(processed_path("median-income-cbsa.rds"))
health_cbsa <- readRDS(processed_path("health-outcomes-cbsa.rds"))
walkability_cbsa <- readRDS(processed_path("walkability-cbsa.rds"))

analysis <- commuting_modes_cbsa |>
  dplyr::select(-total_workers) |>
  dplyr::left_join(
    health_cbsa |> dplyr::select(cbsa_code, obesity_prevalence),
    by = "cbsa_code"
  ) |>
  dplyr::left_join(
    walkability_cbsa |> dplyr::select(cbsa_code, walkability),
    by = "cbsa_code"
  ) |>
  dplyr::left_join(
    acs_age_cbsa |> dplyr::select(cbsa_code, pct_65plus),
    by = "cbsa_code"
  ) |>
  dplyr::left_join(
    median_income_cbsa |> dplyr::select(cbsa_code, log_median_income),
    by = "cbsa_code"
  ) |>
  dplyr::left_join(
    acs_race_cbsa |> dplyr::select(cbsa_code, pct_nh_black, pct_hispanic),
    by = "cbsa_code"
  ) |>
  dplyr::left_join(
    acs_region_cbsa |> dplyr::select(cbsa_code, census_division),
    by = "cbsa_code"
  ) |>
  tidyr::drop_na(
    obesity_prevalence,
    walkability,
    pct_65plus,
    log_median_income,
    pct_nh_black,
    pct_hispanic,
    census_division
  ) |>
  dplyr::mutate(
    census_division = droplevels(.data$census_division)
  )

write_processed_dataset(analysis, "analysis.rds")
write_export_csv(analysis, "msa_for_analysis.csv")
