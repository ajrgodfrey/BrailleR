# functions for setting the package options as easily as possible. Most do not have arguments.

# these ones do have arguments


#' @export
ResetDefaults =
    function(Local = interactive()) {
      if (interactive()) {
        DefSettings = system.file("BrailleROptions", package = "BrailleR")
        PrefSettings =
            file.path(getOption("BrailleR.Folder"), "BrailleROptions")
        file.copy(DefSettings, PrefSettings, overwrite = TRUE)
        .OriginalDefaults()
        if (Local) file.remove("BrailleROptions")
        devtools::reload("BrailleR")
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }


#' @title Functions for setting package options.
#'
#' @description Some package options have arguments which need validation. Setting the default significance level for analyses was the first function of this kind. Setting the name of the user to be inserted into documents was the second. Others are detailed further below.
#'
#' @usage ChooseEmbosser(Embosser = "none", Permanent = interactive(), Local = interactive())
#'
#' ChooseStyle(css = "BrailleR.css", Permanent = interactive(), Local = interactive())
#' ChooseSlideStyle(css = "JGSlides.css", Permanent = interactive(), Local = interactive())
#'
#' ResetDefaults(Local = interactive())
#'
#' SetAuthor(name = "BrailleR", Permanent = interactive(), Local = interactive())
#'
#' SetBRLPointSize(pt, Permanent = FALSE, Local = interactive())
#' SetPaperHeight(Inches, Permanent = FALSE, Local = interactive())
#' SetPaperWidth(Inches, Permanent = FALSE, Local = interactive())
#'
#' SetLanguage(Language = "en_us", Permanent = interactive(), Local = interactive())
#'
#' SetMakeUpper(Upper, Permanent = interactive(), Local = interactive())
#'
#' SetPValDigits(digits, Permanent = interactive(), Local = interactive())
#'
#' SetSigLevel(alpha, Permanent = interactive(), Local = interactive())
#'
#' @param alpha The level of alpha to be used for analyses. Must be between zero and one or a warning is given and the option is not changed.
#' @param css a cascading style sheet file to be inserted in HTML documents created by convenience functions. The file must be placed in the css folder within the MyBrailleR folder created by the user when prompted, for this to work.
#' @param digits The number of decimal places to display. Must be an integer greater than one or a warning is given and the option is not changed.
#' @param Embosser the name of the embosser to be used for tactile images. Not all embossers will be immediately supported by the package. The supported embossers are listed in the relevant section below. Please contact the package maintainer to introduce a new embosser to the list of supported models.
#' @param Inches The size of the area to use for embossing. This should be the size of the embossed area not the actual size of the paper itself.
#' @param Language The character string for the language files to be used in spell checking.
#' @param Local Should the local copy of BrailleROptions be updated?
#' @param name a character string to be used for author details in various file writing functions.
#' @param Permanent Should the change be made permanent? Set to FALSE for a temporary change.
#' @param pt The point size of the chosen Braille font.
#' @param Upper Should the initial letter of variable names be capitalised in captions and filenames? Logical, initially set to TRUE.
#'
#' @details More convenience functions for BrailleR users. Most are self explanatory, but the following details should be noted.
#'
#' The Choose...() functions are used for establishing default parameters for other details. The ChooseStyle() command can be used to alter the appearance of HTML output by way of cascading style sheets. You can create your own css file and add it to your user folder called MyBrailleR before calling this function.
#'
#' The ChooseEmbosser() will look for the default settings recommended for particular types of embosser. Initial testing was done on a Tiger Premier 100 embosser manufactured by ViewPlus. The default paper size is 11 by 11.5 inches, but the recommended embossing area for graphics is 10 by 10 inches. Please submit your preferences for any embosser to the package maintainer.
#'
#'
#' The Set..() commands will let the user specify any desired value for the options as long as it is valid: Options assumed to be character strings are checked to be so, integers must be integers and a proportion must be between zero and one.
#'
#' SetPaperHeight and SetPaperWidth are temporary changes by default because some types of images are not meant to use the maximum area set down by the original default settings for an embosser. Careful experimentation may be required to get optimal results. If permanent changes are desired, then please contact the package maintainer to explain why you have made these changes so that we can help other users get the best from a wide range of embossers.
#'
#' SetPValDigits() is used for rounding purposes to avoid the use of scientific notation. It is not used for determining significance.
#'
#' @return NULL. These functions set package options.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @examples
#' # SetSigLevel(5) # not a valid alpha
#' old <- options("BrailleR.SigLevel", "BrailleR.Author")
#' SetSigLevel(0.05, Permanent=FALSE, Local=FALSE) # valid alpha value
#' SetAuthor(Permanent=FALSE, Local=FALSE)
#' SetAuthor("Jonathan Godfrey", Permanent=FALSE, Local=FALSE)
#' options(old) # restore your settings
#'
#' @name SetOptions
#' @aliases NULL ChooseEmbosser ChooseSlideStyle ChooseStyle ResetDefaults SetAuthor SetBRLPointSize SetLanguage SetMakeUpper SetPaperHeight SetPaperWidth SetPValDigits SetSigLevel
NULL

#' @export
ChooseEmbosser =
    function(
        Embosser = "none", Permanent = interactive(), Local = interactive()) {
      if (is.character(Embosser)) {
        options(BrailleR.Embosser = Embosser)
        .OptionUpdated("Embosser", Embosser)
        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.Embosser = Embosser
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.Embosser = Embosser
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .ExpectingText()
      }
      return(invisible(NULL))
    }

#' @export
ChooseSlideStyle =
    function(css = "JGSlides.css", Permanent = interactive(),
             Local = interactive()) {
      if (is.character(css)) {
        options(BrailleR.SlideStyle = css)
        if (system.file("css", css, package = "BrailleR") == "") {
          warning(
              "The file", css,
              "is not in the css folder of the BrailleR package.\nPlease put it there before re-issuing this command.\n")
        } else {
          .OptionUpdated("SlideStyle", css)
          if (Permanent) {
            Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
            OpSet$BrailleR.SlideStyle = css
            write.dcf(OpSet, file = Prefs)
            .OptionPermanent()
          }
          if (Local) {
            Prefs = "BrailleROptions"
            if (file.exists(Prefs)) {
              OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
            }
            OpSet$BrailleR.SlideStyle = css
            write.dcf(OpSet, file = Prefs)
            .OptionLocal()
          }
        }
      } else {
        .ExpectingText()
      }
      return(invisible(NULL))
    }

#' @export
ChooseStyle =
    function(css = "BrailleR.css", Permanent = interactive(),
             Local = interactive()) {
      if (is.character(css)) {
        options(BrailleR.Style = css)
        if (system.file("css", css, package = "BrailleR") == "") {
          warning(
              "The file", css,
              "is not in the css folder of the BrailleR package.\nPlease put it there before re-issuing this command.\n")
        } else {
          .OptionUpdated("Style", css)
          if (Permanent) {
            Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
            OpSet$BrailleR.Style = css
            write.dcf(OpSet, file = Prefs)
            .OptionPermanent()
          }
          if (Local) {
            Prefs = "BrailleROptions"
            if (file.exists(Prefs)) {
              OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
            }
            OpSet$BrailleR.Style = css
            write.dcf(OpSet, file = Prefs)
            .OptionLocal()
          }
        }
      } else {
        .ExpectingText()
      }
      return(invisible(NULL))
    }


#' @export
SetAuthor =
    function(
        name = "BrailleR", Permanent = interactive(), Local = interactive()) {
      if (is.character(name)) {
        options(BrailleR.Author = name)
        .OptionUpdated("Author", name)
        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.Author = name
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.Author = name
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .ExpectingText()
      }
      return(invisible(NULL))
    }


#' @export
SetBRLPointSize =
    function(pt, Permanent = FALSE, Local = interactive()) {
      if ((10 < pt) & (pt < 40)) {
        options(BrailleR.BRLPointSize = pt)
        .OptionUpdated("BRLPointSize (for the braille font)", paste0(pt, " inches"))
        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.BRLPointSize = pt
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.BRLPointSize = pt
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .NoChangeWarning("The point size must be between 10 and 40 .")
      }
      return(invisible(NULL))
    }


#' @export
SetLanguage =
    function(
        Language = "en_us", Permanent = interactive(), Local = interactive()) {
      if (is.character(Language)) {
        options(BrailleR.Language = Language)
        .OptionUpdated("Language", Language)
        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.Language = Language
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.Language = Language
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .ExpectingText()
      }
      return(invisible(NULL))
    }


#' @export
SetMakeUpper =
    function(Upper, Permanent = interactive(), Local = interactive()) {
      Upper = as.logical(Upper)
      if (is.logical(Upper)) {
        options(BrailleR.MakeUpper = Upper)
        .UpdatedSettingMSG(What="BrailleR.MakeUpper option for capitalising the initial letter of variable names", To=Upper) 

        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.MakeUpper = Upper
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.MakeUpper = Upper
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .NoChangeWarning()
      }
      return(invisible(NULL))
    }

#' @export
SetPaperHeight =
    function(Inches, Permanent = FALSE, Local = interactive()) {
      if ((5 < Inches) & (Inches < 14)) {
        options(BrailleR.PaperHeight = Inches)
        .UpdatedSettingMSG(What = "BrailleR.PaperHeight option for the height of the embossed images", To=paste(Inches, "inches"))
        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.PaperHeight = Inches
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.PaperHeight = Inches
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .NoChangeWarning("The height must be between 5 and 14 inches.")
      }
      return(invisible(NULL))
    }

#' @export
SetPaperWidth =
    function(Inches, Permanent = FALSE, Local = interactive()) {
      if ((5 < Inches) & (Inches < 14)) {
        options(BrailleR.PaperWidth = Inches)
        .UpdatedSettingMSG(What="BrailleR.PaperWidth option for the width of the embossed images", To=paste(Inches, "inches"))
        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.PaperWidth = Inches
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.PaperWidth = Inches
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .NoChangeWarning("The width must be between 5 and 14 inches.")
      }
      return(invisible(NULL))
    }



#' @export
SetPValDigits =
    function(digits, Permanent = interactive(), Local = interactive()) {
      digits = as.integer(digits)
      if (digits > 1) {
        options(BrailleR.PValDigits = digits)
        .UpdatedSettingMSG(What="BrailleR.PValDigits option for the number of decimal places to display for p values", To=digits)
        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.PValDigits = digits
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.PValDigits = digits
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .NoChangeWarning("The number of digits must be an integer greater than one")
      }
      return(invisible(NULL))
    }

#' @export
SetSigLevel =
    function(alpha, Permanent = interactive(), Local = interactive()) {
      if ((0 < alpha) & (alpha < 1)) {
        options(BrailleR.SigLevel = alpha)
        .UpdatedSettingMSG("BrailleR.SigLevel option for the level of alpha",To=alpha)
        if (Permanent) {
          Prefs = paste0(getOption("BrailleR.Folder"), "BrailleROptions")
          OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          OpSet$BrailleR.SigLevel = alpha
          write.dcf(OpSet, file = Prefs)
          .OptionPermanent()
        }
        if (Local) {
          Prefs = "BrailleROptions"
          if (file.exists(Prefs)) {
            OpSet = as.data.frame(read.dcf(Prefs, all = TRUE))
          }
          OpSet$BrailleR.SigLevel = alpha
          write.dcf(OpSet, file = Prefs)
          .OptionLocal()
        }
      } else {
        .NoChangeWarning("The level of alpha must be between 0 and 1.")
      }
      return(invisible(NULL))
    }

# functions below this point have no arguments. (yet)

#' @export
GoSighted =
    function() {
      options(BrailleR.VI = FALSE)
      .GoSightedMSG()
      return(invisible(NULL))
    }

#' @title Set package options
#'
#' @description A set of convenience functions to alter the settings that control how much output is generated and displayed by other  \pkg{BrailleR} functions.
#'
#' @usage GoBlind()
#' GoSighted()
#'
#'
#' GoAdvanced()
#' GoNovice()
#'
#' LatexOn()
#' LatexOff()
#'
#' ViewOn()
#' ViewOff()
#'
#' @details The function names should be fairly self explanatory. `GoBlind()` and `GoSighted()` control use of the `VI()` method  which provides extra information about graphical objects for the assistance of blind users; `GoAdvanced` (less verbose) and `GoNovice()` (more verbose)  control how much output a user will be given;  `ViewOn()` and `ViewOff()` are for the automatic opening of `HTML` pages created by \pkg{BrailleR} functions; and `LatexOn()` and `LatexOff()` control the production of tables into LaTeX via the \pkg{xtable} package.
#'
#' @return Nothing is returned. These functions are only used for their side effects.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @seealso See these settings applied as default arguments to [`UniDesc`]
#'
#' @name Options
#' @aliases NULL GoBlind GoSighted GoAdvanced GoNovice LatexOn LatexOff ViewOn ViewOff
#' @export
GoBlind =
    function() {
      options(BrailleR.VI = TRUE)
      .GoBlindMSG()
      return(invisible(NULL))
    }

#' @export
GoAdvanced =
    function() {
      options(BrailleR.Advanced = TRUE)
      .GoAdvancedMSG()
      return(invisible(NULL))
    }


#' @export
GoNovice =
    function() {
      options(BrailleR.Advanced = FALSE)
      .GoNoviceMSG()
      return(invisible(NULL))
    }



#' @export
ViewOn = function() {
           options(BrailleR.View = TRUE)
           .ViewOnMSG()
           return(invisible(NULL))
         }

#' @export
ViewOff =
    function() {
      options(BrailleR.View = FALSE)
      .ViewOffMSG()
      return(invisible(NULL))
    }

#' @export
LatexOn =
    function() {
      options(BrailleR.Latex = TRUE)
      .LatexOnMSG()
      return(invisible(NULL))
    }

#' @export
LatexOff =
    function() {
      options(BrailleR.Latex = FALSE)
      .LatexOffMSG()
      return(invisible(NULL))
    }

