#' Estimate the speed of the invasion each year
#'
#' Fits a smooth curve to the radius of the area occupied each year, with a
#' generalized additive model ([mgcv::gam()], smoothness chosen by REML), and
#' takes its slope at each year as the speed of the invasion. The slope is
#' computed by finite difference: the change in the fitted radius over
#' `step` years, divided by `step`.
#'
#' @param range A data frame with the columns `year` and `radius`, as
#'   returned by [summarise_range()].
#' @param step The small interval, in years, over which the slope is
#'   computed.
#'
#' @return A data frame with one row per year and the columns `year`,
#'   `radius` (the fitted radius, km), and `speed` (km per year).
#'
#' @examples
#' \dontrun{
#' fit_speed(range)
#' }
fit_speed <- function(range, step = 0.01) {
  model <- mgcv::gam(radius ~ s(year), data = range, method = "REML")
  now <- stats::predict(model, newdata = data.frame(year = range$year))
  later <- stats::predict(model, newdata = data.frame(year = range$year + step))

  dplyr::tibble(
    year = range$year,
    radius = as.numeric(now),
    speed = as.numeric((later - now) / step)
  )
}
