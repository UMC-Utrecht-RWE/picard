#######################
# Logging wrapper tests
#######################

testthat::test_that("each log wrapper writes at its own level", {
  log_dir <- withr::local_tempdir()
  withr::defer(picard:::.reset_logger_manager_instance())
  lm <- picard::logger_manager
  lm$configure(log_dir = log_dir)

  picard::log_trace("msg trace")
  picard::log_debug("msg debug")
  picard::log_info("msg info")
  picard::log_success("msg success")
  picard::log_warn("msg warn")
  picard::log_error("msg error")
  picard::log_fatal("msg fatal")

  lines <- base::readLines(lm$global_log_file, warn = FALSE)
  levels <- c("TRACE", "DEBUG", "INFO", "SUCCESS", "WARN", "ERROR", "FATAL")
  for (level in levels) {
    msg <- paste("msg", tolower(level))
    testthat::expect_true(
      any(grepl(level, lines, fixed = TRUE) & grepl(msg, lines, fixed = TRUE)),
      info = level
    )
  }
})

testthat::test_that("script logging helpers reject a non-environment envir", {
  testthat::expect_error(
    picard::start_script_logging("x", envir = "not an env"),
    "envir must be an environment"
  )
  testthat::expect_error(
    picard::stop_script_logging(envir = list()),
    "envir must be an environment"
  )
})

testthat::test_that("start_script_logging names an unnamed script", {
  log_dir <- withr::local_tempdir()
  withr::defer(picard:::.reset_logger_manager_instance())
  lm <- picard::logger_manager
  lm$configure(log_dir = log_dir)

  env <- new.env()
  started <- picard::start_script_logging(envir = env)

  testthat::expect_true(started)
  testthat::expect_true(env$.picard_script_logging_owner)
  testthat::expect_type(lm$current_script, "character")
  testthat::expect_true(nzchar(lm$current_script))

  testthat::expect_true(picard::stop_script_logging(envir = env))
})

testthat::test_that("script logging without print capture still ends the script", {
  log_dir <- withr::local_tempdir()
  withr::defer(picard:::.reset_logger_manager_instance())
  lm <- picard::logger_manager
  lm$configure(log_dir = log_dir)

  env <- new.env()
  started <- picard::start_script_logging(
    "no-capture",
    capture_prints = FALSE,
    envir = env
  )

  testthat::expect_true(started)
  testthat::expect_true(env$.picard_script_logging_owner)
  testthat::expect_true(picard::stop_script_logging(envir = env))
  testthat::expect_null(lm$current_script)

  lines <- base::readLines(lm$global_log_file, warn = FALSE)
  testthat::expect_true(any(grepl("Script ended: no-capture", lines)))
})
