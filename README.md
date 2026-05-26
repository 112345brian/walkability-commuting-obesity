# Walkability, Active Commuting, and Obesity

**Does the built environment improve health outcomes through active transportation behavior?**

This project investigates the relationship between neighborhood walkability, active commuting (walking and cycling to work), and adult obesity rates across U.S. metropolitan areas — and estimates how much of the walkability-obesity association is mediated by active commuting behavior.

## Key Findings

- Higher walkability is associated with lower obesity prevalence after controlling for income, age, race/ethnicity, and census division
- Approximately **26% of the walkability → obesity association is mediated by walk-to-work share** (indirect effect: −0.119, bootstrapped 95% CI excludes zero, p = 0.048)
- The direct effect of walkability on obesity remains significant after conditioning on active commuting, suggesting additional pathways (recreational activity, air quality, stress)

## Data Sources

| Dataset | Source | Unit |
|---|---|---|
| EPA National Walkability Index | U.S. EPA Smart Location Database | Census block group → CBSA (population-weighted) |
| Commuting mode shares | ACS 5-Year Estimates, Table B08301 | CBSA |
| Adult obesity prevalence | CDC PLACES (county-level) → CBSA | County → CBSA (population-weighted) |
| Demographics (age, race, income) | ACS 5-Year Estimates | CBSA |
| Geographic boundaries | Census TIGER/Line via `tigris` | CBSA |

All ACS data are pulled live via the `tidycensus` API (2023 5-year estimates). EPA and CDC PLACES data are included as cached `.rds` files in `data/cache/` after first run.

## Methods

- **Data pipeline**: 11-script modular pipeline (`scripts/00` → `scripts/11`) aggregating block-group walkability to CBSA via population-weighted mean; county-level health data crosswalked to CBSA
- **Primary model**: OLS with census division fixed effects (`fixest::feols`), controlling for median income, age distribution, and race/ethnicity
- **Mediation analysis**: `mediation::mediate()` with 5,000 bootstrap simulations; walk-to-work share as mediator
- **Marginal effects**: Predicted obesity rates across walkability terciles via `marginaleffects`
- **Visualization**: Choropleth maps using `sf` + `ggplot2`; all figures embedded in the rendered report

## Reproducing the Analysis

Requires R ≥ 4.4 and a [Census API key](https://api.census.gov/data/key_signup.html).

```r
# Install renv and restore the package library
install.packages("renv")
renv::restore()

# Set your Census API key (one-time)
tidycensus::census_api_key("YOUR_KEY_HERE", install = TRUE)

# Run the full pipeline
source("scripts/00-run-pipeline.R")

# Render the report
quarto::quarto_render("reports/walkability_active_commuting_obesity.qmd")
```

The pipeline caches intermediate `.rds` files in `data/cache/` and `data/processed/` so subsequent runs are fast.

## Repository Structure

```
├── scripts/          # Numbered pipeline scripts (run via 00-run-pipeline.R)
│   ├── 00-run-pipeline.R
│   ├── 01-build-crosswalk-metro.R
│   ├── 02-build-commuting-modes-cbsa.R
│   ├── ...
│   └── 11-build-map-data.R
├── R/
│   └── helpers.R     # Shared plotting theme and utility functions
├── reports/
│   ├── walkability_active_commuting_obesity.qmd   # Quarto source
│   └── walkability_active_commuting_obesity.html  # Rendered report
├── references.bib
└── renv.lock         # Reproducible package library
```
