#' @title Set options for using BrailleR
#'
#' @description An interactive question-and-answer interface suitable for blind users wanting to set the options for using the BrailleR package.
#'
#' @usage GetGoing()
#'
#' @details Defaults are offered for all questions so that pressing &lt;Enter&gt; means no changes are made. Users answer yes/no questions as TRUE or FALSE respectively; the short form T or F is also allowed.
#'
#' The user can also choose to perform various setup tasks using this interface.
#'
#' @return NULL. This function is a tool for executing other functions that will set options and setup the package according to the user's wants.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @seealso All options being set through this function have specific functions that achieve the same ends. For example, see [`GoSighted`] for the options that are binary settings, or [`SetAuthor`] for options requiring a specific character or numeric value to be chosen.
#'
#' The setup functionality can be reviewed at [`MakeBatch`].
#'
#' @name GetGoing
#' @aliases GetingStarted
#' @export
GetGoing <-
  function() {
    if (interactive()) {
      .AnswerQuestionsMSG()

      .AuthorNameMSG()
      name <- readLines(n = 1)
      if (name != "") {
        SetAuthor(name)
      }

      .PValueDigitsMSG()

      digits <- as.numeric(readLines(n = 1))
      if (!is.na(digits)) {
        SetSigLevel(digits)
      }

      .DefaultSignificanceMSG()
      alpha <- as.numeric(readLines(n = 1))
      if (!is.na(alpha)) {
        SetSigLevel(alpha)
      }

      message(
        "\nThe following questions are yes/no questions. Use T or TRUE for yes, F or FALSE for no."
      )

      message(
        "\nDo you want to process R scripts and Rmd files outside R? (TRUE)"
      )
      batch <- as.logical(readLines(n = 1))
      if (is.na(batch)) {
        batch <- TRUE
      }
      if (batch) {
        MakeBatch()
      }

      message(
        "\nDo you want to incorporate output from R into LaTeX files? (TRUE)"
      )
      latex <- as.logical(readLines(n = 1))
      if (is.na(latex)) {
        latex <- TRUE
      }
      if (latex) {
        LatexOn()
      } else {
        LatexOff()
      }

      message(
        "\nDo you want to automatically open HTML files of R output? (TRUE)"
      )
      view <- as.logical(readLines(n = 1))
      if (is.na(view)) {
        view <- TRUE
      }
      if (view) {
        ViewOn()
      } else {
        ViewOff()
      }

      message(
        "\nBrailleR assumes you are blind. Is this how you will work? (TRUE)"
      )
      vi <- as.logical(readLines(n = 1))
      if (is.na(vi)) {
        vi <- TRUE
      }
      if (vi) {
        GoBlind()
      } else {
        GoSighted()
      }

      #end interactive section.
    } else {
      .InteractiveOnly()
    }
    return(invisible(NULL))
  }
