#' Summarise the spread of the species across watersheds
#'
#' Finds the first year the species was recorded in each watershed, then
#' counts, for every year from the first record to the last, the watersheds
#' first reached that year and the watersheds reached so far. Records with no
#' watershed or no year are not used.
#'
#' @param occurrences A data frame of cleaned occurrence records, as returned
#'   by [clean_occurrences()] or [assign_basins()], with the columns `year` and
#'   the one named by `unit`.
#' @param unit Name of the column that identifies the watershed: `"huc8"` for
#'   the US HUC8 watersheds, `"basin"` for the HydroBASINS watersheds added by
#'   [assign_basins()].
#'
#' @return A data frame with one row per year and the columns `year`,
#'   `new_watersheds` (watersheds first reached that year), and `watersheds`
#'   (watersheds reached by the end of that year).
#'
#' @examples
#' \dontrun{
#' summarise_spread(cleaned)
#' summarise_spread(assigned, unit = "basin")
#' }
summarise_spread <- function(occurrences, unit = "huc8") {
  occurrences <- dplyr::filter(
    occurrences,
    !is.na(.data[[unit]]),
    !is.na(year)
  )
  years <- seq(min(occurrences$year), max(occurrences$year))

  occurrences |>
    dplyr::summarise(year = min(year), .by = dplyr::all_of(unit)) |>
    dplyr::count(year, name = "new_watersheds") |>
    tidyr::complete(year = years, fill = list(new_watersheds = 0)) |>
    dplyr::mutate(watersheds = cumsum(new_watersheds))
}
