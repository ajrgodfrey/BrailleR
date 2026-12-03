# with much help from Gabe Becker
BrailleR <- NULL


#' @export
ShowMe <- function(file = NULL, n = 1) {
  if (interactive()) {
    if (is.null(file)) {
      file <- paste0(tempfile(), ".txt")
    }
    .SessionLogWorker(file = file, n = n)
    browseURL(file)
  } else {
    .InteractiveOnly()
  }
  return(invisible(NULL))
}


#' @export
GrabLast <- function(file = "", n = 1) {
  if (interactive()) {
    .SessionLogWorker(file = file, n = n)
  } else {
    .InteractiveOnly()
  }
  return(invisible(NULL))
}

#' @title Retrieve a copy of the console input/output
#'
#' @description Retrieve the output from the last n top level calls, or the hole current session. These functions are designed to cater for situations where the output scrolls off the screen and is no longer accessible to a screen reader user.
#'
#' @usage GrabLast(file = "", n=1)
#'
#' SessionLog(file = "", n=NULL)
#'
#' ShowMe(file = NULL, n=1)
#'
#' @param file a filename; if left unspecified, the output is printed in the console
#' @param n the number of calls to retrieve
#'
#' @details A stack of top level calls and the resulting output is stored, courtesy of a setting established on package load. These functions retrieve elements from that stack. The ShowMe() function automatically opens the file created for immediate viewing.
#'
#' @return NULL, invisibly; not the output which is either printed to the console or the file specified
#'
#' @author Gabe Becker and some very minor edits from A. Jonathan R. Godfrey
#'
#' @name SessionLog
#' @aliases GrabLast ShowMe
#' @export
SessionLog <- function(file = "", n = NULL) {
  if (interactive()) {
    .SessionLogWorker(file = file, n = NULL)
  } else {
    .InteractiveOnly()
  }
  return(invisible(NULL))
}

.SessionLogWorker <- function(file = "", n = NULL) {
  df <- .get_session_log()
  if (!is.null(n)) {
    NRows <- nrow(df)
    df <- df[(NRows + 1 - n):NRows, ]
  }
  mapply(
    function(expr, pr) {
      cat(
        c(paste(">", paste(expr, collapse = "\n")), pr, ""),
        sep = "\n",
        file = file
      )
    },
    expr = df$expr,
    pr = df$pr_output
  )
  invisible(NULL)
}


.callback <- function(expr, value, success, printed, env) {
  if (!success) {
    return(TRUE)
  }

  if (printed) {
    prout <- tryCatch(capture.output(print(value)), error = function(e) {
      "error during callback"
    })
  } else {
    prout <- ""
  }
  rw <- data.frame(
    expr = I(list(deparse(expr))),
    val_class = I(list(class(value))),
    pr_output = I(list(prout))
  )
  if (exists("session_log", env)) {
    env$session_log <- c(env$session_log, list(rw))
  } else {
    env$session_log <- list(rw)
  }
  TRUE
}


.get_session_log <- function() {
  do.call(rbind, BrailleR$session_log)
}
