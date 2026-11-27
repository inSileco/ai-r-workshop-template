# A made-up invasion whose radius grows by 10 km a year, with half a
# kilometre added and taken away in turn, so the points are close to the
# line but not on it.
range <- dplyr::tibble(
  year = 2000:2020,
  radius = 50 + 10 * (2000:2020 - 2000) + rep(c(0.5, -0.5), length.out = 21)
)

test_that("the speed of a steady invasion is its growth per year", {
  speed <- fit_speed(range)
  expect_equal(speed$speed, rep(10, 21), tolerance = 0.05)
})

test_that("the output has one row per year", {
  speed <- fit_speed(range)
  expect_named(speed, c("year", "radius", "speed"))
  expect_equal(speed$year, 2000:2020)
})
