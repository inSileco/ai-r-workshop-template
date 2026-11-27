#' Clean the occurrence records
#'
#' Keeps the columns the analysis uses and applies the cleaning rules, in
#' this order:
#'
#' 1. Province codes are written in full: `ON` and `ONT` become `Ontario`, and
#'    `QC` becomes `Quebec`. The watershed code `00000000`, which means "no
#'    watershed", becomes missing.
#' 2. Records whose status is in `exclude_status` are removed. Records with no
#'    status are kept.
#' 3. Records outside the bounding box `bbox` are removed.
#' 4. Records at the same coordinates on the same date are duplicates; only
#'    the first is kept.
#'
#' @param occurrences A data frame of NAS occurrence records, as written by
#'   [download_data()].
#' @param bbox The study region, as a named vector of longitudes (`xmin`,
#'   `xmax`) and latitudes (`ymin`, `ymax`) in decimal degrees. The default
#'   covers the Great Lakes and the St. Lawrence River.
#' @param exclude_status Statuses of the records to remove.
#'
#' @return A data frame with one row per record kept, and the columns `key`,
#'   `date`, `year`, `month`, `state`, `huc8`, `huc8_name`, `latitude`,
#'   `longitude`, and `status`.
#'
#' @examples
#' \dontrun{
#' occurrences <- readr::read_csv("data-raw/occurrences.csv")
#' clean_occurrences(occurrences)
#' }
clean_occurrences <- function(
  occurrences,
  bbox = c(xmin = -93, ymin = 40, xmax = -64, ymax = 50),
  exclude_status = c("failed", "extirpated", "eradicated")
) {
  occurrences |>
    dplyr::select(
      key,
      date,
      year,
      month,
      state,
      huc8,
      huc8_name = huc8Name,
      latitude = decimalLatitude,
      longitude = decimalLongitude,
      status
    ) |>
    dplyr::mutate(
      state = dplyr::replace_values(
        state,
        c("ON", "ONT") ~ "Ontario",
        "QC" ~ "Quebec"
      ),
      huc8 = dplyr::na_if(huc8, "00000000")
    ) |>
    dplyr::filter(!status %in% exclude_status) |>
    dplyr::filter(
      longitude >= bbox[["xmin"]],
      longitude <= bbox[["xmax"]],
      latitude >= bbox[["ymin"]],
      latitude <= bbox[["ymax"]]
    ) |>
    dplyr::distinct(latitude, longitude, date, .keep_all = TRUE)
}
