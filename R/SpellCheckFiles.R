## need to fix this to revert to spelling package

#' @title Spell checking a file or all files within a specified folder
#'
#' @description Check spelling using hunspell. A new print method is also used.
#'
#' @usage SpellCheckFiles(file = ".", ignore = character(),
#'     local.ignore = TRUE, global.ignore = TRUE)
#'
#' \method{print}{wordlist}(x, ...)
#'
#' @param file The filename of an individual file, or an individual folder.
#' @param ignore The character vector of words to be ignored by hunspell
#' @param local.ignore Use a local file of words to be ignored. This file has the same name as the file with .ignore.txt tacked on the end and is colocated with the file being checked. If the file argument is set to a folder then the local.ignore can be set to the name of a file in the current working directory.
#' @param global.ignore Use the global word list called words.ignore.txt found in the MyBrailleR folder
#' @param x the object to be printed
#' @param ... other parameters pass to the print method
#'
#' @details The global list of words to be ignored needs to be saved in the user's MyBrailleR folder. It can be updated as often as the user likes. It should have one word per line, and contain no space, tab or punctuation characters.
#'
#' @return A list object with each item of the list being the findings from spell checking each file. The words not found in the dictionary are given as well as the line numbers where they were found.
#'
#' @author A. Jonathan R. Godfrey wrote these functions but leaned heavily on functions found in the devtools package.
#'
#' @seealso The hunspell package and functions therein.
#'
#' @name SpellCheckFiles
#' @aliases print.wordlist
#' @export
SpellCheckFiles =
    function(file = ".", ignore = character(), local.ignore = TRUE,
             global.ignore = TRUE) {
      ignore <- c(hunspell::en_stats, ignore)
      if (global.ignore) {
        globalIgnoreFile =
            paste0(getOption("BrailleR.Folder"), "words.ignore.txt")
        if (file.exists(globalIgnoreFile)) {
          ignore = c(ignore, read.table(globalIgnoreFile,
                                        colClasses = "character")[, 1])
        }
      }
      if (dir.exists(file)) {
        filenames = list.files(file)
        checkFiles <- normalizePath(paste0(file, "/", filenames))
        if (file.exists(as.character(local.ignore))) {
          ignore =
              c(ignore, read.table(local.ignore, colClasses = "character")[, 1])
        }
      } else {
        filenames = checkFiles <- file
        localIgnoreFile = paste0(filenames, ".ignore.txt")
        if (file.exists(localIgnoreFile)) {
          ignore = c(ignore,
                     read.table(localIgnoreFile, colClasses = "character")[, 1])
        }
      }
      # a little hack because Hadley doesn't want to export spell_check_files  from the devtools package
#      NS = getNamespace("devtools")
#      spell_check_file = get("spell_check_file", NS)
      checkLines = list()
      checkLines <- lapply(
          checkFiles, spelling::spell_check_files, ignore = ignore, dict="en_us")
      names(checkLines) = filenames
      class(checkLines) = c("wordlist", "data.frame")
      return(checkLines)
    }





#' @export print.wordlist
#' @exportS3Method print wordlist
print.wordlist =
    function(x, ...) {
      for (i in 1:length(x)) {
        cat(paste0("File: ", names(x)[i], "\n"))
        cat(paste0(names(x[[i]]), " ", gsub(",", " ", x[[i]]), "\n"))
      }
    return(invisible(x))
    }

