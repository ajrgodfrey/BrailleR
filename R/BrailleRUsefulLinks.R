#' @title Open the home page for the BrailleR Project, the Google search engine, the BrailleR in Action book, or the Let's Use R Now (LURN) book in your browser
#'
#' @description Visit the BrailleR Project home page for updates, instructions on how to join the mailing list which we call BlindRUG and get the latest downloads; or the Let's Use R Now (LURN) home page to read an online manual for using R. Other commonly used websites can be accessed quickly from the R prompt using the other convenience functions.
#'
#' @usage BrailleRHome()
#'
#' BrailleRInAction()
#'
#' LURN(BlindVersion = getOption("BrailleR.VI"))
#'
#' Google()
#' google()
#'
#' R4DS()
#' r4ds()
#'
#' WriteRHome()
#'
#' @param BlindVersion Use the version of Let's Use R Now tailored to an audience of blind users.
#'
#' @details Google  is a key resource, and so should be the R for Data Science book.
#'
#' @return NULL. These functions are for opening a web page and nothing will result in the R session.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @name BrailleRUsefulLinks
#' @aliases NULL BrailleRHome BrailleRInAction LURN Google google R4DS r4ds WriteRHome
#' @export
BrailleRHome =
    function() {
      if (interactive()) {
        browseURL("https://R-Resources.massey.ac.nz/BrailleR/")
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }

#' @export
BrailleRInAction =
    function() {
      if (interactive()) {
        browseURL("https://R-Resources.massey.ac.nz/BrailleRInAction/")
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }

#' @export
LURN = function(BlindVersion = getOption("BrailleR.VI")) {
         if (interactive()) {
           if (BlindVersion) {
             browseURL("https://R-Resources.massey.ac.nz/LURNBlind/")
           } else {
             browseURL("https://R-Resources.massey.ac.nz/LURN/")
           }
         } else {
           .InteractiveOnly()
         }
         return(invisible(NULL))
       }



#' @export google Google
google = Google =
    function() {
      if (interactive()) {
        browseURL("https://www.google.com")
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }


#' @export R4DS r4ds
R4DS = r4ds  =
    function() {
      if (interactive()) {
        browseURL("http://r4ds.had.co.nz/")
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }


#' @export
WriteRHome =
    function() {
      if (interactive()) {
        browseURL("https://R-Resources.massey.ac.nz/WriteR/")
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }
