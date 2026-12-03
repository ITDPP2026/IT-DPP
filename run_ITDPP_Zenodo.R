
panel_path <- NULL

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

run_zenodo <- function(panel_path = NULL) {
  ensure_itdpp()
  if (is.null(panel_path)) {
    message("Select the drug-pair panel (e.g. cpanel.txt).")
    panel_path <- file.choose()
  }
  panel_path <- normalizePath(panel_path, winslash = "/", mustWork = TRUE)
  input_dir <- dirname(panel_path)
  results_root <- file.path(input_dir, "ITDPP_results")
  output_dir <- tempfile("zenodo_", tmpdir = results_root)
  message("Running Zenodo analysis. Results will be saved in: ", output_dir)
  ITDPP::run_itdpp(
    mode = "zenodo",
    input_dir = input_dir,
    panel_file = panel_path,
    output_dir = output_dir,
    opposite_only = TRUE,
    patient_analysis = TRUE
  )
  message("Analysis complete. Results: ", output_dir)
  invisible(output_dir)
}

run_zenodo(panel_path)
