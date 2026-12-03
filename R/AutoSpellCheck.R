
#' @title Automatic fixing of typos
#'
#' @description Fix up all those annoying typos that come up far too often.
#'
#' @usage AutoSpellCheck(file)
#'
#' @param file A vector of files to be checked
#'
#' @details The word list of typos and their corrections is called \file{AutoSpellList.csv} and is stored in the user's MyBrailleR folder. The file can be updated to meet the user's specific needs. It should not be over-written by a new installation of BrailleR.
#'
#' @return NULL. This function only affects external files.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @name AutoSpellCheck
#' @export
AutoSpellCheck =
    function(file) {
      if (interactive()) {
        if (require(BrailleR)) {
          ChangeList = read.csv(paste0(getOption("BrailleR.Folder"),
                                       "AutoSpellList.csv"))
          for (i in 1:length(ChangeList$OldString)) {
            FindReplace(file, ChangeList$OldString[i], ChangeList$NewString[i])
          }
        }
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }
