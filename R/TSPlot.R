#' @title Create a standard time series plot with a few extra elements added to the output object
#'
#' @description This function has been deprecated. This function is a wrapper to the standard `plott()` function in the \pkg{graphics} package. It is tailored to generating a time series plot, and adds detail to the stored object so that a better text description can be formulated using the `VI()` method in the \pkg{BrailleR} package. The function will become redundant once all other \pkg{BrailleR} functionality is working well with ggplot style graphics.
#'
#' @usage TimeSeriesPlot(.data, x, time=NULL, base=FALSE, ...)
#'
#' @param .data the data.frame from which variables are drawn. Ignored if using base graphics.
#' @param x a numeric variable. N.B. when using base or non ts data you must explicitly specify them by naming this argument.
#' @param base Use base style graphics. Default is to use ggplot2 instead.
#' @param time a numeric or date variable. Only used by ggplot. This will be the values plotted along the x axis. If it is left at `NULL` then the x axis will be a sequence from 1 to `length(x)`
#' @param ... additional arguments passed on to the plotting function.
#'
#' @details This function was originally designed to be a wrapper that would draw the base graphics plot for a time series. The saved object can be plotted later with a call to `plot`.
#'
#' From v0.33.0 onwards, the function can complete the original intention, but the ggplot2 package's improved  interaction with BrailleR means this is the now the preferred style of plot. This plot wont be plotted by default so you need to expressly call the plot or print method.
#'
#' @return Either:
#'
#' 1. An object of class tsplot, with the addition of any calls to the main title or axis labels being explicitly stored even if a zero length character string, or
#'
#' 2. A ggplot object.
#'
#' @author A. Jonathan R. Godfrey and James A. Thompson
#'
#' @references Godfrey, A.J.R. (2013) \sQuote{Statistical Software from a Blind Person's Perspective: R is the Best, but we can make it better}, The R Journal 5(1), pp73-79.
#'
#' @examples
#' if(require(ggplot2)){
#'    basic = TimeSeriesPlot(airquality, x=airquality$Temp)
#'    basic
#'    # ts data
#'    withTitle = TimeSeriesPlot(UKDriverDeaths,
#'     main = "UK driver deaths",
#'     sub = "For the month Januaray")
#'    withTitle
#'    withLabs = TimeSeriesPlot(sunspots, ylab="Number of spots", xlab="Year")
#'    withLabs
#' }
#'
#' @name TSPlot
#' @aliases NULL TimeSeriesPlot plot.tsplot print.tsplot
NULL

#' @export
TimeSeriesPlot <- function(.data, x, time = NULL, base = FALSE, ...) {
  .Deprecated(
    msg = "TSPlot() is deprecated and will be removed in a future release. Please use ggplot() instead."
  )
  Out <- list()
  MC <- match.call(expand.dots = TRUE)
  if (base) {
    Out <- list(x = as.ts(x))
    MC$ylab <- ifelse(is.null(MC$ylab), as.character(MC$x), MC$ylab)
    MC[[1L]] <- quote(graphics::plot)
    MC$x <- Out$x

    Out$graph <- eval(MC, envir = parent.frame())

    Out$par <- par()
    class(Out) <- "tsplot"
    if (length(MC$main) > 0) {
      Out$main <- as.character(MC$main)
    } else {
      Out$main <- ""
    }
    if (length(MC$sub) > 0) {
      Out$sub <- as.character(MC$sub)
    }
    if (length(MC$xlab) > 0) {
      Out$xlab <- as.character(MC$xlab)
    } else {
      Out$xlab <- "Time"
    }
    if (length(MC$ylab) > 0) {
      Out$ylab <- as.character(MC$ylab)
    }
    Out <- Augment(Out)
  } else {
    ## do it in ggplot2
    MC$ylab <- ifelse(
      is.null(MC$ylab),
      tail(strsplit(as.character(MC$x), "$"), n = 1),
      MC$ylab
    )
    if (length(MC$sub) > 0) {
      Out$sub <- as.character(MC$sub)
    }
    if (length(MC$xlab) > 0) {
      Out$xlab <- as.character(MC$xlab)
    } else {
      Out$xlab <- "Time"
    }
    if (length(MC$ylab) > 0) {
      Out$ylab <- as.character(MC$ylab)
    }
    if (length(MC$main) > 0) {
      Out$main <- as.character(MC$main)
    }

    #Special care has to be taken if it is a dataframe
    if (is.ts(.data)) {
      #Sort out data frame
      .data <- data.frame(Y = as.matrix(.data), date = time(.data))
      time <- .data$date
      x <- .data$Y
      #Get correct ylab
      Out$ylab <- ifelse(is.null(MC$ylab[[1]]), deparse(MC$.data), MC$ylab)
    } else if (!is.data.frame(.data)) {
      x <- .data
      .data <- data.frame(x = x)
    }

    if (is.null(time)) {
      time <- seq_along(x)
    }

    Out <- ggplot(.data, aes(y = x, x = time)) +
      geom_line() +
      ylab(Out$ylab) +
      xlab(Out$xlab) +
      labs(title = Out$main, subtitle = Out$sub)
  }
  return(invisible(Out))
}

#' @export plot.tsplot
#' @exportS3Method plot tsplot
plot.tsplot <- function(x, ...) {
  x <- .RemoveExtraGraphPars(x) # see ScatterPlot.R for this function
  suppressWarnings(do.call(plot, x))
  return(invisible(x))
}

#' @export print.tsplot
#' @exportS3Method print tsplot
print.tsplot <- plot.tsplot
