#TODO add support for using an arbitary directory
#' @title Create the necessary files to allow interactive viewing of SVG
#'
#' @description Copy files from the package folders to the current working directory and write a markdown file that contains the links to all accessible SVG files in the current directory.
#'
#' @usage ViewSVG(file = "index")
#'
#' @param file The file basename to be used. This file will be made in the current directory.
#'
#' @details This will create a html file that has a list of the available svg in the current directory. This only supports the current working directory at the moment. However this is planned on changing in the future. To make the files you can use the `MakeAccessibleSVG()` function
#'
#' @return NULL. This function exists for its  side effects only.
#'
#' @author A. Jonathan R. Godfrey and James A. Thompson
#'
#' @references Godfrey, A.J.R. (2013) \sQuote{Statistical Software from a Blind Person's Perspective: R is the Best, but we can make it better}, The R Journal 5(1), pp73-79.
#'
#' @seealso [`MakeAccessibleSVG`]
#'
#' @examples
#' library(ggplot2)
#'
#' # Make a few svg webpages
#' tsplot = TimeSeriesPlot(airquality, x=airquality$Temp)
#' MakeAccessibleSVG(tsplot, file = "tsplot")
#'
#' barChart = ggplot(Orange, aes(x = Tree)) +
#'   geom_bar()
#' MakeAccessibleSVG(barChart, file = "barChart")
#'
#' histogram = ggplot(attenu, aes(x=dist)) +
#' geom_histogram()
#'   histogram
#' MakeAccessibleSVG(histogram, file="histogram")
#'
#' # Display the 'home' page
#' ViewSVG()
#'
#' # Cleaning up afterwards
#' # Created by the MakeAccessibleSVG (xml and svg are auto deleted)
#' unlink("histogram.html")
#' unlink("barChart.html")
#' unlink("tsplot.html")
#' unlink("index.html") # Created by the ViewSVG function
#'
#' @name ViewSVG
#' @export
ViewSVG <- function(file = "index") {
  # Getting links
  svgHTMLFiles <- .GetSVGLinks()

  # Get data and render whisker template
  data <- list(
    files = svgHTMLFiles
  )

  htmlTemplate <- system.file(
    "whisker/SVG/ViewSVG.html",
    package = "BrailleR"
  ) |>
    readLines()

  renderedText <- whisker.render(htmlTemplate, data = data)

  # Write rendered html to file
  fileName <- paste0(file, ".html")
  writeLines(renderedText, con = fileName)
  close(file(fileName))

  if (interactive()) {
    browseURL(fileName)
  }

  return(invisible(NULL))
}

.GetSVGLinks <- function() {
  htmlFiles <- list.files(pattern = ".html")
  svgHTMLFiles <- list()
  for (file in htmlFiles) {
    # Search file to see if it is a svg html file.
    # This should always get it right as it is from the template file
    # It will need to be updated if the template file is updated.
    searchResult <- readLines(file) |>
      grep('<div class="svg">', x = _, Value = TRUE)
    if (length(searchResult) >= 1) {
      svgHTMLFiles[[length(svgHTMLFiles) + 1]] <- list(file = file)
    }
  }
  svgHTMLFiles
}
