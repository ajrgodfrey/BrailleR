#' @title add additional detail to the stored object for a graph
#'
#' @description Creates the necessary details that feed into the text descriptions in the VI() function and into the descriptions used in the accessible online versions of the graphs.
#'
#' @usage Augment(x)
#'
#' @param x a graph object for which a method exists, or the current graphics device if set to NULL.
#'
#' @details Ought to be treated as an internal function and not used interactively.
#'
#' @return The input object is returned with additions to the object. This does not break the S3 class.
#'
#' @author A. Jonathan R. Godfrey and Volker Sorge
#'
#' @examples
#' x=rnorm(1000)
#' MyHist=Augment(hist(x))
#' MyHist
#'
#' @name AugmentMethod
#' @aliases NULL Augment Augment.default Augment.Augmented Augment.boxplot Augment.dotplot Augment.eulerr Augment.gg Augment.ggplot Augment.histogram Augment.scatterplot Augment.tsplot .Augment .AugmentGrid
#' @export
Augment <- function(x) {
  UseMethod("Augment")
}

#' @export Augment.default
#' @exportS3Method Augment default
Augment.default <-
  function(x) {
    .NothingDoneGraph()
    return(invisible(x))
  }

#' @export Augment.Augmented
#' @exportS3Method Augment Augmented
Augment.Augmented <-
  function(x) {
    return(invisible(x))
  }

#' @export Augment.boxplot
#' @exportS3Method Augment boxplot
Augment.boxplot <- function(x) {
  x <- .AugmentBase(x)
  x$NBox <- length(x$n)
  x$VarGroup <- .Ifelse(x$NBox > 1, 'group', 'variable')
  x$VarGroupUpp <- .Ifelse(x$NBox > 1, 'Group', 'This variable')
  x$IsAre <- .Ifelse(x$NBox > 1, 'are', 'is')
  x$Boxplots <- .Ifelse(x$NBox > 1, paste(x$NBox, 'boxplots'), 'a boxplot')
  x$VertHorz <- .Ifelse(x$horizontal, 'horizontally', 'vertically')
  ##vs This should be done when one actually wants to use the names
  ##
  ## if (x$NBox > 1) {
  ##     x$names = paste0('"', x$names, '"')
  ## } else {
  ##   x$names = NULL
  ## }
  return(invisible(x))
}

#' @export Augment.dotplot
#' @exportS3Method Augment dotplot
Augment.dotplot <- function(x) {
  x <- .AugmentBase(x)
  x$NPlot <- length(x$vals)
  x$VarGroup <- .Ifelse(x$NPlot > 1, 'group', 'variable')
  x$VarGroupUpp <- .Ifelse(x$NPlot > 1, 'Group', 'This variable')
  x$IsAre <- .Ifelse(x$NPlot > 1, 'are', 'is')
  x$dotplots <- .Ifelse(x$NPlot > 1, paste(x$NPlot, 'dotplots'), 'a dotplot')
  x$VertHorz <- .Ifelse(x$vertical, 'vertically', 'horizontally')
  return(invisible(x))
}

#' @export Augment.eulerr
#' @exportS3Method Augment eulerr
Augment.eulerr <-
  function(x) {
    X <- x[["coefficients"]][, 1L]
    Y <- x[["coefficients"]][, 2L]
    r <- x[["coefficients"]][, 3L]

    x$TextPositions <- list(x = X, y = Y)
    return(invisible(x))
  }


#' @export Augment.gg Augment.ggplot
#' @rawNamespace S3method(Augment, ggplot)
#' @rawNamespace S3method(Augment, gg)
Augment.gg <- Augment.ggplot <- function(x) {
  x$ExtraArgs$main <- .Ifelse(is.null(x$labels$title), "", x$labels$title)
  x$ExtraArgs$sub <- .Ifelse(is.null(x$labels$subtitle), "", x$labels$subtitle)
  x$ExtraArgs$xlab <- .Ifelse(is.null(x$labels$x), "", x$labels$x)
  x$ExtraArgs$ylab <- .Ifelse(is.null(x$labels$y), "", x$labels$y)
  class(x) <- c(class(x), "Augmented") # order change here means updates are possible using functions in UpdateGraphs.R
  return(invisible(x))
}


#' @export Augment.histogram
#' @exportS3Method Augment histogram
Augment.histogram <- function(x) {
  x$ExtraArgs$main <- if (is.null(x$ExtraArgs$main)) {
    paste("Histogram of", x$xname)
  } else {
    x$ExtraArgs$main
  }
  x$ExtraArgs$xlab <- if (is.null(x$ExtraArgs$xlab)) {
    x$xname
  } else {
    x$ExtraArgs$xlab
  }
  x$ExtraArgs$ylab <- if (is.null(x$ExtraArgs$ylab)) {
    "Frequency"
  } else {
    x$ExtraArgs$ylab
  }
  x$NBars <- length(x$counts)
  x <- .AugmentBase(x)
  return(invisible(x))
}

#' @export Augment.scatterplot
#' @exportS3Method Augment scatterplot
Augment.scatterplot <-
  function(x) {
    x <- .AugmentBase(x)

    VLength <- nrow(x$data)
    NBreaks <- 6 #specified as something from 6 to 10 depending on how many obs there are.
    Breaks <- round(seq(0, VLength, length.out = NBreaks + 1), 0)
    BinEnds <- Breaks[-1]
    BinStarts <- Breaks[-(NBreaks + 1)] + 1 # not overlapping
    POI <- list(
      MeanX = 0,
      MedianX = 0,
      MinX = 0,
      MaxX = 0,
      SDX = 0,
      MeanY = 0,
      MedianY = 0,
      MinY = 0,
      MaxY = 0,
      SDY = 0,
      CorXY = 0,
      N = 0
    ) # and whatever else we like
    for (i in 1:NBreaks) {
      POI$MeanX[i] <- mean(x$data[BinStarts[i]:BinEnds[i], "x"])
      POI$MeanY[i] <- mean(x$data[BinStarts[i]:BinEnds[i], "y"])
      POI$MedianX[i] <- median(x$data[BinStarts[i]:BinEnds[i], "x"])
      POI$MedianY[i] <- median(x$data[BinStarts[i]:BinEnds[i], "y"])
      POI$MinX[i] <- min(x$data[BinStarts[i]:BinEnds[i], "x"])
      POI$MinY[i] <- min(x$data[BinStarts[i]:BinEnds[i], "y"])
      POI$MaxX[i] <- max(x$data[BinStarts[i]:BinEnds[i], "x"])
      POI$MaxY[i] <- max(x$data[BinStarts[i]:BinEnds[i], "y"])
      POI$SDX[i] <- sd(x$data[BinStarts[i]:BinEnds[i], "x"])
      POI$SDY[i] <- sd(x$data[BinStarts[i]:BinEnds[i], "y"])
      POI$N[i] <- nrow(x$data[BinStarts[i]:BinEnds[i], ])
      POI$CorXY[i] <- cor(
        x$data[BinStarts[i]:BinEnds[i], "x"],
        x$data[BinStarts[i]:BinEnds[i], "y"]
      )
    }
    x$GroupSummaries <- POI
    return(invisible(x))
  }


#' @export Augment.tsplot
#' @exportS3Method Augment tsplot
Augment.tsplot <-
  function(x) {
    x$ExtraArgs$xlab <- if (is.null(x$ExtraArgs$xlab)) {
      "Time"
    } else {
      x$ExtraArgs$xlab
    }
    x <- .AugmentBase(x)
    series <- x[[1]]
    if (is.na(match(NA, series))) {
      x$GroupSummaries <- .TsSplitEqual(series, breaks = 10)
      x$Continuous <- TRUE
    } else {
      x$GroupSummaries <- .TsSplitDiscont(series)
      x$Continuous <- FALSE
    }
    return(invisible(x))
  }

.TsSplitDiscont <- function(series) {
  POI <- list(Mean = vector(), Median = vector(), SD = vector(), N = vector())
  current <- vector()
  for (i in seq_along(series)) {
    if (!is.na(series[i])) {
      current <- append(current, series[i])
      next
    }
    if (length(current) > 0) {
      POI <- .TsSumSegment(POI, current)
      current <- vector()
    }
  }
  if (length(current) > 0) {
    POI <- .TsSumSegment(POI, current)
  }
}

.TsSumSegment <- function(poi, segment, position = length(poi$N) + 1) {
  poi$Mean[position] <- mean(segment, na.rm = TRUE)
  poi$Median[position] <- median(segment, na.rm = TRUE)
  poi$SD[position] <- sd(segment, na.rm = TRUE)
  poi$N[position] <- sum(!is.na(segment))
  return(invisible(poi))
}

.TsSplitEqual <- function(series, breaks = 10) {
  NBreaks <- 10 #specified as something from 6 to 10 depending on how many obs there are.
  VLength <- length(series)
  Breaks <- round(seq(0, VLength, length.out = NBreaks + 1), 0)
  BinEnds <- Breaks[-1]
  BinStarts <- Breaks[-(NBreaks + 1)] + 1 # not overlapping
  POI <- list(Mean = 0, Median = 0, SD = 0, N = 0) # and whatever else we like
  for (i in 1:NBreaks) {
    POI <- .TsSumSegment(POI, series[BinStarts[i]:BinEnds[i]], i)
  }
  return(invisible(POI))
}


.AugmentBase <- function(x) {
  x$par$xaxp <- par()$xaxp
  x$par$yaxp <- par()$yaxp
  x$xTicks <- seq(x$par$xaxp[1], x$par$xaxp[2], length.out = x$par$xaxp[3] + 1)
  x$yTicks <- seq(x$par$yaxp[1], x$par$yaxp[2], length.out = x$par$yaxp[3] + 1)
  x$ExtraArgs$main <- if (is.null(x$ExtraArgs$main)) {
    ""
  } else {
    x$ExtraArgs$main
  }
  x$ExtraArgs$sub <- if (is.null(x$ExtraArgs$sub)) {
    ""
  } else {
    x$ExtraArgs$sub
  }
  x$ExtraArgs$xlab <- if (is.null(x$ExtraArgs$xlab)) {
    ""
  } else {
    x$ExtraArgs$xlab
  }
  x$ExtraArgs$ylab <- if (is.null(x$ExtraArgs$ylab)) {
    ""
  } else {
    x$ExtraArgs$ylab
  }
  class(x) <- c("Augmented", class(x))
  return(invisible(x))
}

.AugmentedGrid <- function(x) {
  # x$xTicks = seq(x$xaxp[1], x$xaxp[2], length.out=x$xaxp[3]+1)
  # x$yTicks = seq(x$yaxp[1], x$yaxp[2], length.out=x$yaxp[3]+1)
  class(x) <- c("Augmented", class(x))
  return(invisible(x))
}
