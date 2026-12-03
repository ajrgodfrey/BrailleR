Require <- function(pkg) {
  pkg <- as.character(substitute(pkg))
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop(
      "Package \"",
      pkg,
      "\" is needed for this function. Please install it.",
      call. = FALSE
    )
  }
  suppressPackageStartupMessages(base::require(
    pkg,
    character.only = TRUE,
    warn.conflicts = FALSE
  ))
}
