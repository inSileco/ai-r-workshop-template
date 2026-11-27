# Watershed A (area 100 pi km²) is first reached in 2000, B (300 pi km²) in
# 2002. A is recorded again in 2001, which must not add its area twice.
occurrences <- dplyr::tibble(
  basin = c("A", "A", "B"),
  basin_area = c(100, 100, 300) * pi,
  year = c(2000, 2001, 2002)
)

test_that("each watershed's area counts once, in the year it was reached", {
  range <- summarise_range(occurrences)
  expect_equal(range$new_area, c(100, 0, 300) * pi)
  expect_equal(range$area, c(100, 100, 400) * pi)
})

test_that("the radius is that of a circle of the same area", {
  range <- summarise_range(occurrences)
  expect_equal(range$radius, c(10, 10, 20))
})

test_that("every year from the first record to the last has a row", {
  expect_equal(summarise_range(occurrences)$year, 2000:2002)
})
