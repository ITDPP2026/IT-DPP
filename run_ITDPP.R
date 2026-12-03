
mode <- "choose"
input_dir <- "D:/ITDPP/input"
panel_name <- "cpanel.txt"
sensitivity_name <- "sensitivity.rds"
cell_types_name <- "cell_types.rds"
profile_name <- "min_Shannon_source.csv"
results_root <- file.path(getwd(), "ITDPP_results")

ensure_itdpp <- function() {
  minimum <- c("data.table" = "0.0", "ggplot2" = "3.4.0")
  if (!("bytes" %in% names(formals(tools::md5sum))))
    minimum <- c(minimum, digest = "0.0")
  needs_install <- vapply(names(minimum), function(pkg) {
    !nzchar(system.file(package = pkg)) ||
      utils::packageVersion(pkg) < package_version(minimum[[pkg]])
  }, logical(1))
  if (any(needs_install)) {
    utils::install.packages(names(minimum)[needs_install],
                            repos = "https://cloud.r-project.org")
  }
  correct_version <- function() {
    nzchar(system.file(package = "ITDPP")) &&
      as.character(utils::packageVersion("ITDPP")) == "0.3.7"
  }
  if (!correct_version()) {
    if (.Platform$OS.type != "windows" || .Machine$sizeof.pointer != 8L)
      stop("Installing this ZIP requires 64-bit R on Windows.")
    if ("ITDPP" %in% loadedNamespaces())
      stop("Restart R and source this script again to install ITDPP 0.3.7.")
    message("Select the Windows package ITDPP_0.3.7.zip.")
    archive <- file.choose()
    con <- unz(archive, "ITDPP/DESCRIPTION")
    desc <- tryCatch(read.dcf(con, fields = c("Package", "Version")),
                     finally = close(con))
    if (!identical(as.character(desc[1, ]), c("ITDPP", "0.3.7")))
      stop("Select the ITDPP 0.3.7 package ZIP.")
    utils::install.packages(archive, repos = NULL, type = "win.binary")
    if (!correct_version()) stop("ITDPP 0.3.7 installation did not complete.")
  }
}

run_analysis <- function(mode, input_dir, results_root, panel_name,
                         sensitivity_name, cell_types_name, profile_name) {
  modes <- c("zenodo", "prepared")
  if (identical(mode, "choose")) {
    if (!interactive()) stop('Set mode to "zenodo" or "prepared" for Rscript.')
    choice <- utils::menu(c("Zenodo (your panel + download nine patient files)",
                            "Prepared spot tables (your panel + sensitivity, cell types and mapping)"),
                          title = "Choose an IT-DPP analysis")
    if (choice == 0L) return(invisible(NULL))
    mode <- modes[choice]
  }
  mode <- match.arg(mode, modes)
  required_path <- function(name) {
    path <- file.path(input_dir, name)
    if (!file.exists(path)) stop("Missing input file: ", path, call. = FALSE)
    normalizePath(path, winslash = "/")
  }
  args <- list(mode = mode, opposite_only = TRUE,
               panel_file = required_path(panel_name),
               input_dir = normalizePath(input_dir, winslash = "/"))
  if (mode == "prepared") {
    args$sensitivity_file <- required_path(sensitivity_name)
    args$cell_types_file <- required_path(cell_types_name)
    args$profile_file <- required_path(profile_name)
  }
  ensure_itdpp()
  if (!dir.exists(results_root) &&
      !dir.create(results_root, recursive = TRUE, showWarnings = FALSE))
    stop("Cannot create results directory: ", results_root)
  args$output_dir <- tempfile(paste0(mode, "_"), tmpdir = results_root)
  do.call(ITDPP::run_itdpp, args)
  message("Results: ", normalizePath(args$output_dir, winslash = "/"))
  invisible(args$output_dir)
}

run_analysis(mode, input_dir, results_root, panel_name, sensitivity_name,
             cell_types_name, profile_name)
