#' @title extract the example text from a help page
#'
#' @description A cut back version of example() for obtaining the text used in examples on help pages without running those examples. The function is intended to help write markdown/Sweave documents.
#'
#' @usage GetExampleText(topic, package = NULL, lib.loc = NULL, character.only = FALSE, outFile="")
#'
#' @param topic name or literal character string: the online help topic the examples of which should be run.
#' @param package a character vector giving the package names to look into for the topic, or NULL (the default), when all packages on the search path are used.
#' @param lib.loc a character vector of directory names of R libraries, or NULL. The default value of NULL corresponds to all libraries currently known. If the default is used, the loaded packages are searched before the libraries.
#' @param character.only a logical indicating whether topic can be assumed to be a character string.
#' @param outFile an optional filename to save the results into. The default is to use a temporary file.
#'
#' @details The example() code was hacked back to form this utility function. It is probably a little heavy for what is needed but it works sufficiently at the time of creation.
#'
#' @return a vector of character strings each element being one line of the examples from the corresponding help topic.
#'
#' @author The work of Martin Maechler and others got tampered with by A. Jonathan R. Godfrey
#'
#' @seealso You may wish to compare this with [`example`]
#'
#' @examples
#' cat(paste(GetExampleText(mean), collapse="\n"))
#'
#' @name GetExampleText
#' @export
GetExampleText <-
  function(
    topic,
    package = NULL,
    lib.loc = NULL,
    character.only = FALSE,
    outFile = ""
  ) {
    if (!character.only) {
      topic <- substitute(topic)
      if (!is.character(topic)) {
        topic <- deparse(topic)[1L]
      }
    }

    pkgpaths <- find.package(package, lib.loc, verbose = FALSE)

    NS <- getNamespace("utils")
    index.search <- get("index.search", NS)
    .getHelpFile <- get(".getHelpFile", NS)

    file <- index.search(topic, pkgpaths, TRUE)
    if (!length(file)) {
      warning(gettextf("no help found for %s", sQuote(topic)), domain = NA)
      return(invisible())
    }

    packagePath <- dirname(dirname(file))
    pkgname <- basename(packagePath)
    lib <- dirname(packagePath)

    if (outFile == "") {
      outFile <- tempfile("Rex")
    }
    tools::Rd2ex(
      .getHelpFile(file),
      outFile,
      commentDontrun = TRUE,
      commentDonttest = TRUE
    )

    if (!file.exists(outFile)) {
      warning(
        gettextf("%s has a help file but no examples", sQuote(topic)),
        domain = NA
      )
      return(invisible())
    }
    ExLines <- readLines(outFile)
    headerEnds <- which(ExLines == "### ** Examples")
    return(ExLines[-c(1:headerEnds)])
  }
