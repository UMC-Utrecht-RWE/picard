#' Load helper functions for a pipeline substep
#'
#' Call after [load_config()]. For example, step `"T2"` uses the `root` and
#' `functions` entries of `config_t2$T2`. Shared R files directly in that
#' directory are sourced first, followed by the requested subfolders in order.
#' Files within each folder are loaded alphabetically, without recursion.
#'
#' @param step Step name as written in the configuration, e.g. `"T2"`.
#' @param folders Names of subfolders under the step's functions directory.
#'   Omit to load only the shared files.
#' @param envir Environment containing the loaded configuration and receiving
#'   the helpers. Defaults to the calling substep.
#' @return The paths sourced, invisibly.
#' @export
#' @examples
#' \dontrun{
#' picard::load_config()
#' picard::load_functions("T2", c("persons", "process_persons"))
#' }
load_functions <- function(
  step,
  folders = character(),
  envir = parent.frame()
) {
  if (
    !is.character(step) || length(step) != 1L || is.na(step) || !nzchar(step)
  ) {
    stop("Provide one step name, e.g. 'T2'.")
  }
  if (!is.character(folders) || anyNA(folders) || any(!nzchar(folders))) {
    stop("Provide folder names as a character vector.")
  }

  config_name <- paste0("config_", tolower(step))
  config <- get0(config_name, envir = envir, inherits = FALSE)
  paths <- config[[step]]
  if (is.null(paths$root) || is.null(paths$functions)) {
    stop(
      "Expected root and functions in ",
      config_name,
      "$",
      step,
      ". Call picard::load_config() first."
    )
  }

  root <- file.path(paths$root, paths$functions)
  dirs <- c(root, file.path(root, unique(folders)))
  missing <- dirs[!dir.exists(dirs)]
  if (length(missing)) {
    stop("Missing functions folder for ", step, ": ", toString(missing))
  }

  files <- character()
  for (dir in dirs) {
    scripts <- list.files(dir, pattern = "\\.[Rr]$", full.names = TRUE)
    for (script in scripts) {
      source(script, local = envir)
    }
    files <- c(files, scripts)
  }
  invisible(files)
}
