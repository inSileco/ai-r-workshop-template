# Watershed A is first reached in 2000, B in 2002, and C in 2005. A is
# recorded again in 2002 and 2003, which must not count as new watersheds.
occurrences <- dplyr::tibble(
  huc8 = c("A", "A", "A", "B", "C"),
  year = c(2000, 2002, 2003, 2002, 2005)
)

test_that("each watershed counts once, in the year it was first reached", {
  spread <- summarise_spread(occurrences)
  expect_equal(spread$new_watersheds, c(1, 0, 1, 0, 0, 1))
  expect_equal(spread$watersheds, c(1, 1, 2, 2, 2, 3))
})

test_that("every year from the first record to the last has a row", {
  spread <- summarise_spread(occurrences)
  expect_equal(spread$year, 2000:2005)
})

test_that("records with no watershed or no year are not used", {
  with_missing <- dplyr::bind_rows(
    occurrences,
    dplyr::tibble(huc8 = c(NA, "D"), year = c(1990, NA))
  )
  expect_equal(summarise_spread(with_missing), summarise_spread(occurrences))
})

test_that("the output has the expected columns", {
  expect_named(
    summarise_spread(occurrences),
    c("year", "new_watersheds", "watersheds")
  )
})

test_that("the watershed column can be chosen", {
  by_basin <- dplyr::rename(occurrences, basin = huc8)
  expect_equal(
    summarise_spread(by_basin, unit = "basin"),
    summarise_spread(occurrences)
  )
})
