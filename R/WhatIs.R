## N.B. The first function was created before glimpse() was working nicely for a screen reader user;
## it is somewhat redundant now, but kept for backwards compatibility

#' @title Investigate data objects
#'
#' @description Investigate an object, especially useful  at any stage in a pipe chain.
#'
#' @usage CheckIt(x, ...)
#' check_it(x, ...)
#'
#' what_is(x, ...)
#' WhatIs(x, ...)
#'
#' @param x The object to be investigated and passed out again.
#' @param ... extra parameters to be passed on.
#'
#' @details The VI() functionality returns a character vector and is not useful inside a pipe chain. In effect, WhatIs() just adds the pipe chain convenience to the VI() tool, while CheckIt() looks at the structure of the data object. The latter is perhaps more useful if you are uncertain that the pipe chain is delivering what you hoped for.
#'
#' @return These functions intentionally return (invisibly of course) the original input object so that they can be used within a pipe chain, as is commonly used by the Tidyverse.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @examples
#' require(dplyr)
#' airquality %>% CheckIt() %>% arrange(Ozone) %>% head()
#'
#' @name CheckIt
#' @rdname WhatIs
#' @aliases WhatIs what_is check_it
#' @export check_it CheckIt
CheckIt <- function(x, ...) {
  dplyr::glimpse(x)
  return(x)
}

check_it <- CheckIt


#' @export what_is WhatIs
WhatIs <- function(x, ...) {
  cat("\n")
  VI(x, ...)
  cat("\n")
  return(invisible(x))
}

what_is <- WhatIs
