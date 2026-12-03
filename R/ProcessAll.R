#' @export
ProcessAllRmd <- function(dir = ".", method = "render") {
  if (dir.exists(dir)) {
    FileSet <- list.files(dir, pattern = "\\.Rmd$", full.names = TRUE)
  } else {
    .MissingFolder()
  }
  .ProcessAll(dir = dir, method = method, FileSet, Extension = ".Rmd")
  return(invisible(NULL))
}

#' @title Work flow convenience functions
#'
#' @description Time-saving functions that help create files in more useful formats for later use.
#'
#' @usage History2Rmd(file = "History.Rmd")
#' History2Qmd(file = "History.Qmd")
#'
#' R2Rmd(ScriptFile)
#' R2Qmd(ScriptFile)
#'
#' ProcessAllMd(dir =".")
#' ProcessAllRmd(dir =".", method = "render")
#'
#' RemoveBOM(file)
#'
#' @param dir The directory to find files.
#' @param file the name of the file to be created or modified.
#' @param method The method used to process Rmd files; one of "render" or "knit2html".
#' @param ScriptFile the R script to be processed into the R markdown file.
#'
#' @details The History2Rmd() function was intended for turning a short interactive R session into an R markdown file. Lines of code are all separated into distinct code chunks in the Rmd file. the resulting file will need to be edited if commands have spanned more than one line.
#'
#' The R2Rmd() function does try to limit the number of blank lines copied from the R script into the Rmarkdown file. The Rmd file may need some editing.
#'
#' Once all Rmd files have been edited, the user can have all the Rmd files in a folder processed using ProcessAllRmd(). A similar function ProcessAllMd() exists to process any plain markdown files which do not need knitting.
#'
#' @return NULL. These functions are for creating files in the current working directory.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @seealso These functions were inspired by the [`spin`][knitr::spin] functionality of the \pkg{knitr} package. You may wish to move onto using it for more features.
#'
#' @name MakeRmdFiles
#' @aliases NULL History2Qmd History2Rmd ProcessAllMd ProcessAllRmd R2Qmd R2Rmd RemoveBOM rnw2Rmd
#' @export
ProcessAllMd <- function(dir = ".") {
  if (dir.exists(dir)) {
    FileSet <- list.files(dir, pattern = "\\.md$", full.names = TRUE)
  } else {
    .MissingFolder()
  }
  .ProcessAll(dir = dir, FileSet = FileSet, Extension = ".md")
  return(invisible(NULL))
}

.ProcessAll <- function(
  dir = ".",
  method = "render",
  FileSet,
  Extension = ".Rmd"
) {
  for (i in FileSet) {
    Outfile <- sub(Extension, ".html", i)
    if (file.mtime(i) > file.mtime(Outfile) || !file.exists(Outfile)) {
      RemoveBOM(i)
      if (method == "render") {
        rmarkdown::render(i, output_format = "all")
      } else if (method == "knit2html") {
        knitr::knit2html(i)
      } else {
        .MissingMethod()
      }
    }
  }
  return(invisible(NULL))
}
