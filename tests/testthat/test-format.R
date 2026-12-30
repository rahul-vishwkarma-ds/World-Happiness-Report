# Numbers as text.

test_that("numbers are rounded without the noise of the last digits", {
  expect_identical(number(10.75 - 1e-14, 1), "10.8")
  expect_identical(number(c(2, -4.26), 1), c("2.0", "\u22124.3"))
  expect_identical(number(0.4, 0), "0")
  expect_identical(number(-0.003), "0.00")
})

test_that("an interval is written behind its estimate", {
  rows <- data.frame(estimate = c(0.7643, -0.382), low = c(0.689, -0.5118), high = c(0.8233, -0.2352))
  expect_identical(interval(rows), c("0.76 (0.69 to 0.82)", "\u22120.38 (\u22120.51 to \u22120.24)"))
})
