# A small made-up set of records, with the columns of the NAS data that
# clean_occurrences() uses.
make_occurrences <- function(...) {
  defaults <- dplyr::tibble(
    key = 1,
    date = "2000-6-1",
    year = 2000,
    month = 6,
    state = "Michigan",
    huc8 = "04050001",
    huc8Name = "St. Joseph",
    decimalLatitude = 42,
    decimalLongitude = -86,
    status = "established"
  )
  changes <- dplyr::tibble(...)
  defaults <- defaults[rep(1, nrow(changes)), ]
  defaults[names(changes)] <- changes
  defaults
}

test_that("province codes are written in full", {
  occurrences <- make_occurrences(
    key = 1:4,
    decimalLatitude = 42 + 1:4 / 10,
    state = c("ON", "ONT", "QC", "Michigan")
  )
  cleaned <- clean_occurrences(occurrences)
  expect_equal(cleaned$state, c("Ontario", "Ontario", "Quebec", "Michigan"))
})

test_that("the watershed code 00000000 becomes missing", {
  occurrences <- make_occurrences(
    key = 1:2,
    decimalLatitude = 42 + 1:2 / 10,
    huc8 = c("04050001", "00000000")
  )
  cleaned <- clean_occurrences(occurrences)
  expect_equal(cleaned$huc8, c("04050001", NA))
})

test_that("excluded statuses are removed and missing statuses are kept", {
  occurrences <- make_occurrences(
    key = 1:3,
    decimalLatitude = 42 + 1:3 / 10,
    status = c("established", "failed", NA)
  )
  cleaned <- clean_occurrences(occurrences)
  expect_equal(cleaned$key, c(1, 3))
})

test_that("records outside the bounding box are removed", {
  occurrences <- make_occurrences(
    key = 1:3,
    decimalLatitude = c(42, 38, 45),
    decimalLongitude = c(-86, -90, -95)
  )
  cleaned <- clean_occurrences(occurrences)
  expect_equal(cleaned$key, 1)
})

test_that("records at the same place on the same date are kept once", {
  occurrences <- make_occurrences(
    key = 1:3,
    date = c("2000-6-1", "2000-6-1", "2000-6-2")
  )
  cleaned <- clean_occurrences(occurrences)
  expect_equal(cleaned$key, c(1, 3))
})

test_that("the output has the expected columns", {
  cleaned <- clean_occurrences(make_occurrences(key = 1))
  expect_named(
    cleaned,
    c(
      "key", "date", "year", "month", "state", "huc8", "huc8_name",
      "latitude", "longitude", "status"
    )
  )
})
