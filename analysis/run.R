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
ggplot2::ggsave(
  "outputs/spread.png",
  plot_spread(spread, parameters),
  width = 7,
  height = 4.5,
  dpi = 150,
  bg = "white"
)
ggplot2::ggsave(
  "outputs/map.png",
  map_spread(cleaned),
  width = 10,
  height = 6,
  dpi = 150,
  bg = "white"
)


# 5. Render the manuscript draft
quarto::quarto_render("manuscript")
