#' Assign each record to a HydroBASINS watershed
#'
#' Finds the watershed each record falls in, and adds its identifier and
#' area. Records that fall in no watershed are removed, and their number is
#' reported: in the round goby data, they are in the St. Lawrence estuary
#' downstream of Québec City, which HydroBASINS treats as sea.
#'
#' @param occurrences A data frame of cleaned occurrence records, as returned
#'   by [clean_occurrences()], with the columns `longitude` and `latitude`.
#' @param basins An sf data frame of watersheds, as read with [sf::st_read()]
#'   from the file written by [download_basins()], with the columns
#'   `HYBAS_ID` and `SUB_AREA`.
#'
#' @return `occurrences` without the records outside any watershed, with two
#'   more columns: `basin`, the HydroBASINS identifier as text, and
#'   `basin_area`, the area of the watershed in km².
#'
#' @examples
#' \dontrun{
#' basins <- sf::st_read("data-raw/basins.gpkg")
#' assign_basins(cleaned, basins)
#' }
assign_basins <- function(occurrences, basins) {
  points <- sf::st_as_sf(
    occurrences,
    coords = c("longitude", "latitude"),
    crs = sf::st_crs(basins),
    remove = FALSE
  )
  assigned <- sf::st_join(
    points,
    basins[c("HYBAS_ID", "SUB_AREA")],
    join = sf::st_within
  ) |>
    sf::st_drop_geometry() |>
    dplyr::rename(basin = HYBAS_ID, basin_area = SUB_AREA) |>
    dplyr::mutate(basin = as.character(basin))

  outside <- sum(is.na(assigned$basin))
  message(outside, " records outside any watershed removed")
  dplyr::filter(assigned, !is.na(basin))
}
