#' @export
MyBrailleR = function(){
      if (interactive()) {
        if (.Platform$OS.type == "windows") {
          browseURL(getOption("BrailleR.Folder"))
        } else {
          .WindowsOnly()
        }
      } else {
        .InteractiveOnly()
      }
return(invisible(NULL))
}

#' @title Open standard Windows tools quickly
#'
#' @description Many standard Windows tools can be opened from the Run dialogue, but this starts them in the standard locations, when R users may want them opened or saved in the current working directory.
#'
#' @usage Notepad(file = "")
#'
#' @param file A character string for the file to be opened; it will be created if it does not yet exist.
#'
#' @details If a file specified does not yet exist in the current folder, the standard notepad editor  asks the user if a new file is wanted.
#'
#' @return NULL. The functions are for their external effects only. Control is still available in the R console/terminal.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @name Notepad
#' @rdname notepad
#' @aliases notepad Explorer explorer cmd CMD
#' @export Notepad notepad
Notepad = notepad = function(file=""){
      if (interactive()) {
        if (.Platform$OS.type == "windows") {
shell(paste('notepad', file), wait=FALSE)
        } else {
          .WindowsOnly()
        }
      } else {
        .InteractiveOnly()
      }
return(invisible(NULL))
}



#' @export Explorer explorer
Explorer = explorer = function(){
      if (interactive()) {
        if (.Platform$OS.type == "windows") {
shell('explorer "."', wait=FALSE)
        } else {
          .WindowsOnly()
        }
      } else {
        .InteractiveOnly()
      }
return(invisible(NULL))
}


#' @export CMD cmd
CMD = cmd = function(){
      if (interactive()) {
        if (.Platform$OS.type == "windows") {
shell('cmd', wait=FALSE)
        } else {
          .WindowsOnly()
        }
      } else {
        .InteractiveOnly()
      }
return(invisible(NULL))
}

