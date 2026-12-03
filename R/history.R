# as supplied by Duncan Murdoch
# is pretty much the utils::history with use of file.edit() at the end.

#' @title View the history of the current workspace
#'
#' @description A substitute for the history function from the \pkg{utils} package.
#'
#' @usage history(max.show = 25, reverse = FALSE, pattern, ...)
#'
#' @param max.show The maximum number of lines to show. Inf will give all of the currently available history.
#' @param reverse logical. If true, the lines are shown in reverse order. Note: this is not useful when there are continuation lines.
#' @param pattern A character string to be matched against the lines of the history. When supplied, only unique matching lines are shown.
#' @param ... Arguments to be passed to grep when doing the matching.
#'
#' @details This function exists because the standard history function in the \pkg{utils} package opens the internal pager that cannot be used by a blind person's screen reading software.
#'
#' @return Nothing is returned to the workspace. This function exists for the creation and viewing of the temporary file that holds the list of commands issued in the current workspace.
#'
#' @author Duncan Murdoch, with testing by  A. Jonathan R. Godfrey.
#'
#' @seealso the original [`history`][utils::history] function.
#'
#' @name history
#' @export
history =
    function(max.show = 25, reverse = FALSE, pattern, ...) {
      file1 <- tempfile("Rrawhist")
      savehistory(file1)
      rawhist <- readLines(file1)
      unlink(file1)
      if (!missing(pattern))
        rawhist <- unique(grep(pattern, rawhist, value = TRUE, ...))
      nlines <- length(rawhist)
      if (nlines) {
        inds <- max(1, nlines - max.show):nlines
        if (reverse) inds <- rev(inds)
      } else
        inds <- integer()
      file2 <- tempfile("hist")
      writeLines(rawhist[inds], file2)
      file.edit(file2)
    }
