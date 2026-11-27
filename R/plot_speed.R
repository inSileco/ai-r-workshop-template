#' Plot the speed of the invasion
#'
#' Plots the speed of the invasion each year, as estimated by [fit_speed()].
#'
#' @param speed A data frame with the columns `year` and `speed`, as returned
#'   by [fit_speed()].
#'
#' @return A ggplot object.
#'
#' @examples
#' \dontrun{
#' plot_speed(speed)
#' }
plot_speed <- function(speed) {
  ggplot2::ggplot(speed, ggplot2::aes(year, speed)) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::geom_point(size = 1.5) +
    ggplot2::labs(x = "Year", y = "Speed of the invasion (km per year)") +
    ggplot2::theme_minimal(base_size = 12)
}
