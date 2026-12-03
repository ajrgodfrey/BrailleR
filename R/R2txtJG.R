.R2txt.vars <- new.env()
.R2txt.vars$env <- new.env()
# A helper function that reset by replacing env with a new, empty environment
.R2txt.vars$reset <- function() {
  .R2txt.vars$env <- new.env()
}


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
#' txtStart(tmp)
#' summary(1:10)
#' txtStop()
#'
#' if (interactive()) {
#'   message("Output written to: ", tmp)
#'   utils::file.edit(tmp)
#' }
txtStart <- function(
  file,
  commands = TRUE,
  results = TRUE,
  append = FALSE,
  cmdfile,
  visible.only = TRUE
) {
  .Deprecated(
    msg = paste(
      "txtStart() is deprecated and will be removed in a future release.",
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

  message('Output being copied to text file,\nuse txtStop() to end.\n')
  addTaskCallback(R2txt, name = 'r2txt')
  invisible(NULL)
}

txtStop <- function() {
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

txtComment <- function(txt, cmdtxt) {
  .R2txt.vars$env$first <- TRUE
  if (!missing(txt)) {
    cat("\n", txt, "\n\n", file = .R2txt.vars$env$con)
  }
  if (!missing(cmdtxt)) {
    cat("# ", cmdtxt, "\n", file = .R2txt.vars$env$con2)
  }
}

txtSkip <- function(expr) {
  .R2txt.vars$env$first <- TRUE
  expr
}
