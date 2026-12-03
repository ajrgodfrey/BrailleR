#' @title Open a data object in your chosen spreadsheet software
#'
#' @description The chosen data object (data.frame, matrix, or vector) is stored in a temporary csv file. The file is opened while the R terminal/console is suspended until the &lt;enter&gt; key is pressed. This should be done once the spreadsheet software has been closed so that the temporary file is removed and the data object gets updated from the edited csv file. The user must save the csv file if changes are made.
#'
#' @usage DataViewer(x, Update = FALSE, New = NULL, Filename = NULL)
#'
#' @param x an object of class data.frame, matrix, or vector. A check is made for this condition.
#' @param Update Logical. Will changes made in the spreadsheet editor be returned to the R session.
#' @param New If Update=TRUE, the original object will be replaced unless a name for a new object is given. N.B. the default is to overwrite the original object.
#' @param Filename Provide a filename if desired. N.B. this does not guarantee that the csv file will be kept. Do not use this function as a shortcut for saving csv files.
#'
#' @details The following steps should be taken if the intention is to view and possibly edit a data.frame, matrix, or vector:
#'
#' There are a few quirks with respect to variables that could be interpreted as factors. The process of updating is to write a csv file using code [write.csv][write.csv]() and then read it back using code [read.csv][read.csv]() after it has been edited. Users must be aware that factors may not register as such, or that character vectors may be interpreted as factors.
#'
#' @return If code Update=TRUE and code New=NULL, the original data object is overwritten. To create a new object the user must specify  code New.
#'
#' @author A. Jonathan R. Godfrey \email{a.j.godfrey@massey.ac.nz}
#'
#' @examples
#' \donttest{
#' data(airquality)
#' DataViewer(airquality, Update=TRUE, New="NewAirQuality")
#' }
#'
#' @name DataViewer
#' @export
DataViewer =
    function(x, Update = FALSE, New = NULL, Filename = NULL) {
      # only for interactive sessions
      if (interactive()) {
        # check here that x is one of data.frame, matrix, or a vector.
        if (!is.data.frame(x) & !is.matrix(x) & !is.vector(x)) {
          .NotViewable() 
        }
        if (is.null(Filename)) {
          Filename = tempfile(pattern = "DV-", tmpdir = ".", fileext = ".csv")
        }
        write.csv(x, file = Filename)
        browseURL(Filename)

        readline( # waits for return value normally
            "Press <enter> once the viewing and editing is completed. \nOtherwise the temporary file will not be removed.")

        if (Update) {
          if (is.null(New)) {
            New = "New"
          }

          BringBack = read.csv(Filename, row.names = 1)
          # check for class of x
          if (is.matrix(x)) {
            BringBack = as.matrix(BringBack)
          }
          if (is.vector(x)) {
            BringBack = BringBack[, 1]
          }
          assign(New, BringBack, envir = parent.frame())
        }  # end Update

        file.remove(Filename)
      }  # end interactive
          else {
        .InteractiveOnly()
      }  # end not interactive
      invisible(NULL)
    }  # end function
