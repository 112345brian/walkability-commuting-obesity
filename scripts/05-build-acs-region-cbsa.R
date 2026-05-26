# Builds CBSA-level Census region metadata from ACS CBSA names.

source(here::here("scripts", "_pipeline-helpers.R"))

commuting_modes_cbsa <- readRDS(processed_path("commuting-modes-cbsa.rds"))

state_regions <- data.frame(
  state_abbr = c(
    "CT", "ME", "MA", "NH", "RI", "VT", "NJ", "NY", "PA",
    "IL", "IN", "MI", "OH", "WI", "IA", "KS", "MN", "MO", "NE", "ND", "SD",
    "DE", "DC", "FL", "GA", "MD", "NC", "SC", "VA", "WV",
    "AL", "KY", "MS", "TN", "AR", "LA", "OK", "TX",
    "AZ", "CO", "ID", "MT", "NV", "NM", "UT", "WY",
    "AK", "CA", "HI", "OR", "WA"
  ),
  census_region = c(
    rep("Northeast", 9),
    rep("Midwest", 12),
    rep("South", 17),
    rep("West", 13)
  ),
  census_division = c(
    rep("New England", 6), rep("Middle Atlantic", 3),
    rep("East North Central", 5), rep("West North Central", 7),
    rep("South Atlantic", 9), rep("East South Central", 4), rep("West South Central", 4),
    rep("Mountain", 8), rep("Pacific", 5)
  )
)

acs_region_cbsa <- commuting_modes_cbsa |>
  dplyr::transmute(
    cbsa_code = .data$cbsa_code,
    msa_name = .data$msa_name,
    primary_state = stringr::str_match(.data$msa_name, ", ([A-Z]{2})(?:-| Metro Area$)")[, 2]
  ) |>
  dplyr::left_join(
    state_regions,
    by = c("primary_state" = "state_abbr")
  ) |>
  dplyr::mutate(
    census_region = factor(
      .data$census_region,
      levels = c("Northeast", "Midwest", "South", "West")
    ),
    census_division = factor(
      .data$census_division,
      levels = c(
        "New England",
        "Middle Atlantic",
        "East North Central",
        "West North Central",
        "South Atlantic",
        "East South Central",
        "West South Central",
        "Mountain",
        "Pacific"
      )
    )
  )

write_processed_dataset(
  acs_region_cbsa,
  "acs-region-cbsa.rds"
)
