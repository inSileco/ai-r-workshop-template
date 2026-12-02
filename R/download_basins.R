#' Download the HydroBASINS watersheds
#'
#' Downloads the HydroBASINS watersheds of the study region, prepared for the
#' workshop, to a GeoPackage file. HydroBASINS (HydroSHEDS) delineates
#' watersheds the same way in every country, so Canadian records get a
#' watershed too; level 7 has watersheds of about the size of the US HUC8
#' watersheds (median about 2,100 km² in the Great Lakes region). The file
#' holds the level 7 watersheds that touch the study region, with their
#' polygons repaired, and two columns: `HYBAS_ID` and `SUB_AREA` (km²).
#'
#' @param url Address of the prepared file.
#' @param path Path of the file to write. Its folder is created when
#'   missing.
#'
#' @return The path of the file written, invisibly.
#'
#' @examples
#' \dontrun{
#' download_basins(url = "https://.../hydrobasins_lev07_greatlakes.gpkg")
#' }
download_basins <- function(url, path = "data-raw/basins.gpkg") {
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  old <- options(timeout = max(600, getOption("timeout")))
  on.exit(options(old))
  utils::download.file(url, path, mode = "wb", quiet = TRUE)
  message("Watersheds written to ", path)
  invisible(path)
}
