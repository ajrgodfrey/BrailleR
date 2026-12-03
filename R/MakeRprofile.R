#' @title Load BrailleR on Startup in Current Working Directory
#'
#' @description Writes the single command \dQuote{library(BrailleR)} to a .First() function in .Rprofile in the current working directory. This forces the BrailleR package to be automatically loaded when R is opened in this working directory.
#'
#' @usage MakeRprofile(Overwrite = FALSE)
#'
#' @param Overwrite Logical: Should an existing .Rprofile file be overwritten?
#'
#' @return Nothing. This function is used for its side effect of creation of a file in the current working directory. A warning message is created if the file exists and Overwrite=FALSE.
#'
#' @author A. Jonathan R. Godfrey.
#'
#' @name MakeRprofile
#' @export
MakeRprofile <-
  function(Overwrite = FALSE) {
    if (interactive()) {
      if (!file.exists(".Rprofile")) {
        Overwrite <- TRUE
      }

      if (Overwrite) {
        cat(
          '.First=function(){\n  .First.sys()\n  library(BrailleR)\n}\n',
          file = ".Rprofile"
        )

        .FileCreated(".Rprofile", "in the current working directory.")
        .AutoLoadBrailleR()
      } else {
        .FileExists(file = ".Rprofile")
        .OverWriteNeeded()
      }
    } else {
      .InteractiveOnly()
    }
    return(invisible(NULL))
  }
