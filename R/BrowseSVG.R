# Currently only supports working the current directory.
#' @title Merge svg and xml file in html file
#'
#' @description Creates a single HTML file that embeds an SVG diagram and
#' its XML annotations. Then launches a browser tab to allow viewing and
#' interactive exploration of the SVG diagram.
#'
#' @usage BrowseSVG(file="test", key=TRUE, footer = TRUE, view=interactive(), ggplot_object = NULL)
#'
#' @param file the filename for the HTML file; this should correspond to
#' basename of an existing SVG and its XML annotations
#' @param key include key for explorer's keyboard commands in webpage
#' @param footer Whether the footer should be showed at bottom of webpage
#' @param view launch in browser; this is the default when running in an interactive session
#' @param ggplot_object This is the plot that the svg and XML are based off. If it is included than there will be the VI and the Describe information in the webpage.
#'
#' @details A HTML file is written in the current working directory. This HTML file will have the embeded svg and xml files as well as the javascript (diagcess) to help with the exploration of the graph. Note that it is required that you already have a svg and xml file in the current directory for it to work.
#'
#' It is much easier however to just use the `MakeAccessibleSVG` function directly which does it all for you
#'
#' @return NULL. This function exists for its side effects only.
#'
#' @author Volker Sorge and James A. Thompson
#'
#' @seealso \code{\link{MakeAccessibleSVG}, \link{SVGThis}, \link{AddXML}}
#'
#' @examples
#' library(ggplot2)
#' simpleHist = data.frame(x=rnorm(1e2)) |>
#'   ggplot(aes(x=x)) +
#'     geom_histogram()
#' file = "histogram"
#' pdf(NULL)  # create non-displaying graphics device for SVGThis and AddXML
#' svgfile = SVGThis(simpleHist, paste0(file, ".svg"),createDevice=FALSE)
#' xmlfile = AddXML(simpleHist, paste0(file, ".xml"))
#' dev.off()  # destroy graphics device, now that we're done with it
#'
#' BrowseSVG(file)
#'
#' #Cleaing up from BrowseSVG
#' unlink(paste0(file, ".svg"))
#' unlink(paste0(file, ".xml"))
#' unlink(paste0(file, ".html"))
#'
#' @name BrowseSVG
#' @export
BrowseSVG <- function(
  file = "test",
  key = TRUE,
  footer = TRUE,
  view = interactive(),
  ggplot_object = NULL
) {
  # Required file for correct execution
  xmlFileName <- paste0(file, ".xml")
  svgFileName <- paste0(file, ".svg")

  if (!(file.exists(xmlFileName) && file.exists(svgFileName))) {
    warning(
      "You do not have both a svg and xml file in current wd. Please create these with SVGThis()/AddXML() or use MakeAccessibleSVG()"
    )
    return(invisible())
  }

  # Read and clean xml file
  xmlString <- xmlFileName |>
    readLines() |>
    gsub("sre:", "", x = _) |>
    gsub(" *<[a-zA-Z]+/>", "", x = _)

  # Read svg file
  svgString <- svgFileName |>
    readLines()

  # Add Describe and VI
  # Some formatting is to be done to make it work with the templates
  if (!is.null(ggplot_object)) {
    # Get the Describe output
    Description <- Describe(ggplot_object, whichLayer = "all")
    if (isa(Description, "multiDescription")) {
      Description <- unclass(Description)
      Description <- lapply(seq_along(Description), function(i) {
        Description[[i]]$name <- names(Description)[[i]]
        Description[[i]]
      })
    } else {
      Description <- unclass(Description)
    }

    # setNames(rep(NULL, length(length(ggplot_object$layers))))
    # Get the VI output
    VI <- VI(ggplot_object)
    # Need to make a list with names to get mustache list looping working.
    VI.text <- as.list(VI$text) |>
      stats::setNames(rep("text", length(VI$text)))
  } else {
    VI.text <- Description <- NULL
  }

  # Whiskers prep and rendering
  data <- list(
    xml = xmlString,
    svg = svgString,
    footer = footer,
    key = key,
    title = file,
    description = Description,
    has_description = !is.null(Description),
    vi = VI.text
  )

  htmlTemplate <- system.file(
    "whisker/SVG/template.html",
    package = "BrailleR"
  ) |>
    readLines()

  renderedText <- whisker.render(htmlTemplate, data = data) |>
    # Remove commas that are added to the data instead of new lines.
    gsub("(> *)(,)( *<)", "\\1\n\\3", x = _) |> # In SVG and XML
    gsub("(\\.)(,)", "\\1<br>", x = _) # In the VI and the Describe

  # Write the rendered text to html file
  fileName <- paste0(file, ".html")
  writeLines(renderedText, con = paste0(file, ".html"))
  close(file(fileName))

  if (view) {
    browseURL(fileName)
  }
}
