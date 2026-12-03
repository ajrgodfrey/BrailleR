#' @title create a dotplot using stripchart
#'
#' @description A method for creating dotplots. The functions call the `stripchart` command from the \pkg{graphics} package and assign the output to have the class `dotplot`.
#'
#' @usage dotplot(x, ...)
#'
#' \method{dotplot}{formula}(x, ...)
#'
#' @param x a vector or formula, where the right hand side of the formula is a factor.
#' @param ... other graphical parameters including those passed to `title`.
#'
#' @details This function was created as a result of being unable to assign all graphical parameters that are created when a formula is used in `stripchart`. Users not intending to use the `VI` method should use `stripchart` instead.
#'
#' @return An object of class dotplot. This class is just a placeholder for the contents of the object used to create a boxplot which would otherwise not be stored in a usable format. The class is not intended for the user; it is a tool that enables the BrailleR package to deliver a readable text version of the plot.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @seealso This function is dependent on the [`stripchart`][graphics::stripchart] function from the \pkg{graphics} package. Consult its help page for more information.
#'
#' @examples
#' VI(with(airquality, dotplot(Ozone~Month)))
#'
#' @name dotplot
#' @aliases dotplot.default dotplot.formula
#' @export
dotplot <- function(x, ...) {
  UseMethod("dotplot")
}

#' @export dotplot.default
#' @exportS3Method dotplot default
dotplot.default <-
  function(x, ...) {
    .NotBaseRWarning("The dotplot command is a wrapper for stripchart,")
    MC <- match.call(expand.dots = TRUE)
    MC[[1L]] <- quote(graphics::stripchart)
    names(MC)[2] <- ""
    Out <- eval(MC, parent.frame())
    if (length(MC$vertical) > 0) {
      Out$vertical <- as.logical(MC$vertical)
    } else {
      Out$vertical <- FALSE
    }
    Out$vals <- list(sort(x))
    Out$main <- as.character(MC$main)
    # then overwrite if user has specified (even if in error)
    if (length(MC$group.names) > 0) {
      Out$group.names <- as.character(MC$group.names)
    }
    if (length(MC$dlab) > 0) {
      Out$dlab <- as.character(MC$dlab)
    }
    if (length(MC$glab) > 0) {
      Out$glab <- as.character(MC$glab)
    }
    if (length(MC$xlab) > 0) {
      Out$xlab <- as.character(MC$xlab)
    }
    if (length(MC$ylab) > 0) {
      Out$ylab <- as.character(MC$ylab)
    }
    Out$call <- MC
    class(Out) <- "dotplot"
    Out <- Augment(Out)
    return(invisible(Out))
  }


#' @export dotplot.formula
#' @exportS3Method dotplot formula
dotplot.formula <-
  function(x, ...) {
    .NotBaseRWarning("The dotplot command is a wrapper for stripchart,")
    MC <- match.call(expand.dots = TRUE)
    MC[[1L]] <- quote(graphics::stripchart)
    names(MC)[2] <- ""
    Out <- eval(MC, parent.frame())
    if (length(MC$vertical) > 0) {
      Out$vertical <- as.logical(MC$vertical)
    } else {
      Out$vertical <- FALSE
    }
    Temp <- aggregate(x, FUN = sort)
    Out$vals <- Temp[[2]]
    names(Out$vals) <- Temp[[1]]
    # formula assigns glab which is old school
    Out$main <- as.character(MC$main)
    # then overwrite if user has specified (even if in error)
    if (length(MC$group.names) > 0) {
      Out$group.names <- as.character(MC$group.names)
    }
    if (length(MC$dlab) > 0) {
      Out$dlab <- as.character(MC$dlab)
    }
    if (length(MC$glab) > 0) {
      Out$glab <- as.character(MC$glab)
    }
    if (length(MC$xlab) > 0) {
      Out$xlab <- as.character(MC$xlab)
    }
    if (length(MC$ylab) > 0) {
      Out$ylab <- as.character(MC$ylab)
    }
    Out$call <- MC
    class(Out) <- "dotplot"
    Out <- Augment(Out)
    return(invisible(Out))
  }
