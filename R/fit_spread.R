#' Fit a logistic growth model to the spread
#'
#' Fits a logistic curve to the number of watersheds reached by the end of
#' each year, by nonlinear least squares ([stats::nls()]) with the
#' self-starting model [stats::SSlogis()], which finds its own starting
#' values. The curve is
#'
#' `watersheds = asym / (1 + exp((xmid - year) / scal))`
#'
#' where `asym` is the number of watersheds at which the spread levels off,
#' `xmid` the year the spread was fastest, and `scal` the number of years over
#' which the curve rises; the growth rate is `1 / scal`.
#'
#' The cumulative counts of successive years are not independent, so the
#' standard errors are too small and should not be read as the uncertainty of
#' the estimates.
#'
#' @param spread A data frame with the columns `year` and `watersheds`, as
#'   returned by [summarise_spread()].
#'
#' @return A data frame with one row per parameter (`asym`, `xmid`, `scal`)
#'   and the columns `parameter`, `estimate`, and `std_error`.
#'
#' @examples
#' \dontrun{
#' fit_spread(spread)
#' }
fit_spread <- function(spread) {
  model <- stats::nls(
    watersheds ~ stats::SSlogis(year, asym, xmid, scal),
    data = spread
  )
  estimates <- summary(model)$coefficients

  dplyr::tibble(
    parameter = rownames(estimates),
    estimate = estimates[, "Estimate"],
    std_error = estimates[, "Std. Error"]
  )
}
