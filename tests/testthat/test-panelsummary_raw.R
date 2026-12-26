fixest::setFixest_nthreads(1)

test_that("panelsummary_raw returns a data.frame, not other object", {
  ols_1 <- lm(mpg ~ hp + cyl, data = mtcars)
  ols_2 <- lm(mpg ~ hp + cyl, data = mtcars)
  table <- panelsummary::panelsummary_raw(ols_1, ols_2)
  expect_equal(class(table), "data.frame")
})


test_that("panelsummary_raw returns a data.frame, not other object when using lists as inputs", {
  ols_1 <- lm(mpg ~ hp + cyl, data = mtcars)
  ols_2 <- lm(mpg ~ hp + cyl, data = mtcars)
  table <- panelsummary::panelsummary_raw(list(ols_1, ols_1), ols_2)
  expect_equal(class(table), "data.frame")
})


test_that("panelsummary_raw does not generate an error when ran with other arguments", {
  skip_on_cran()
  ols_1 <- mtcars |> fixest::feols(mpg ~  cyl | gear + carb, cluster = ~hp, nthreads = 1)
  expect_error(panelsummary::panelsummary_raw(ols_1, ols_1,
                                              mean_dependent = T,
                                              stars = "econ"), regexp = NA)
})

test_that("panelsummary_raw includes mean of dependent variable with fixest_multi (csw0)", {
  skip_on_cran()
  multi_mpg <- mtcars |> fixest::feols(mpg ~ cyl | csw0(gear, carb), nthreads = 1)
  multi_disp <- mtcars |> fixest::feols(disp ~ cyl | csw0(gear, carb), nthreads = 1)

  tbl <- panelsummary::panelsummary_raw(multi_mpg, multi_disp, mean_dependent = TRUE)
  mean_rows <- tbl[tbl$term == "Mean of Dependent Variable", , drop = FALSE]

  expect_equal(nrow(mean_rows), 2)

  expected_mpg <- sapply(as.list(multi_mpg), function(m) {
    sprintf("%.3f", mean(mtcars$mpg[fixest::obs(m)]))
  })
  expected_disp <- sapply(as.list(multi_disp), function(m) {
    sprintf("%.3f", mean(mtcars$disp[fixest::obs(m)]))
  })

  expect_equal(unname(unlist(mean_rows[1, -1])), unname(expected_mpg))
  expect_equal(unname(unlist(mean_rows[2, -1])), unname(expected_disp))
})
