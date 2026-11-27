#' Summarise the area occupied by the species each year
#'
#' Finds the first year the species was recorded in each HydroBASINS
#' watershed, then adds up, for every year from the first record to the last,
#' the area of the watersheds reached so far. The radius is that of a circle
#' with the same area: the distance the invasion would have covered had it
#' spread at the same pace in every direction.
#'
#' @param occurrences A data frame of records assigned to watersheds, as
#'   returned by [assign_basins()], with the columns `year`, `basin`, and
#'   `basin_area` (km²).
#'
#' @return A data frame with one row per year and the columns `year`,
#'   `new_area` (area of the watersheds first reached that year, km²), `area`
#'   (area reached by the end of that year, km²), and `radius` (km).
#'
#' @examples
#' \dontrun{
#' summarise_range(assigned)
#' }
summarise_range <- function(occurrences) {
  occurrences <- dplyr::filter(occurrences, !is.na(basin), !is.na(year))
  years <- seq(min(occurrences$year), max(occurrences$year))

  occurrences |>
    dplyr::summarise(
      year = min(year),
      basin_area = dplyr::first(basin_area),
      .by = basin
    ) |>
    dplyr::summarise(new_area = sum(basin_area), .by = year) |>
    tidyr::complete(year = years, fill = list(new_area = 0)) |>
    dplyr::arrange(year) |>
    dplyr::mutate(
      area = cumsum(new_area),
      radius = sqrt(area / pi)
    )
}
