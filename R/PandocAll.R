#' @title Convert files using pandoc.
#'
#' @description Convert all files in the current working directory of one type into another type using Pandoc.
#'
#' @usage PandocAll(intype = "docx", outtype = "html")
#'
#' @param intype,outtype File formats denoted using the standard extensions.
#'
#' @details This will over-write existing files. It was intended to take MS Word files and convert to HTML, but other conversions are possible. See the pandoc documentation for full details.
#'
#' @return Files will be created in the current working directory. CRAN policy says you must have been informed that this is happening. This help file is your warning.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @references Extensive guidance on using pandoc is available
#'
#' @name PandocAll
#' @export
PandocAll <- function(intype = "docx", outtype = "html") {
  FileList <- list.files(pattern = paste0(".", intype))

  for (i in FileList) {
    Outfile <- sub(paste0(".", intype), paste0(".", outtype), i)
    if (file.mtime(i) > file.mtime(Outfile) || !file.exists(Outfile)) {
      shell(paste0('pandoc -s "', i, '" -o "', Outfile, '"'))
      .FileUpdated(file = Outfile, where = "in your current working directory.")
    }
  }
  return(invisible(TRUE))
}
