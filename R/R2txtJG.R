.R2txt.vars <- new.env()
.R2txt.vars$env <- new.env()
# A helper function that reset by replacing env with a new, empty environment
.R2txt.vars$reset <- function() {
  .R2txt.vars$env <- new.env()
}


#' @export
R2txt <- function(cmd, res, s, vis) {
  if (.R2txt.vars$env$first) {
    .R2txt.vars$env$first <- FALSE
    if (.R2txt.vars$env$res) {
      sink()
      close(.R2txt.vars$env$outcon)
      .R2txt.vars$env$outcon <- textConnection(NULL, open = 'w')
      sink(.R2txt.vars$env$outcon, split = TRUE)
    }
  } else {
    if (.R2txt.vars$env$cmd) {
      cmdline <- deparse(cmd)
      cmdline <- gsub(
        '    ',
        paste("\n", .R2txt.vars$env$continue, sep = ''),
        cmdline
      )
      cmdline <- gsub(
        '}',
        paste("\n", .R2txt.vars$env$continue, "}", sep = ''),
        cmdline
      )
      cat(
        .R2txt.vars$env$prompt,
        cmdline,
        "\n",
        sep = '',
        file = .R2txt.vars$env$con
      )
    }
    if (.R2txt.vars$env$cmdfile) {
      cmdline <- deparse(cmd)
      cmdline <- gsub('    ', "\n ", cmdline)
      cmdline <- gsub('}', "\n}", cmdline)
      cat(cmdline, "\n", file = .R2txt.vars$env$con2)
    }

    if (.R2txt.vars$env$res) {
      tmp <- textConnectionValue(.R2txt.vars$env$outcon)
      if (length(tmp)) {
        cat(tmp, sep = '\n', file = .R2txt.vars$env$con)
        sink()
        close(.R2txt.vars$env$outcon)
        .R2txt.vars$env$outcon <- textConnection(NULL, open = 'w')
        sink(.R2txt.vars$env$outcon, split = TRUE)
      }
    }
  }

  TRUE
}


#' @examples
#' tmp <- tempfile(fileext = ".txt")
#' TxtStart(tmp)
#' summary(1:10)
#' TxtStop()
#'
#' if (interactive()) {
#'   message("Output written to: ", tmp)
#'   utils::file.edit(tmp)
#' }
#' @noRd
#' @export
TxtStart <- function(
  file,
  commands = TRUE,
  results = TRUE,
  append = FALSE,
  cmdfile,
  visible.only = TRUE
) {
  .Deprecated(
    msg = paste(
      "TxtStart() is deprecated and will be removed in a future release.",
      "Please use an R Markdown or Quarto document to capture output instead."
    )
  )

  tmp <- TRUE
  if (is.character(file)) {
    if (append) {
      con <- file(file, open = 'a')
    } else {
      con <- file(file, open = 'w')
    }
    tmp <- FALSE
  } else if (any(class(file) == 'connection')) {
    con <- file
  } else {
    .NotAProperFileName()
  }
  if (tmp && isOpen(con)) {
    .R2txt.vars$env$closecon <- FALSE
  } else {
    .R2txt.vars$env$closecon <- TRUE
    if (tmp) {
      if (append) {
        open(con, open = 'a')
      } else {
        open(con, open = 'w')
      }
    }
  }
  .R2txt.vars$env$vis <- visible.only
  .R2txt.vars$env$cmd <- commands
  .R2txt.vars$env$res <- results
  .R2txt.vars$env$con <- con
  .R2txt.vars$env$first <- TRUE

  if (results) {
    .R2txt.vars$env$outcon <- textConnection(NULL, open = 'w')
    sink(.R2txt.vars$env$outcon, split = TRUE)
  }

  if (!missing(cmdfile)) {
    tmp <- TRUE
    if (is.character(cmdfile)) {
      con2 <- file(cmdfile, open = 'w')
      tmp <- FALSE
    } else if (any(class(cmdfile) == 'connection')) {
      con2 <- cmdfile
    }
    if (tmp && isOpen(con2)) {
      .R2txt.vars$env$closecon2 <- FALSE
    } else {
      .R2txt.vars$env$closecon2 <- TRUE
      if (tmp) {
        open(con2, open = 'w')
      }
    }
    .R2txt.vars$env$con2 <- con2
    .R2txt.vars$env$cmdfile <- TRUE
  } else {
    .R2txt.vars$env$cmdfile <- FALSE
  }

  .R2txt.vars$env$prompt <- unlist(options('prompt'))
  .R2txt.vars$env$continue <- unlist(options('continue'))

  options(
    prompt = paste('txt', .R2txt.vars$env$prompt, sep = ''),
    continue = paste('txt', .R2txt.vars$env$continue, sep = '')
  )

  message('Output being copied to text file,\nuse TxtStop() to end.\n')
  addTaskCallback(R2txt, name = 'r2txt')
  invisible(NULL)
}

#' @export
txtStart <- TxtStart

#' @title Save a transcript of commands and/or output to a text file.
#'
#' @description These functions save a transcript of your commands and their output to
#' a script file.
#'
#' They work as combinations of `sink` and `history` with a
#' couple of extra bells and whistles.
#'
#' They were primitive, but effective in the day; using R markdown or Quarto markdown processes is now a much superior workflow.
#'
#' @usage TxtStart(file, commands=TRUE, results=TRUE, append=FALSE, cmdfile,
#'           visible.only=TRUE)
#'
#' TxtOut(Filename=NULL)
#'
#' TxtStop()
#'
#' TxtComment(txt,cmdtxt)
#'
#' TxtSkip(expr)
#'
#' @param file Text file to save transcript in
#' @param Filename A filename to be given for the `TxtOut` command. If this is not specified, the user will be prompted for a filename. If the user presses the enter key, a filename will be automatically generated that is based on the current date and time.
#' @param commands Logical, should the commands be echoed to the
#' transcript file
#' @param results Logical, should the results be saved in the transcript
#' file
#' @param append Logical, should we append to `file` or replace it
#' @param cmdfile A filename to store commands such that it can be
#' `source`d or copied and pasted from
#' @param visible.only Should non-printed output be included, not
#' currently implemented.
#' @param txt Text of a comment to be inserted into `file`
#' @param cmdtxt Text of a comment to be inserted into `cmdfile`
#' @param expr An expression to be executed without being included in
#' `file` or `cmdfile`
#'
#' @details These functions are used to create transcript/command files of your R
#' session.  In the original \pkg{TeachingDemos} package from which the functions were obtained, there are 3 sets of functions. Those starting with
#' "txt",those starting with "etxt", and those starting with
#' wdtxt.
#'
#' The "txt" functions
#' create a plain text transcript while the "etxt" functions
#' create a text file with extra escapes and commands so that it
#' can be post processed with enscript (an external program) to
#' create a postscript file and can include graphics as well.  The
#' postscript file can be converted to pdf or other format file.
#' The "wdtxt" functions will insert the commands and results into
#' a Microsoft Word document.
#'
#' Users wishing to have the additional functionality that the "etxt" and "wdtxt" functions provide are advised to make use of the \pkg{TeachingDemos} package.
#'
#' If `results` is TRUE and `commands` is FALSE then the result
#' is similar to the results of `sink`.  If `commands`
#' is true as well then the results will show both the commands
#' and results similar to the output on the screen.  If both
#' `commands` and `results` are FALSE then pretty much
#' the only thing these functions will accomplish is to waste some
#' computing time.
#'
#' If `cmdfile` is
#' specified then an additional file is created with the commands
#' used (similar to the `history` command), this file can be
#' used with `source` or copied and
#' pasted to the terminal.
#'
#' The Start function specifies the file/directory to create and
#' starts the transcript,
#' The prompts are changed to remind you
#' that the commands/results are being copied to the transcript.
#' The Stop function stops the recording and resets the prompts.
#'
#' The `TxtOut` function is a short cut for the `TxtStart` command that uses the current date and time in the filenames for the transcript and command files. This function is not part of the \pkg{TeachingDemos} package.
#'
#' The R parser strips comments and does some reformatting so the
#' transcript file may not match exactly with the terminal
#' output.  Use the `TxtComment` functions to add a comment.  This will show up as a line offset
#' by whitespace in the transcript file.
#' If `cmdtxt` is specified then that line
#' will be inserted into `cmdfile` preceded by a hash symbol  so it
#' will be skipped if sourced or copied.
#'
#' The `TxtSkip`  function will run the
#' code in `expr` but will not include the commands or
#' results in the transcript file (this can be used for side
#' computations, or requests for help).
#'
#' The lower-case names (`txtStart`, `txtOut`, `txtStop`, `txtComment` and
#' `txtSkip`) are kept as aliases so that existing code still works.
#'
#' @return Most of these commands do not return anything of use.  The exception is:
#'
#' `TxtSkip` returns the value of `expr`.
#'
#' @note These commands do not do any fancy formatting of output, just what you
#' see in the regular terminal window.  If you want more formatted output
#' then you should look into `Sweave` or the use of markdown documents.
#'
#' Do not use these functions in combination with the \pkg{R2HTML} package or `sink`.
#'
#' @author Greg Snow, \email{greg.snow@imail.org} is the original author, but Jonathan Godfrey \email{a.j.godfrey@massey.ac.nz} is responsible for the implementation in the \pkg{BrailleR} package (including the `TxtOut()` function), and should therefore be your first point of contact with any problems. If you find the functions useful, you may wish to send  a vote of thanks in Greg's direction.
#'
#' @seealso [`sink`], [`history`],
#' [`Sweave`], the odfWeave package, the R2HTML package, the
#' R2wd package
#'
#' @examples
#' \donttest{
#' oldwd = getwd()
#' on.exit(setwd(oldwd))
#' setwd(tempdir())
#' TxtStart(tempfile())
#' TxtComment('This is todays transcript')
#' date()
#' x <- rnorm(25)
#' summary(x)
#' stem(x)
#' TxtSkip(?hist)
#' hist(x)
#' Sys.Date()
#' Sys.time()
#' TxtStop()
#' setwd(oldwd)
#' }
#'
#' @keywords character IO utilities
#' @name R2txtJG
#' @aliases NULL TxtStart TxtOut TxtStop TxtComment TxtSkip txtStart txtOut txtStop txtComment txtSkip R2txt.vars R2txt
#' @export
TxtStop <- function() {
  removeTaskCallback('r2txt')
  if (.R2txt.vars$env$closecon) {
    close(.R2txt.vars$env$con)
  }
  if (.R2txt.vars$env$cmdfile && .R2txt.vars$env$closecon2) {
    close(.R2txt.vars$env$con2)
  }
  options(prompt = .R2txt.vars$env$prompt, continue = .R2txt.vars$env$continue)
  if (.R2txt.vars$env$res) {
    sink()
    close(.R2txt.vars$env$outcon)
  }

  .R2txt.vars$reset()
  invisible(NULL)
}

#' @export
txtStop <- TxtStop

#' @export
TxtComment <- function(txt, cmdtxt) {
  .R2txt.vars$env$first <- TRUE
  if (!missing(txt)) {
    cat("\n", txt, "\n\n", file = .R2txt.vars$env$con)
  }
  if (!missing(cmdtxt)) {
    cat("# ", cmdtxt, "\n", file = .R2txt.vars$env$con2)
  }
}

#' @export
txtComment <- TxtComment

#' @export
TxtSkip <- function(expr) {
  .R2txt.vars$env$first <- TRUE
  expr
}

#' @export
txtSkip <- TxtSkip
