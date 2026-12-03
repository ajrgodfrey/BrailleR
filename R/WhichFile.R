#' @title Find a text string  in files
#'
#' @description Which files in a folder (and its subfolders) include/exclude a given text string
#'
#' @usage WhichFile(String, Folder, fixed = TRUE, DoesExist = TRUE)
#'
#' @param String The text string or regular expression being sought.
#' @param Folder The head folder to start searching in.
#' @param fixed Fixed text string or if FALSE, a regular expression that will be passed to grep().
#' @param DoesExist If TRUE, it shows the files that do include the text string of interest; if FALSE, files that lack the search string are returned.
#'
#' @details Finding a given search string in a pile of text files is time-consuming. Finding which files lack that search string is even harder.
#'
#' @return A vector of filenames returned as character strings.
#'
#' @note This search uses readLines() which throws plenty of warnings if the files being searched across do not all end in a blank line.
#'
#' @author A. Jonathan R. Godfrey in response to a request from CRAN to add missing text to help documentation.
#'
#' @name WhichFile
#' @export
WhichFile <- function(String, Folder, fixed = TRUE, DoesExist = TRUE) {
  Files <- list.files(path = Folder, recursive = TRUE, full.names = TRUE)
  Out <- ""
  for (i in Files) {
    Text <- readLines(i)
    if (DoesExist) {
      if (any(grep(String, Text, fixed = fixed))) Out <- c(Out, i)
    } else {
      if (!any(grep(String, Text, fixed = fixed))) Out <- c(Out, i)
    }
  }
  return(Out)
}
