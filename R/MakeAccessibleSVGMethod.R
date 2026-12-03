#' @export
MakeAccessibleSVG <- function(
  x,
  file = paste0(deparse(substitute(x)), "-SVG"),
  view = interactive(),
  cleanup = TRUE,
  ...
) {
  UseMethod("MakeAccessibleSVG")
}

#' @export MakeAccessibleSVG.default
#' @exportS3Method MakeAccessibleSVG default
MakeAccessibleSVG.default <-
  function(
    x,
    file = paste0(deparse(substitute(x)), "-SVG"),
    view = interactive(),
    cleanup = TRUE,
    ...
  ) {
    svgfile <- SVGThis(x, paste0(file, ".svg"))
    xmlfile <- AddXML(x, paste0(file, ".xml"))
    BrowseSVG(file = file, view = view, ...)
    .SVGAndXMLMade()
    if (cleanup) {
      unlink(paste0(file, ".xml"))
      unlink(paste0(file, ".svg"))
    }
    return(invisible(NULL))
  }

#' @export MakeAccessibleSVG.histogram MakeAccessibleSVG.scatterplot
#' @rawNamespace S3method(MakeAccessibleSVG, histogram)
#' @rawNamespace S3method(MakeAccessibleSVG, scatterplot)
MakeAccessibleSVG.histogram <- MakeAccessibleSVG.scatterplot <- MakeAccessibleSVG.default

#' @export MakeAccessibleSVG.tsplot
#' @exportS3Method MakeAccessibleSVG tsplot
MakeAccessibleSVG.tsplot <-
  function(
    x,
    file = paste0(deparse(substitute(x)), "-SVG"),
    view = interactive(),
    cleanup = TRUE,
    ...
  ) {
    svgfile <- SVGThis(x, paste0(file, ".svg"))
    if (x$Continuous) {
      .RewriteSVG.tsplot(x, paste0(file, ".svg"))
    }
    xmlfile <- AddXML(x, paste0(file, ".xml"))
    BrowseSVG(file = file, view = view, ...)
    .SVGAndXMLMade()
    if (cleanup) {
      unlink(paste0(file, ".xml"))
      unlink(paste0(file, ".svg"))
    }
    return(invisible(NULL))
  }

#' @title Create and display a accessible exploration webpage SVG of graph
#'
#' @description Creates the necessary SVG and XML files for a graph object (as long as graph type is supported). Then turns them into a html file and opens it for viewing (if a interactive session) in your browser.
#'
#' @usage MakeAccessibleSVG(x,
#' file = paste0(deparse(substitute(x)), "-SVG"),
#' view=interactive(), cleanup = TRUE, ...)
#' \method{MakeAccessibleSVG}{ggplot}(x,
#' file = paste0(deparse(substitute(x)), "-SVG"),
#' view=interactive(), cleanup = TRUE, VI_and_Describe = TRUE, ...)
#'
#' @param x a graph object for which a method exists
#' @param file The shared name for the SVG, XML and HTML files to be created. It will also be the title of the html webpage.
#' @param view launch in browser; this is the default when in interactive session
#' @param cleanup Whether the function should remove the svg and xml files after they have bee embedded into the html file.
#' @param VI_and_Describe Whether to include the VI and Describe outputs in the built webpage.
#' @param ... arguments passed on to other methods/functions
#'
#' @details This function can be thought of as just a shortcut for quickly creating a SVG webpage for exploration. Each individual step can be done with the `SVGThis()`, `AddXML()` and `BrowseSVG()` functions. Using this is currently the quickest workflow for accessing the SVG features of BrailleR.
#'
#' More information can be found in the Exploring graphs vignette.
#'
#' It has support for some of the base plots however you can consider this support deprecated.
#'
#' @return NULL. This function is solely for the purpose of creating SVG and XML files and displaying them
#'
#' @author A. Jonathan R. Godfrey, Volker Sorge and James A. Thompson
#'
#' @references P. Dengler et al. (2011) Scalable vector graphics (SVG) 1.1, second edition. W3C recommendation, W3C. http://www.w3.org/TR/2011/REC-XML11-20110816/
#'
#' @seealso [`SVGThis`], [`AddXML`], [`BrowseSVG`]
#'
#' @examples
#' data(airquality)
#' #ggplot2
#' library(ggplot2)
#' tsplot = TimeSeriesPlot(airquality, x=airquality$Temp)
#' MakeAccessibleSVG(tsplot)
#'
#' barChart = ggplot(Orange, aes(x = Tree)) +
#'   geom_bar()
#' MakeAccessibleSVG(barChart)
#'
#' histogram = ggplot(attenu, aes(x=dist)) +
#' geom_histogram()
#'   histogram
#' MakeAccessibleSVG(histogram)
#'
#' # Cleaning up
#' unlink("barChart-SVG.html")
#' unlink("histogram-SVG.html")
#' unlink("tsplot-SVG.html")
#'
#' @name MakeAccessibleSVGMethod
#' @aliases NULL MakeAccessibleSVG MakeAccessibleSVG.default MakeAccessibleSVG.ggplot MakeAccessibleSVG.histogram MakeAccessibleSVG.scatterplot MakeAccessibleSVG.tsplot
#' @export MakeAccessibleSVG.ggplot
#' @exportS3Method MakeAccessibleSVG ggplot
MakeAccessibleSVG.ggplot <-
  function(
    x,
    file = paste0(deparse(substitute(x)), "-SVG"),
    view = interactive(),
    cleanup = TRUE,
    VI_and_Describe = TRUE,
    ...
  ) {
    pdf(NULL) # create non-displaying graphics device for SVGThis and AddXML
    svgfile <- SVGThis(x, paste0(file, ".svg"), createDevice = FALSE)
    xmlfile <- AddXML(x, paste0(file, ".xml"))
    dev.off() # destroy graphics device, now that we're done with it

    if (VI_and_Describe) {
      BrowseSVG(file = file, view = view, ggplot_object = x, ...)
    } else {
      BrowseSVG(file = file, view = view, ...)
    }

    .SVGAndXMLMade()

    if (cleanup) {
      unlink(paste0(file, ".xml"))
      unlink(paste0(file, ".svg"))
    }
    return(invisible(NULL))
  }
