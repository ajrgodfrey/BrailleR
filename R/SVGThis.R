# this file is only for the SVGThis method and associated utility functions.
# SVGThis.default() needs interactive session but specific methods need not be

# this from Paul via maps example
## chekc it is not already incorporated into new version of gridSVG.
.AddInfo <- function(name, title, desc) {
  grid::grid.set(
    name,
    grid::gTree(
      children = grid::gList(
        elementGrob("title", children = grid::gList(textNodeGrob(title))),
        elementGrob("desc", children = grid::gList(textNodeGrob(desc))),
        grid::grid.get(name)
      ),
      name = name
    ),
    redraw = FALSE
  )
}

# next is partly from Paul via maps example, with additions from Jonathan
.MakeTigerReady <-
  function(svgfile) {
    # for alterations needed on all SVG files
    if (file.exists(svgfile)) {
      cat("\n", file = svgfile, append = TRUE) # otherwise problems
      # on readLines() below
      temp <- readLines(con = svgfile)
      writeLines(gsub("ISO8859-1", "ASCII", temp), con = svgfile)
    } else {
      .FileDoesNotExist(svgfile)
    }
    return(invisible(NULL))
  }

# method is mostly Jonathan's use of Paul/Simon's work
#' @export
SVGThis <- function(x, file = "test.svg", ...) {
  UseMethod("SVGThis")
}

#' @export SVGThis.default
#' @exportS3Method SVGThis default
SVGThis.default <-
  function(x, file = "test.svg", ...) {
    if (is.null(x)) {
      # must be running interactively
      if (dev.cur() > 1) {
        # there must also be an open graphics/grid device

        if (length(grid::grid.ls(print = FALSE)$name) == 0) {
          # if not grid
          # already, then
          # convert
          gridGraphics::grid.echo()
        }

        # then export to SVG
        gridSVG::grid.export(name = file)
        .MakeTigerReady(svgfile = file)
        # no specific processing to be done in this function.
        # end open device condition
      } else {
        # no current device
        .NoGraphicsDevice("to convert to SVG.")
      }
      # end interactive condition
    } else {
      # not interactive session
      warning(
        "The default SVGThis() method only works for objects of specific classes.\nThe object supplied does not yet have a method written for it.\n"
      )
    }
    return(invisible(NULL))
  }

#' @export SVGThis.boxplot
#' @exportS3Method SVGThis boxplot
SVGThis.boxplot <-
  function(x, file = "test.svg", ...) {
    # really should check that the boxplot wasn't plotted already before...
    # but simpler to just do the plotting ourselves and close the device later
    x # ensure we create a boxplot on a new graphics device
    gridGraphics::grid.echo() # boxplot() currently uses graphics package
    gridSVG::grid.export(name = file)
    dev.off() # remove our graph window
    .MakeTigerReady(svgfile = file)
    return(invisible(NULL))
  }

#' @export SVGThis.dotplot
#' @exportS3Method SVGThis dotplot
SVGThis.dotplot <-
  function(x, file = "test.svg", ...) {
    # really should check that the dotplot wasn't plotted already before...
    # but simpler to just do the plotting ourselves and close the device later
    x # ensure we create a dotplot on a new graphics device
    gridGraphics::grid.echo() # dotplot() currently uses graphics package
    gridSVG::grid.export(name = file)
    dev.off() # remove our graph window
    .MakeTigerReady(svgfile = file)
    return(invisible(NULL))
  }

#' @export SVGThis.eulerr
#' @exportS3Method SVGThis eulerr
SVGThis.eulerr <-
  function(x, file = "test.svg", ...) {
    x <- Augment(x)
    X <- stats::coef(x)[, 1L]
    Y <- stats::coef(x)[, 2L]
    R <- stats::coef(x)[, 3L]
    Labels <- rownames(x$coefficients)
    TextX <- x$TextPositions$x
    TextY <- x$TextPositions$y

    pushViewport(dataViewport(c(X - R, X + R), c(Y - R, Y + R)))
    grid.circle(X, Y, R, default.units = "native", name = "VennCircles")
    grid.text(
      Labels,
      TextX,
      TextY,
      default.units = "native",
      name = "VennLabels"
    )

    gridSVG::grid.export(name = file)
    dev.off()

    .MakeTigerReady(svgfile = file)
    return(invisible(NULL))
  }

# if createDevice is TRUE (the default) SVGThis will create its own
# (non-displaying) graphics device and destroy it when complete
# if FALSE it will use the currently active device
#' @title Save commonly used graphs as structured SVG files.
#'
#' @description Converts a graph object (as long as it has a class assigned) to an SVG file that can be viewed using a browser. At present, the SVG needs manual editing using the Tiger Transformer software before viewing in the Tiger Player.
#'
#' @usage SVGThis(x, file = "test.svg", ...)
#' \method{SVGThis}{ggplot}(x, file = "test.svg", createDevice = TRUE, ...)
#'
#' @param x a graph object for which a method exists
#' @param file The SVG file to be created.
#' @param createDevice Whether this function should creates it own none displaying device and print the graph on it. If FALSE will print the graph on the current device.
#' @param ... Arguments to be passed to the methods.
#'
#' @details Most of the work of the function is done `gridSVG::grid.export` function. After this there is a rewrite of the SVG so that it can work better with the XML and create a easy accessible experience of the graph.
#'
#' The produced SVG can also be used as just that a SVG. However note that quite possibly some rewriting will of been done. The rewriting does not change how the graph looks.
#'
#' To view your graph as a accessible svg you can use the `MakeAccessibleSVG()` function.
#'
#' The Cairo SVG device found in the \pkg{gr.devices} package does not create a structured SVG file that includes the semantics of the graphic being displayed. The SVG created by the \pkg{gridSVG} package does meet this need, but only works on graphs drawn using the \pkg{grid} package. Any graph created using functions from the more common \pkg{graphics} package can be converted to the \pkg{grid} package system using the \pkg{gridGraphics} package.
#'
#' @return NULL. This function is solely for the purpose of creating SVG files in the current working directory or in a path of the user's choosing.
#'
#' @author A. Jonathan R. Godfrey, Paul Murrell and James Thompson
#'
#' @references P. Murrell and S. Potter (2014) \dQuote{{The \pkg{gridSVG} package}} The R Journal 6/1, pp. 133-143. http://journal.r-project.org/archive/2014-1/RJournal_2014-1_murrell-potter.pdf
#'
#' P. Murrell (2015) \dQuote{The {\pkg{gridGraphics}} package},
#' The R Journal 7/1 pp. 151-162. http://journal.r-project.org/archive/2015-1/murrell.pdf
#'
#' P. Dengler et al. (2011) Scalable vector graphics (SVG) 1.1, second edition. W3C recommendation, W3C. http://www.w3.org/TR/2011/REC-SVG11-20110816/
#'
#' @seealso [`MakeAccessibleSVG`]
#'
#' @examples
#' # Save a custom ggplot object to an SVG file
#' library(ggplot2)
#' p = ggplot(mtcars, aes(x=wt, y=mpg)) + geom_point()
#' SVGThis(p)
#'
#' # Cleaning up afterwards
#' unlink("test.svg")
#'
#' @name SVGThis
#' @aliases SVGThis.default SVGThis.boxplot SVGThis.dotplot SVGThis.eulerr SVGThis.histogram SVGThis.scatterplot SVGThis.tsplot MakeTigerReady addInfo
#' @export SVGThis.ggplot
#' @exportS3Method SVGThis ggplot
SVGThis.ggplot <-
  function(x, file = "test.svg", createDevice = TRUE, ...) {
    if (length(x$data$x) > 10000) {
      warning(
        "You are trying to make a svg from a plot with lots of data it might take quite some time."
      )
    }

    if (createDevice) {
      pdf(NULL)
    }
    print(x)
    gridSVG::grid.export(name = file)

    # Rewrite the SVG to that it works with the AddXML
    .RewriteSVG(x, file)

    # Delete the display device
    if (createDevice) {
      dev.off()
    }
    .MakeTigerReady(svgfile = file)
    return(invisible(NULL))
  }


#' @export SVGThis.histogram
#' @exportS3Method SVGThis histogram
SVGThis.histogram <-
  function(x, file = "test.svg", ...) {
    # really should check that the histogram wasn't plotted already before...
    # but simpler to just do the plotting ourselves and close the device later
    x # ensure we create a histogram on a new graphics device
    gridGraphics::grid.echo() # hist() currently uses graphics package
    # use gridSVG ideas in here
    gridSVG::grid.garnish(
      "graphics-plot-1-bottom-axis-line-1",
      title = "the x axis"
    )
    gridSVG::grid.garnish(
      "graphics-plot-1-left-axis-line-1",
      title = "the y axis"
    )
    # these titles are included in the <g> tag not a <title> tag
    .AddInfo(
      "graphics-plot-1-bottom-axis-line-1",
      title = "the x axis",
      desc = "need something much smarter in here"
    )
    .AddInfo(
      "graphics-plot-1-left-axis-line-1",
      title = "the y axis",
      desc = "need something much smarter in here"
    )
    # .SVGThisBase(x)
    # add class-specific content to svg file from here onwards
    # short descriptions should be automatic, such as axis labels or marks
    # long descriptions need to be constructed, such as describe all axis marks together
    # find some way to embed the object from which the graph was created
    gridSVG::grid.export(name = file)
    dev.off() # remove our graph window
    .MakeTigerReady(svgfile = file)
    return(invisible(NULL))
  }

.SVGThisBase <- function(x) {
  # use gridSVG ideas in here
  gridSVG::grid.garnish(
    "graphics-plot-1-bottom-axis-line-1",
    title = "the x axis"
  )
  gridSVG::grid.garnish(
    "graphics-plot-1-left-axis-line-1",
    title = "the y axis"
  )
  # these titles are included in the <g> tag not a <title> tag
  .AddInfo(
    "graphics-plot-1-bottom-axis-line-1",
    title = "the x axis",
    desc = "need something much smarter in here"
  )
  .AddInfo(
    "graphics-plot-1-left-axis-line-1",
    title = "the y axis",
    desc = "need something much smarter in here"
  )
}

#' @export SVGThis.scatterplot
#' @exportS3Method SVGThis scatterplot
SVGThis.scatterplot <- function(x, file = "test.svg", ...) {
  x$x <- x$data$x
  x$y <- x$data$y
  x$data <- NULL
  suppressWarnings(do.call(plot, x)) # ensure we create a plot on a new graphics device
  gridGraphics::grid.echo() # plot() uses graphics package
  gridSVG::grid.export(name = file)
  dev.off() # remove our graph window
  .MakeTigerReady(svgfile = file)
  .FileCreated(file)
  return(invisible(NULL))
}

#' @export SVGThis.tsplot
#' @exportS3Method SVGThis tsplot
SVGThis.tsplot <- function(x, file = "test.svg", ...) {
  suppressWarnings(do.call(plot, x)) # ensure we create a plot on a new graphics device
  gridGraphics::grid.echo() # plot() uses graphics package
  gridSVG::grid.export(name = file)
  dev.off() # remove our graph window
  .MakeTigerReady(svgfile = file)
  .FileCreated(file)
  return(invisible(NULL))
}
