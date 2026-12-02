# Two made-up square watersheds side by side: 1 from longitude 0 to 1, and 2
# from 1 to 2, both from latitude 0 to 1.
square <- function(xmin) {
  sf::st_polygon(list(rbind(
    c(xmin, 0), c(xmin + 1, 0), c(xmin + 1, 1), c(xmin, 1), c(xmin, 0)
  )))
}
basins <- sf::st_sf(
  HYBAS_ID = c(1, 2),
  SUB_AREA = c(100, 300),
  geometry = sf::st_sfc(square(0), square(1), crs = 4326)
)

# One record in each watershed, and one outside both.
occurrences <- dplyr::tibble(
  key = 1:3,
  year = 2000,
  longitude = c(0.5, 1.5, 3.5),
  latitude = 0.5
)

test_that("each record gets the identifier and area of its watershed", {
  assigned <- suppressMessages(assign_basins(occurrences, basins))
  expect_equal(assigned$basin, c("1", "2"))
  expect_equal(assigned$basin_area, c(100, 300))
})

test_that("records outside any watershed are removed and counted", {
  expect_message(
    assigned <- assign_basins(occurrences, basins),
    "1 records outside any watershed removed"
  )
  expect_equal(assigned$key, 1:2)
})

test_that("the records keep their coordinates and other columns", {
  assigned <- suppressMessages(assign_basins(occurrences, basins))
  expect_named(
    assigned,
    c("key", "year", "longitude", "latitude", "basin", "basin_area")
  )
})
