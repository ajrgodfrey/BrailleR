# The heavy lifting of this function is done with these internal functions which
# Interact with the mustache templates.

# This method is somewhat inefficient as it will just get slower and slower as more templates are added.
.ReadTxtCSV <- function(location) {
  temp <- read.csv(
    system.file(paste0("whisker/", location), package = "BrailleR"),
    header = TRUE,
    as.is = TRUE
  )
  sublists <- length(temp) > 2
  templates <- list()
  for (plot in seq_len(nrow(temp))) {
    templates[[temp[plot, 1]]] <- if (sublists) {
      sublist <- as.list(gsub("\n", "", temp[plot, 2:length(temp)]))
      names(sublist) <- colnames(temp)[2:length(temp)]
      sublist
    } else {
      gsub("\n", "", temp[plot, 2])
    }
  }
  return(templates)
}

.RenderDescription <- function(name, baseR = TRUE) {
  if (baseR) {
    template <- .ReadTxtCSV("Describe/baseR.txt")
  } else {
    template <- .ReadTxtCSV("Describe/ggplot.txt")
  }
  generics <- .ReadTxtCSV("Describe/generics.txt")

  rendered <- list(
    title = whisker::whisker.render(
      template = template[[name]]["title"],
      data = generics
    ),
    general = whisker::whisker.render(
      template = template[[name]]["general"],
      data = generics
    ),
    RHints = whisker::whisker.render(
      template = template[[name]]["RHints"],
      data = generics
    )
  )
  class(rendered) <- "description"
  return(rendered)
}

#' @export
Describe <-
  function(x, VI = FALSE, ...) {
    UseMethod("Describe")
  }

#' @export print.description
#' @exportS3Method print description
print.description <-
  function(x, ...) {
    template <- paste(
      readLines(system.file(
        "whisker/Describe/Describedefault.txt",
        package = "BrailleR"
      )),
      collapse = "\n"
    )
    output <- whisker::whisker.render(template, x)
    cat(output, "\n\n")
    return(invisible(x))
  }

#' @export print.multiDescription
#' @exportS3Method print multiDescription
print.multiDescription <-
  function(x, ...) {
    for (element in x) {
      print(element)
    }
    return(invisible(x))
  }

#' @export Describe.default
#' @exportS3Method Describe default
Describe.default <-
  function(x, VI = FALSE, ...) {
    if (VI) {
      VI(x)
    }
    .RenderDescription("default")
  }

#' @export Describe.histogram
#' @exportS3Method Describe histogram
Describe.histogram <-
  function(x, VI = FALSE, ...) {
    if (VI) {
      VI(x)
    }
    .RenderDescription("histogram")
  }

#' @export Describe.scatterplot
#' @exportS3Method Describe scatterplot
Describe.scatterplot <-
  function(x, VI = FALSE, ...) {
    if (VI) {
      VI(x)
    }
    .RenderDescription("scatterplot")
  }

#' @export Describe.tsplot
#' @exportS3Method Describe tsplot
Describe.tsplot <-
  function(x, VI = FALSE, ...) {
    if (VI) {
      VI(x)
    }
    .RenderDescription("tsplot")
  }

#' @title Describe method to help visualize plot types.
#'
#' @description A function to help describe what a graph model would look like, to a vision impaired person.
#'
#' @usage Describe(x, VI=FALSE, ...)
#'
#' \method{Describe}{histogram}(x, VI=FALSE, ...)
#'
#' \method{Describe}{ggplot}(x,VI=FALSE, whichLayer=NULL, ...)
#'
#' @param x any \R object
#' @param VI Should `VI()` be called at the same time
#' @param whichLayer Only used with Describe.ggplot, if NULL will either display the layer if ggplot has one layer, ask user for input if it is an interactive session or print out all of the layers
#' @param ... other arguments, currently ignored
#'
#' @details Describe() is for explaining how a given type of graph appears to a sighted person and is intended for use by blind people who do not know how the graph looks. There is room to add hints for displaying the graphs in a more visually appealing manner.
#'
#' The text description will only be generic to the plot type and not specific information for specific information see `VI()`.
#'
#' Unlike `VI()` and ggplot Describe needs to be explicitly called to show its output.
#'
#' @return A description in the format of a list. It will have the title, general info and RHints. If multiple layers of a ggplot are being described then it will be a list of descriptions for each layer.
#'
#' @author A. Jonathan R. Godfrey and James A. Thompson
#'
#' @examples
#' # Base R
#' scatter = FittedLinePlot(NULL, x = rnorm(1e2), y = rnorm(1e2))
#' Describe(scatter)
#' hist = hist(rnorm(1e3))
#' Describe(hist)
#'
#' # ggplot
#' if(require(ggplot2)){
#' simplePoint = ggplot(NULL, aes(rnorm(1e2), rnorm(1e2))) +
#'   geom_point()
#' Describe(simplePoint)
#' }
#'
#' @name Describe
#' @aliases Describe.default Describe.aov Describe.boxplot Describe.dotplot Describe.histogram Describe.lm Describe.matrix Describe.scatterplot Describe.summary.lm Describe.tsplot Describe.TukeyHSD print.description print.multiDescription
#' @export Describe.ggplot
#' @exportS3Method Describe ggplot
Describe.ggplot <-
  function(x, VI = FALSE, whichLayer = NULL, ...) {
    if (VI) {
      VI(x)
    }
    layers <- x$layers

    # Interactive version to find out which layers to print
    if (length(layers) == 1) {
      whichLayer <- 1
    } else if (is.null(whichLayer) && interactive()) {
      cat("Please select which layers you will want to see descriptions for:\n")
      for (i in seq_along(layers)) {
        cat(i, ": ", class(layers[[i]]$geom)[1], "\n")
      }
      cat("Each layer should be seperated by a comma\n")
      userInput <- readline(prompt = "Which layers do you want to see? ")
      whichLayer <- gsub(" ", "", userInput) |>
        strsplit(split = ",") |>
        lapply(FUN = strtoi) |>
        unlist()
      # Default for non interactive is to print all layers
    } else if (!interactive() || whichLayer == "all") {
      whichLayer <- seq_along(layers)
    }

    # Filter out any number that arent
    whichLayer <- whichLayer[whichLayer %in% seq_along(layers)]
    # Get the descriptions of the layers
    descriptions <- list()
    for (layer in whichLayer) {
      currentClass <- class(layers[[layer]]$geom)[1]
      descriptions[[currentClass]] <- .RenderDescription(currentClass, FALSE)
    }

    # Make sure that all descriptions actually have a valid descriptions
    descriptions <- descriptions[
      lapply(
        descriptions,
        \(desc) {
          nchar(desc$title) + nchar(desc$general) + nchar(desc$RHints) != 0
        }
      ) |>
        unlist()
    ]

    # Output multiple descriptions
    if (length(descriptions) > 1) {
      class(descriptions) <- "multiDescription"
      return(descriptions)
      # No valid indexes
    } else if (length(whichLayer) == 0) {
      warning("You havent entered any valid layer indexes")
      return(NULL)
      # No available description
    } else if (length(descriptions) == 0) {
      warning("None of your selected layers have a description yet.")
      return(NULL)
      # Only one description
    } else {
      return(descriptions[[1]])
    }
  }
