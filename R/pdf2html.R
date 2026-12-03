.CheckForPython27 <- # ripe for removal
  function() {
    PyPath <- Sys.which("python")
  }


.AddHeadingTags <-
  function(htmlfile, outfile = htmlfile, LowestHeadingLevel) {
    InFile <- readLines(htmlfile)
    TagDetails <- .FindHeadingSizes(htmlfile)
    for (i in seq_len(min(length(TagDetails$Sizes), LowestHeadingLevel))) {
      cat(
        "Font size",
        TagDetails$Sizes[i],
        "being turned into",
        TagDetails$HeadingTags[i],
        "\n"
      )
      TempText <- gsub(
        paste0('(.*)font-size:', TagDetails$Sizes[i], 'px">(.*)'),
        paste0(
          "\\1font-size:",
          TagDetails$Sizes[i],
          'px"><',
          TagDetails$HeadingTags[i],
          ">\\2</",
          TagDetails$HeadingTags[i],
          ">"
        ),
        InFile
      )
      InFile <- TempText
    }
    writeLines(TempText, outfile)
  }

.FindHeadingSizes <-
  function(htmlfile) {
    InFile <- readLines(htmlfile)
    tempText <- gsub("(.*)font-size:([0-9]+)px(.*)", "\\2", InFile)
    TextSize <- suppressWarnings(as.integer(tempText))
    TextSize[1] <- 0
    for (i in 2:length(TextSize)) {
      TextSize[i] <- ifelse(is.na(TextSize[i]), TextSize[i - 1], TextSize[i])
    }
    SizeFreqs <- tapply(TextSize, TextSize, length)
    BodySize <- as.integer(names(SizeFreqs)[which.max(SizeFreqs)])
    SizesUsed <- as.integer(names(SizeFreqs))
    HSizes <- SizesUsed[SizesUsed > BodySize]
    return(list(
      Sizes = sort(HSizes, TRUE),
      HeadingTags = paste0("h", seq_along(HSizes))
    ))
  }

.DoubleGrave2LeftQuote <-
  function(htmlfile, outfile = htmlfile) {
    InFile <- readLines(htmlfile)
    tempText <- gsub("(.*)``(.*)", '\\1"\\2', InFile)
    writeLines(tempText, outfile)
  }

.AddParagraphTagsBetweenDivs <-
  function(htmlfile, outfile = htmlfile) {
    InFile <- readLines(htmlfile)
    tempText <- gsub("(.*)</div><div(.*)", "\\1</div><p><div\\2", InFile)
    writeLines(tempText, outfile)
  }

.PageNumbers2Headings <-
  function(htmlfile, outfile = htmlfile, HeadingTag = "h6") {
    InFile <- readLines(htmlfile)
    tempText <- gsub(
      "(.*)Page ([0-9]+)</a>(.*)",
      paste0("\\1<", HeadingTag, ">Page \\2</", HeadingTag, "></a>\\3"),
      InFile
    )
    writeLines(tempText, outfile)
  }


.FindLastPage <-
  function(htmlfile) {
    ReadIn <- readLines(htmlfile)
    NLines <- length(ReadIn)
    PageHooks <- ReadIn[NLines - 1]
    SepPageHooks <- unlist(strsplit(PageHooks, '">'))
    NSepPageHooks <- length(SepPageHooks)
    LastPageNo <- as.integer(unlist(strsplit(
      SepPageHooks[NSepPageHooks],
      "</a>"
    ))[1])
    return(LastPageNo)
  }

.RemoveLigatures <-
  function(infile, outfile = infile) {
    shell(paste0(
      'python "',
      file.path(system.file(
        "Python/latin2html.py",
        package = "BrailleR"
      )),
      '" "',
      infile,
      '" > "',
      outfile,
      '"'
    ))
    return(invisible(NULL))
  }

.PullPDFMinerUsingPip <-
  function() {
    if (shell('python -c "import pdfminer"') == 0) {
      system("pip install -U pdfminer")
    } else {
      system("pip install pdfminer")
    }
    return(invisible(TRUE))
  }


.IsPDFMinerAvailable <-
  function() {
    Success <- FALSE
    if (TestPython() && shell('python -c "import pdfminer"') == 0) {
      Success <- TRUE
    } else {
      if (TestPython()) {
        Success <- .PullPDFMinerUsingPip()
      } else {
        .NeedsPython()
      }
    }
    return(invisible(Success))
  }


#' @title Convert a pdf file to html
#'
#' @description A blind user often has difficulty reading the content provided in pdf files. This tool is quite experimental at this stage.
#'
#' @usage Pdf2HTML(pdffile, htmlfile=sub(".pdf", ".html", pdffile), HeadingLevels=4, PageTag="h6")
#'
#' @param pdffile A pdf file to be converted.
#' @param htmlfile The filename for the resulting html; default is to change the file extension.
#' @param HeadingLevels The depth of heading level to include; tags h1, h2, h3... are used.
#' @param PageTag Which tag to use for replacing page numbers; default is h6, but any tag could be used.
#'
#' @details A Python 2.7 module is the basis for the conversion. Some post-processing can be done to further enhance the readability of the resulting html file.
#'
#' The lower-case name `pdf2html` is kept as an alias so that existing code
#' still works.
#'
#' @return Logical: Has the conversion completed. Note that this does not mean the result is totally useful as this will depend on the quality of the input file.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @name pdf2html
#' @aliases Pdf2HTML
#' @export
Pdf2HTML <-
  function(
    pdffile,
    htmlfile = sub(".pdf", ".html", pdffile),
    HeadingLevels = 4,
    PageTag = "h6"
  ) {
    .ExperimentalFunction()
    Success <- FALSE
    if (.IsPDFMinerAvailable()) {
      shell(paste("pdf2txt.py -O TempDir -o tempfile.html -t html", pdffile))
      .RemoveLigatures("tempfile.html", htmlfile)
      file.remove("tempfile.html")
      .AddHeadingTags(htmlfile, LowestHeadingLevel = HeadingLevels)
      .PageNumbers2Headings(htmlfile, outfile = htmlfile, HeadingTag = PageTag)
      Success <- TRUE
    } else {
      .NoConversion()
    }
    return(invisible(Success))
  }

#' @export
pdf2html <- Pdf2HTML
