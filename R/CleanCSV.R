#' @title clean out unwanted white space from a  csv file
#'
#' @description A blind user may not see the white space characters surrounding text or numbers in a  csv file. These corrupt analyses and are annoying to fix.
#'
#' @usage CleanCSV(file)
#'
#' @param file A vector of files to be checked
#'
#' @details Spits out the csv file in clean form, as well as a back up copy of the original file.
#'
#' @return NULL. This function only affects external files.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @name CleanCSV
#' @export
CleanCSV =
    function(file) {
      if (interactive()) {
        for (ThisFile in file) {
          cat(paste0(ThisFile, ": "))
          if (file.exists(ThisFile)) {
            file.copy(ThisFile, paste0(ThisFile, ".bak"))
            for (FixString in c(", ", " ,", "\t,", ",\t")) {
              FindReplace(ThisFile, FixString, ",")
            }
            .Done() 
          }  # end ThisFile exists condition
              else {
            .FileDoesNotExist()
          }
        }  # end for loop for files
      }  # end interactive ondition
          else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }
