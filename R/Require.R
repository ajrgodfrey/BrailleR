#' @title Load a package by installing it if necessary
#'
#' @description It is easier to run a script if we know the packages will be installed if this additional step is necessary.
#' Installation uses the RStudio mirror of CRAN.
#'
#' @usage Require(pkg)
#'
#' @param pkg the package to be loaded/installed.
#'
#' @return logical: to say that the package has been successfully loaded (invisible)
#'
#' @author A. Jonathan R. Godfrey
#'
#' @seealso require from the base package
#'
#' @name Require
#' @export
Require <- function(pkg) {
  pkg <- as.character(substitute(pkg))
  if (
    !suppressPackageStartupMessages(base::require(
      pkg,
      character.only = TRUE,
      warn.conflicts = FALSE
    ))
  ) {
    utils::chooseCRANmirror(ind = 1)
    utils::install.packages(pkg)
  }
  suppressPackageStartupMessages(base::require(
    pkg,
    character.only = TRUE,
    warn.conflicts = FALSE
  ))
}
