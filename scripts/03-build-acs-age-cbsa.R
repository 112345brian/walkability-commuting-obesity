# Builds ACS age data to CBSA-level 65+ population share.

source(here::here("scripts", "_pipeline-helpers.R"))

cache_name <- acs_cache_name("acs_age_cbsa_raw")
import_cache <- cache_path(cache_name)
should_import_raw <- getOption("pipeline.import_raw", FALSE)

if (!file.exists(import_cache) || should_import_raw) {
  age_raw <- tidycensus::get_acs(
    geography = "cbsa",
    variables = c(
      total_pop = "B01001_001",
      male_65_66 = "B01001_020",
      male_67_69 = "B01001_021",
      male_70_74 = "B01001_022",
      male_75_79 = "B01001_023",
      male_80_84 = "B01001_024",
      male_85_plus = "B01001_025",
      female_65_66 = "B01001_044",
      female_67_69 = "B01001_045",
      female_70_74 = "B01001_046",
      female_75_79 = "B01001_047",
      female_80_84 = "B01001_048",
      female_85_plus = "B01001_049"
    ),
    year = acs_year(),
    survey = "acs5",
    cache_table = TRUE,
    output = "wide"
  ) |>
    filter_metro_cbsa()

  write_cache(age_raw, cache_name)
} else {
  age_raw <- readRDS(import_cache)
}

acs_age_cbsa <- age_raw |>
  dplyr::transmute(
    cbsa_code = .data$GEOID,
    msa_name = .data$NAME,
    total_pop = .data$total_popE,
    pop_65plus =
      .data$male_65_66E +
        .data$male_67_69E +
        .data$male_70_74E +
        .data$male_75_79E +
        .data$male_80_84E +
        .data$male_85_plusE +
        .data$female_65_66E +
        .data$female_67_69E +
        .data$female_70_74E +
        .data$female_75_79E +
        .data$female_80_84E +
        .data$female_85_plusE,
    pct_65plus = pop_65plus / total_pop
  )

write_processed_dataset(
  acs_age_cbsa,
  "acs-age-cbsa.rds"
)
