#' @title Find/Replace text in a file
#'
#' @description Simple wrapper functions to make it easier to replace the text in a file, possibly due to spelling errors, but perhaps to replace default text in a template file.
#'
#' @usage FindReplace(file, find, replace)
#'
#' Rnw2Rmd(file)
#'
#' UseTemplate(file, find=NULL, replace=NULL)
#'
#' UseTemplateList(newfile, fileList, find=NULL, replace=NULL)
#'
#' @param file,fileList The external (text) file, template, or list of templates  to be updated.
#' @param newfile the file to write output to
#' @param find The text to remove.
#' @param replace The text to insert.
#'
#' @details The FindReplace function is purely intended for use on an external file whereas UseTemplate is intended to take a template file from within the BrailleR package and return the updated text to the calling environment.
#'
#' Rnw2Rmd tries to replace Standard LaTeX commands and Sweave chunk headers with R markdown ones. It is NOT comprehensive, but it does get a long way towards a useful markdown file.
#'
#' Obviously the specified file must exist for these functions to work.
#'
#' @return FindReplace will replace the existing file with the updated version while UseTemplate will return a character string which will usually be pushed out to an R script or R markdown file.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @examples
#' UseTemplate("DTGroupSummary.R")
#' UseTemplate("DTGroupSummary.R", "DataName", "MyData")
#'
#' @name FindReplace
#' @aliases UseTemplate UseTemplateList
#' @export
Rnw2Rmd <- function(file) {
  .ExperimentalFunction()
  if (interactive()) {
    FindReplace(file, "<<>>=", "```{r}")
    FindReplace(file, "<<", "```{r ")
    FindReplace(file, "@", "```")
    FindReplace(file, ">>=", "}")
    FindReplace(file, "\\Sexpr{", "`{r ")
    FindReplace(file, "results=hide", 'results="hide"')
    FindReplace(file, "\\title{", "# ")
    FindReplace(file, "\\author{", "### ")
    FindReplace(file, "\\section{", "## ")
    FindReplace(file, "\\subsection{", "### ")
    FindReplace(file, "\\maketitle", "")
    FindReplace(file, "\\begin{document}", "")
    FindReplace(file, "\\ ", " ")
    FindReplace(file, "\\end{document}", "")
    FindReplace(file, "\\begin{equation}", "\n$$")
    FindReplace(file, "\\end{equation}", "$$\n")
    FindReplace(file, "\\today", "")
    FindReplace(file, "\\date{}", "")
    FindReplace(file, "\\cite{", "@")
    # clean out excessive blank lines from the end.
    Txt <- readLines(file)
    NoLines <- length(Txt)
    while (all(Txt[(NoLines - 1):NoLines] == "")) {
      NoLines <- NoLines - 1
    }
    writeLines(Txt[1:NoLines], con = file)
  } else {
    .InteractiveOnly()
  }
  return(invisible(NULL))
}
