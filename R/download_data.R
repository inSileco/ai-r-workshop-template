#' Download the occurrence records of one species
#'
#' Downloads every occurrence record of one species from the USGS
#' Nonindigenous Aquatic Species (NAS) database, through its API, and saves
#' them unchanged to a CSV file. The API returns at most `page_size` records
#' per request, so the records are downloaded page by page. The column of
#' references, a list in the API's response, is not kept.
#'
#' @param path Path of the CSV file to write. Its folder is created when
#'   missing.
#' @param species_id NAS identifier of the species. The default, 713, is the
#'   round goby (*Neogobius melanostomus*).
#' @param page_size Number of records requested per page.
#'
#' @return The path of the file written, invisibly.
#'
#' @examples
#' \dontrun{
#' download_data()
#' }
download_data <- function(
  path = "data-raw/occurrences.csv",
  species_id = 713,
  page_size = 1000
) {
  url <- "https://nas.er.usgs.gov/api/v2/occurrence/search"
  pages <- list()
  offset <- 0

  repeat {
    query <- sprintf(
      "%s?species_ID=%s&offset=%d&limit=%d",
      url,
      species_id,
      offset,
      page_size
    )
    response <- jsonlite::fromJSON(query)
    records <- response$results
    if (NROW(records) == 0) {
      break
    }
    records$references <- NULL
    pages[[length(pages) + 1]] <- records
    offset <- offset + nrow(records)
    if (identical(response$endOfRecords, "true")) {
      break
    }
  }

  occurrences <- dplyr::bind_rows(pages)
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  readr::write_csv(occurrences, path)
  message(nrow(occurrences), " records written to ", path)
  invisible(path)
}
