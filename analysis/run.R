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


# Day 2. Count the HydroBASINS watersheds, so that Canada counts too
# Temporary: the prepared file is read from the materials repository, next
# to this project, until it is hosted on the bucket.
basins_url <- paste0(
  "file://",
  normalizePath("../ai-r-workshop/data-prep/output/hydrobasins_lev07_greatlakes.gpkg")
)
download_basins(url = basins_url, path = "data-raw/basins.gpkg")
basins <- sf::st_read("data-raw/basins.gpkg", quiet = TRUE)
assigned <- assign_basins(cleaned, basins)
spread_basins <- summarise_spread(assigned, unit = "basin")
readr::write_csv(spread_basins, "outputs/spread_basins.csv")
parameters_basins <- fit_spread(spread_basins)
readr::write_csv(parameters_basins, "outputs/parameters_basins.csv")
ggplot2::ggsave(
  "outputs/spread_basins.png",
  plot_spread(spread_basins, parameters_basins),
  width = 7,
  height = 4.5,
  dpi = 150,
  bg = "white"
)


# Day 2. How fast did the invasion go?
range <- summarise_range(assigned)
readr::write_csv(range, "outputs/range.csv")
speed <- fit_speed(range)
readr::write_csv(speed, "outputs/speed.csv")
ggplot2::ggsave(
  "outputs/speed.png",
  plot_speed(speed),
  width = 7,
  height = 4.5,
  dpi = 150,
  bg = "white"
)


# 5. Render the manuscript draft
quarto::quarto_render("manuscript")
