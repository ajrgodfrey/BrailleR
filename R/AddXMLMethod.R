#' @title Create XML files to sit alongside SVG files in order to make an accessible graph experience.
#'
#' @description Creates the necessary XML file for a graph object (as long as it has a class assigned)
#'
#' @usage AddXML(x, file)
#'
#' @param x a graph object for which a method exists
#' @param file The XML file to be created.
#'
#' @details It will create a xml file which has useful information for creating a accessible svg graph experience. However for it to work properly the `SVGThis` and `BrowseSVG` function must also be used. As can be seen in the examples it takes a bit of verbose code to use this function. To create easy exploration webpages of a graph use `MakeAccessibleSVG`.
#'
#' @return NULL. This function is solely for the purpose of creating XML files in the current working directory or in a path of the user's choosing.
#'
#' @author Volker Sorge, A. Jonathan R. Godfrey and James Thompson
#'
#' @references P. Dengler et al. (2011) Scalable vector graphics (SVG) 1.1, second edition. W3C recommendation, W3C. http://www.w3.org/TR/2011/REC-XML11-20110816/
#'
#' @seealso [`MakeAccessibleSVG`]
#'
#' @examples
#' library(ggplot2)
#' library(grid)
#'
#' # Create a simple histogram plot
#' simpleHist = data.frame(x=rnorm(1e2)) |>
#'   ggplot(aes(x=x)) +
#'   geom_histogram()
#'
#' # Open a new PDF device, but
#' #discard the output instead of saving it to a file
#' pdf(NULL)
#'
#' # Plot the ggplot object on the current device
#' simpleHist
#'
#' # Force the plot to be drawn on the device,
#' #even though the output is being discarded
#' grid.force()
#'
#' # Export the plot to an XML file
#' AddXML(simpleHist, file = "histogram.xml")
#'
#' # Close the current PDF graphic device
#' dev.off()
#'
#' #Cleaning up afterwards
#' unlink("histogram.xml")
#'
#' @name AddXMLMethod
#' @aliases NULL AddXML AddXML.default AddXML.boxplot AddXML.dotplot AddXML.eulerr AddXML.ggplot AddXML.histogram AddXML.scatterplot AddXML.tsplot
#' @export
AddXML <- function(x, file) {
  UseMethod("AddXML")
}

#' @export AddXML.default
#' @exportS3Method AddXML default
AddXML.default <-
  function(x, file) {
    return(invisible("nothing done"))
  }

#' @export AddXML.boxplot
#' @exportS3Method AddXML boxplot
AddXML.boxplot <- function(x, file) {
  doc <- .AddXMLDocument("boxplot")
  root <- XML::xmlRoot(doc)
  annotations <- .AddXMLAddAxis(root, axis = "y", "annotations")

  title <- .AddXMLAddTitle(annotations, title = x$ExtraArgs$main)

  if (x$horizontal) {
    xValues <- x$xTicks
    yValues <- x$names
    YMin <- min(xValues)
    YMax <- max(xValues)
  } else {
    xValues <- x$names
    yValues <- x$yTicks
    YMin <- min(yValues)
    YMax <- max(yValues)
  }
  if (x$horizontal) {
    xSpeech <- paste(
      "x axis",
      x$ExtraArgs$xlab,
      "ranges from",
      YMin,
      "to",
      YMax
    )
    ySpeech <- paste("y axis with values", paste(yValues, collapse = ", "))
  } else {
    xSpeech <- paste("x axis with values", paste(xValues, collapse = ", "))
    ySpeech <- paste(
      "y axis",
      x$ExtraArgs$ylab,
      "ranges from",
      YMin,
      "to",
      YMax
    )
  }

  xAxis <- .AddXMLAddAxis(
    annotations,
    axis = "x",
    label = x$ExtraArgs$xlab,
    values = xValues,
    speechLong = xSpeech
  )

  yAxis <- .AddXMLAddAxis(
    annotations,
    axis = "y",
    label = x$ExtraArgs$ylab,
    values = yValues,
    speechLong = ySpeech
  )

  center <- .AddXMLAddBoxplotCenter(annotations, boxplot = x)

  chart <- .AddXMLAddChart(
    annotations,
    type = "BoxPlot",
    speech = paste(x$Boxplots, "for", x$ExtraArgs$main),
    speech2 = paste(
      x$Boxplots,
      "for",
      x$ExtraArgs$xlab,
      paste(x$names, collapse = ", ")
    ),
    children = list(title, xAxis, yAxis, center)
  )
  .AddXMLAddComponents(chart, list(title, xAxis, yAxis, center))
  XML::saveXML(doc = doc, file = file)
  return(invisible(NULL))
}


#' @export AddXML.dotplot
#' @exportS3Method AddXML dotplot
AddXML.dotplot <- function(x, file) {
  doc <- .AddXMLDocument("dotplot")
  root <- XML::xmlRoot(doc)
  annotations <- .AddXMLAddNode(root, "annotations")
  .AddXMLAddAxis(annotations, axis = "x", label = x$ExtraArgs$xlab)
  .AddXMLAddAxis(annotations, axis = "y", label = x$ExtraArgs$ylab)
  XML::saveXML(doc = doc, file = file)
  return(invisible(NULL))
}


#' @export AddXML.eulerr
#' @exportS3Method AddXML eulerr
AddXML.eulerr <- function(x, file) {
  doc <- .AddXMLDocument("eulerr")
  root <- XML::xmlRoot(doc)
  annotations <- .AddXMLAddNode(root, "annotations")
  XML::saveXML(doc = doc, file = file)
  return(invisible(NULL))
}

#' @export AddXML.ggplot
#' @exportS3Method AddXML ggplot
AddXML.ggplot <- function(x, file) {
  grid.force()
  xs <- .VIstruct.ggplot(x)
  doc <- .AddXMLDocument("ggplot")
  root <- XML::xmlRoot(doc)
  annotations <- .AddXMLAddNode(root, "annotations")
  components <- list()

  backgroundGrob <- grid.grep(gPath("panel.background..rect"), grep = TRUE)
  titleGrob <- grid.grep(gPath("plot.title", "text"), grep = TRUE)
  if (length(titleGrob) > 0) {
    titleId <- paste0(titleGrob$name, ".1")
    title <- .AddXMLAddTitle(annotations, title = xs$title, id = titleId)
    components[[length(components) + 1]] <- title
  }
  xAxisLabelGrob <- paste0(
    grid.grep(
      gPath("xlab-b", "titleGrob", "text"),
      grep = TRUE
    )$name,
    ".1"
  )
  xAxisTickLabelGrob <- paste0(
    grid.grep(
      gPath("axis-b", "absoluteGrob", "axis", "axis", "titleGrob", "text"),
      grep = TRUE
    )$name,
    ".1"
  )

  xAxis <- .AddXMLAddAxis(
    annotations,
    axis = "x",
    label = xs$xaxis$xlabel,
    values = xs$xaxis$xticklabels,
    fullLabelId = xAxisLabelGrob,
    fullTickLabelId = xAxisTickLabelGrob
  )
  components[[length(components) + 1]] <- xAxis

  yAxisLabelGrob <- paste0(
    grid.grep(
      gPath("ylab-l", "titleGrob", "text"),
      grep = TRUE
    )$name,
    ".1"
  )
  yAxisTickLabelGrob <- paste0(
    grid.grep(
      gPath("axis-l", "absoluteGrob", "axis", "axis", "titleGrob", "text"),
      grep = TRUE
    )$name,
    ".1"
  )
  yAxis <- .AddXMLAddAxis(
    annotations,
    axis = "y",
    label = xs$yaxis$ylabel,
    values = xs$yaxis$yticklabels,
    fullLabelId = yAxisLabelGrob,
    fullTickLabelId = yAxisTickLabelGrob
  )
  components[[length(components) + 1]] <- yAxis

  if (xs$npanels == 1) {
    for (layerNum in 1:xs$nlayers) {
      layerGroupID <- paste("center", 1, layerNum, sep = "-")
      layerAnnotation <- .AddXMLAddAnnotation(
        annotations,
        position = 3 + layerNum,
        id = layerGroupID,
        kind = "grouped"
      )

      layerStruct <- xs$panels[[1]]$panellayers[[layerNum]]

      layerAnnotations <- .AddXMLAddGGPlotLayer(
        annotations,
        layerAnnotation$root,
        structure(layerStruct, class = layerStruct$type),
        .GetGeomID(x, layerNum)
      )

      # Keep moving if this layer is not supported
      if (is.null(layerAnnotations)) {
        next
      }

      .AddXMLAddComponents(layerAnnotation, layerAnnotations)
      .AddXMLAddChildren(layerAnnotation, layerAnnotations)
      .AddXMLAddParents(layerAnnotation, layerAnnotations)
      components[[length(components) + 1]] <- layerAnnotation
    }
  }
  # Else, should warn about not handling faceted charts -- or else handle them!
  chart <- .AddXMLAddChart(
    annotations,
    type = "Chart",
    speech = paste(
      ifelse(
        is.null(xs$title),
        "Chart",
        paste("Chart with title ", xs$title)
      ),
      " with x-axis ",
      xs$xaxis$xlabel,
      " and y-axis ",
      xs$yaxis$ylabel
    ),
    # Currently speech2 is same as speech
    speech2 = paste(
      ifelse(
        is.null(xs$title),
        "Chart",
        paste("Chart with title ", xs$title)
      ),
      " with x-axis ",
      xs$xaxis$xlabel,
      " and y-axis ",
      xs$yaxis$ylabel
    ),
    children = components
  )
  .AddXMLAddComponents(chart, components)

  XML::saveXML(doc = doc, file = file)
  return(invisible(NULL))
}

#' @export AddXML.histogram
#' @exportS3Method AddXML histogram
AddXML.histogram <- function(x, file) {
  doc <- .AddXMLDocument("histogram")
  root <- XML::xmlRoot(doc)
  annotations <- .AddXMLAddNode(root, "annotations")

  # still need to allow for main and sub titles
  title <- .AddXMLAddTitle(annotations, title = x$ExtraArgs$main)

  xValues <- x$xTicks
  XMax <- max(x$breaks, x$xTicks)
  xAxis <- .AddXMLAddAxis(
    annotations,
    axis = "x",
    label = x$ExtraArgs$xlab,
    values = xValues,
    speechLong = paste("x axis", x$ExtraArgs$xlab, "ranges from 0 to", XMax)
  )

  AboveY <- x$yTicks
  for (i in seq_along(x$yTicks)) {
    AboveY[i] <- length(x$counts[x$counts > x$yTicks[i]])
  }
  yValues <- x$yTicks
  DetYValues <- paste(
    AboveY,
    "of the",
    x$NBars,
    "bars exceed the",
    x$ExtraArgs$ylab,
    x$yTicks
  )
  YMax <- max(x$counts, x$yTicks)
  yAxis <- .AddXMLAddAxis(
    annotations,
    axis = "y",
    label = x$ExtraArgs$ylab,
    values = yValues,
    detailedValues = DetYValues,
    speechLong = paste("y axis", x$ExtraArgs$ylab, "ranges from 0 to", YMax)
  )

  center <- .AddXMLAddHistogramCenter(annotations, hist = x)

  chart <- .AddXMLAddChart(
    annotations,
    type = "Histogram",
    speech = paste("Histogram of", x$ExtraArgs$xlab),
    speech2 = paste(
      "Histogram showing ",
      x$NBars,
      "bars for ",
      x$ExtraArgs$xlab,
      "over the range",
      min(x$breaks),
      "to",
      max(x$breaks),
      "and",
      x$ExtraArgs$ylab,
      "from 0 to",
      max(x$counts)
    ), # must allow for density
    children = list(title, xAxis, yAxis, center)
  )
  .AddXMLAddComponents(chart, list(title, xAxis, yAxis, center))

  XML::saveXML(doc = doc, file = file)
  return(invisible(NULL))
}

#' @export AddXML.scatterplot
#' @exportS3Method AddXML scatterplot
AddXML.scatterplot <- function(x, file) {
  doc <- .AddXMLDocument("scatterplot")
  root <- XML::xmlRoot(doc)
  annotations <- .AddXMLAddNode(root, "annotations")

  # still need to allow for main and sub titles
  title <- .AddXMLAddTitle(annotations, title = x$ExtraArgs$main)

  xValues <- x$xTicks
  XMin <- min(x$xTicks)
  XMax <- max(x$xTicks)
  xAxis <- .AddXMLAddAxis(
    annotations,
    axis = "x",
    label = x$ExtraArgs$xlab,
    values = xValues,
    speechLong = paste(
      "x axis",
      x$ExtraArgs$xlab,
      "ranges from",
      XMin,
      "to",
      XMax
    )
  )

  yValues <- x$yTicks
  YMin <- min(x$yTicks)
  YMax <- max(x$yTicks)
  yAxis <- .AddXMLAddAxis(
    annotations,
    axis = "y",
    label = x$ExtraArgs$ylab,
    values = yValues,
    speechLong = paste(
      "y axis",
      x$ExtraArgs$ylab,
      "ranges from",
      YMin,
      "to",
      YMax
    )
  )

  ## now to add the other content related bits
  center <- .AddXMLAddScatterCenter(annotations, sp = x)

  chart <- .AddXMLAddChart(
    annotations,
    type = "ScatterPlot",
    speech = paste("Scatter plot of", x$ExtraArgs$ylab),
    speech2 = paste(
      "Scatter plot showing ",
      x$ExtraArgs$ylab,
      "over the range",
      YMin,
      "to",
      YMax,
      "for",
      x$ExtraArgs$ylab,
      "which ranges from",
      XMin,
      "to",
      XMax
    ),
    children = list(title, xAxis, yAxis, center)
  )
  .AddXMLAddComponents(chart, list(title, xAxis, yAxis, center))

  XML::saveXML(doc = doc, file = file)
  return(invisible(NULL))
}

#' @export AddXML.tsplot
#' @exportS3Method AddXML tsplot
AddXML.tsplot <- function(x, file) {
  doc <- .AddXMLDocument("timeseriesplot")
  root <- XML::xmlRoot(doc)
  annotations <- .AddXMLAddNode(root, "annotations")

  # still need to allow for main and sub titles
  title <- .AddXMLAddTitle(annotations, title = x$ExtraArgs$main)

  xValues <- x$xTicks
  XMin <- min(x$xTicks)
  XMax <- max(x$xTicks)
  xAxis <- .AddXMLAddAxis(
    annotations,
    axis = "x",
    label = x$ExtraArgs$xlab,
    values = xValues,
    speechLong = paste(
      "x axis",
      x$ExtraArgs$xlab,
      "ranges from",
      XMin,
      "to",
      XMax
    )
  )

  yValues <- x$yTicks
  YMin <- min(x$yTicks)
  YMax <- max(x$yTicks)
  yAxis <- .AddXMLAddAxis(
    annotations,
    axis = "x",
    label = x$ExtraArgs$ylab,
    values = yValues,
    speechLong = paste(
      "y axis",
      x$ExtraArgs$ylab,
      "ranges from",
      YMin,
      "to",
      YMax
    )
  )

  ## now to add the other content related bits
  center <- .AddXMLAddTimeseriesCenter(annotations, ts = x)

  chart <- .AddXMLAddChart(
    annotations,
    type = "TimeSeriesPlot",
    speech = paste("Time series plot of", x$ExtraArgs$ylab),
    speech2 = paste(
      "Time series plot showing ",
      x$ExtraArgs$ylab,
      "over the range",
      YMin,
      "to",
      YMax,
      "for",
      x$ExtraArgs$ylab,
      "which ranges from",
      XMin,
      "to",
      XMax
    ),
    children = list(title, xAxis, yAxis, center)
  )
  .AddXMLAddComponents(chart, list(title, xAxis, yAxis, center))

  XML::saveXML(doc = doc, file = file)
  return(invisible(NULL))
}
