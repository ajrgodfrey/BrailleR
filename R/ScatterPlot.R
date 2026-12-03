#' @title Create a standard scatter plot with a few extra elements added to the output object
#'
#' @description This function is a wrapper to the standard `plott()` function in the \pkg{graphics} package. It is tailored to generating a scatter plot, and adds detail to the stored object so that a better text description can be formulated using the `VI()` method in the \pkg{BrailleR} package. The function will become redundant once all other \pkg{BrailleR} functionality is working well with ggplot style graphics.
#'
#' @usage ScatterPlot(.data, x, y, base=FALSE, ...)
#'
#' FittedLinePlot(.data, x, y, line.col=2, base=FALSE, ...)
#'
#' @param .data the data.frame from which variables are drawn. Ignored if using base graphics.
#' @param x,y numeric variables. N.B. you must explicitly specify them by naming the arguments.
#' @param base Use base style graphics. Default is to use ggplot2 instead.
#' @param line.col colour to be used for the fitted line; col is used to modify the colour of the points.
#' @param ... additional arguments passed on to the plotting function.
#'
#' @details These wrapper functions will draw the graphics plots for a set of points. The only difference is that the fitted line is added for the FittedLinePlot()
#'
#' The original style used base graphics. Given the improved interaction of ggplot graphics for BrailleR users, the preferred style from v0.33.0 onwards was the ggplot style.
#'
#' @return Either:
#'
#' 1. An object of class scatterplot of fittedlineplot, with the addition of any calls to the main title or axis labels being explicitly stored even if a zero length character string, or
#'
#' 2. a ggplot object.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @references Godfrey, A.J.R. (2013) \sQuote{Statistical Software from a Blind Person's Perspective: R is the Best, but we can make it better}, The R Journal 5(1), pp73-79.
#'
#' @name ScatterPlot
#' @aliases FittedLinePlot plot.scatterplot plot.fittedlineplot print.scatterplot print.fittedlineplot
NULL

#' @export
ScatterPlot <- function(.data, x, y = NULL, base = FALSE, ...) {
  .Deprecated(
    msg = "ScatterPlot() is deprecated and will be removed in a future release. Please use ggplot() instead."
  )
  MC <- match.call(expand.dots = TRUE)
  if (base) {
    Out <- list()
    Out$data <- .CleanData4TwoWayPlot(x, y)
    Out$ExtraArgs <- .GrabExtraArgs(MC)
    Out$ExtraArgs$xlab <- MC$xlab <- .ifelse(
      is.null(MC$xlab),
      as.character(MC$x),
      MC$xlab
    )
    Out$ExtraArgs$ylab <- MC$ylab <- .ifelse(
      is.null(MC$ylab),
      as.character(MC$y),
      MC$ylab
    )
    Out <- .checkTextLabels(MC, Out)
    MC[[1L]] <- quote(graphics::plot)
    MC$x <- Out$data$x
    MC$y <- Out$data$y
    Out$graph <- eval(MC, envir = parent.frame())
    Out$par <- par()
    class(Out) <- "scatterplot"
    Out <- Augment(Out)
    return(invisible(Out))
  } else {
    ## do it in ggplot2
    Out <- ggplot(.data, aes(x = x, y = y)) + geom_point()
    return(Out)
  }
}


#' @export
FittedLinePlot <- function(.data, x, y, line.col = 2, base = FALSE, ...) {
  MC <- match.call(expand.dots = TRUE)
  if (base) {
    Out <- list()
    Out$data <- .CleanData4TwoWayPlot(x, y)
    Out$fittedline <- list(
      coef = coef(lm(y ~ x, data = Out$data)),
      col = line.col
    )
    Out$ExtraArgs <- .GrabExtraArgs(MC)
    Out$ExtraArgs$xlab <- MC$xlab <- .ifelse(
      is.null(MC$xlab),
      as.character(MC$x),
      MC$xlab
    )
    Out$ExtraArgs$ylab <- MC$ylab <- .ifelse(
      is.null(MC$ylab),
      as.character(MC$y),
      MC$ylab
    )
    Out <- .checkTextLabels(MC, Out)
    MC$x <- Out$data$x
    MC$y <- Out$data$y
    MC$line.col <- NULL
    Out$graph <- do.call(graphics::plot, as.list(MC[-1]))
    Out$par <- par()
    class(Out) <- c("fittedlineplot", "scatterplot")
    Out <- Augment(Out)
    do.call(abline, Out$fittedline)
    return(invisible(Out))
  } else {
    ## do it in ggplot2
    Out <- ggplot(.data, aes(x = x, y = y)) +
      geom_point() +
      geom_smooth(method = "lm", col = line.col)
    return(Out)
  }
}


#' @export plot.fittedlineplot
#' @exportS3Method plot fittedlineplot
plot.fittedlineplot <- function(x, ...) {
  x$x <- x$data$x
  x$y <- x$data$y
  Pars <- x$ExtraArgs
  if (any(class(x) == "fittedlineplot")) {
    fitline <- x$fittedline
  }
  x <- .RemoveExtraGraphPars(x)
  suppressWarnings(do.call(plot, c(x, Pars)))
  if (any(class(x) == "fittedlineplot")) {
    do.call(abline, fitline)
  }
  return(invisible(x))
}

#' @export plot.scatterplot print.fittedlineplot print.scatterplot
#' @rawNamespace S3method(plot, scatterplot)
#' @rawNamespace S3method(print, fittedlineplot)
#' @rawNamespace S3method(print, scatterplot)
plot.scatterplot <- print.fittedlineplot <- print.scatterplot <- plot.fittedlineplot

.RemoveExtraGraphPars <- function(x) {
  ToRemoveBrailleRBits <- c(
    "xTicks",
    "yTicks",
    "par",
    "GroupSummaries",
    "Continuous",
    "coef",
    "data",
    "fittedline",
    "main",
    "sub",
    "xlab",
    "ylab",
    "ExtraArgs",
    "line.col"
  )
  ToRemoveBasePar <- c("cin", "cra", "csi", "cxy", "din", "page")
  ToRemove <- c(ToRemoveBasePar, ToRemoveBrailleRBits)
  x2 <- x[setdiff(names(x), ToRemove)]
  class(x2) <- class(x)
  return(invisible(x2))
}

.GrabExtraArgs <- function(x) {
  ToRemove <- c("", "x", "y", "main", "xlab", "ylab", "sub", "line.col")
  ExtraArgs <- (as.list(x))[setdiff(names(x), ToRemove)]
  return(invisible(ExtraArgs))
}


.CleanData4TwoWayPlot <- function(x, y) {
  Ord <- order(x, y)
  return(invisible(na.omit(data.frame(x = x[Ord], y = y[Ord]))))
}


.checkTextLabels <- function(MC, Out) {
  if (length(MC$main) > 0) {
    Out$ExtraArgs$main <- as.character(MC$main)
  } else {
    Out$ExtraArgs$main <- ""
  }
  if (length(MC$sub) > 0) {
    Out$ExtraArgs$sub <- as.character(MC$sub)
  }
  if (length(MC$xlab) > 0) {
    Out$ExtraArgs$xlab <- as.character(MC$xlab)
  }
  if (length(MC$ylab) > 0) {
    Out$ExtraArgs$ylab <- as.character(MC$ylab)
  }
  return(invisible(Out))
}
