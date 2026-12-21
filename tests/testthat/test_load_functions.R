test_that("a substep loads only shared files and selected folders in order", {
  root <- withr::local_tempdir()
  dir.create(file.path(root, "configuration"))
  writeLines(
    c("T2:", "  root: step", "  functions: helpers"),
    file.path(root, "configuration", "config_T2.yaml")
  )
  withr::local_dir(root)
  dir.create("step/helpers/z", recursive = TRUE)
  dir.create("step/helpers/a")
  dir.create("step/helpers/z/nested")
  writeLines("order_seen <- 'root'", "step/helpers/shared.R")
  writeLines("order_seen <- c(order_seen, 'second')", "step/helpers/z/b.R")
  writeLines("order_seen <- c(order_seen, 'first')", "step/helpers/z/a.r")
  writeLines("stop('unexpected')", "step/helpers/z/nested/skip.R")
  writeLines("stop('unexpected')", "step/helpers/z/skip.txt")
  writeLines("result <- function() order_seen", "step/helpers/a/result.R")

  load_config()
  files <- load_functions("T2", c("z", "a", "z"))
  expect_equal(basename(files), c("shared.R", "a.r", "b.R", "result.R"))
  expect_equal(result(), c("root", "first", "second"))
  expect_identical(environment(result), environment())

  other <- new.env()
  load_config(envir = other)
  expect_length(load_functions("T2", envir = other), 1L)
  expect_identical(other$order_seen, "root")
  expect_null(other$result)
})

test_that("missing folders are reported before any helper is sourced", {
  root <- withr::local_tempdir()
  writeLines("stop('unexpected')", file.path(root, "shared.R"))
  config_t3 <- list(T3 = list(root = root, functions = "."))
  expect_error(
    load_functions("T3", "absent"),
    "Missing functions folder.*absent"
  )
  expect_error(load_functions("T4"), "load_config")
  expect_error(load_functions(NA_character_), "step name")
  expect_error(load_functions("T3", NA_character_), "folder names")
})
