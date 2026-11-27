# Run the whole analysis, from raw data to the manuscript draft.
# Run from the project root: source("analysis/run.R")

devtools::load_all()

# 1. Download the raw data into data-raw/
download_data(path = "data-raw/occurrences.csv", species_id = 713)


# 2. Clean the occurrences
occurrences <- readr::read_csv(
  "data-raw/occurrences.csv",
  col_types = readr::cols(.default = readr::col_character())
) |>
  dplyr::mutate(dplyr::across(
    c(year, month, decimalLatitude, decimalLongitude),
    as.numeric
  ))
cleaned <- clean_occurrences(occurrences)


# 3. Analyse
spread <- summarise_spread(cleaned)
dir.create("outputs", showWarnings = FALSE)
readr::write_csv(spread, "outputs/spread.csv")
parameters <- fit_spread(spread)
readr::write_csv(parameters, "outputs/parameters.csv")


# 4. Plot, and save the figure to outputs/


# 5. Render the manuscript draft
