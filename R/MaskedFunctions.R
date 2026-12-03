#' @title Create a standard boxplot with a few extra elements added to the output object
#'
#' @description This function is a wrapper to the standard `boxplot()` function in the \pkg{graphics} package. It adds detail to the stored object so that a better text description can be formulated using the `VI()` method in the \pkg{BrailleR} package.
#'
#' @usage boxplot(x, ...)
#'
#' @param x a numeric variable.
#' @param ... additional arguments passed on to the plotting function.
#'
#' @details This function masks the function of the same name in the \pkg{graphics} package. The base R implementation does create an object, but does not give it a class attribute, the object does not store all graphical arguments that are passed to the `boxplot()` function. The functionality should be no different at all for anyone who is not using the `VI()` function to gain a more detailed text description of the boxplot. See the help page for the `graphics::boxplot()` function to get a more complete description of boxplot creation.
#'
#' @return An object of class boxplot. This class is just a placeholder for the contents of the object used to create a boxplot which would otherwise not be stored in a usable format. The class is not intended for the user; it is a tool that enables the BrailleR package to deliver a readable text version of the plot.
#'
#' @note I would love to see this function become redundant. This will happen if the extra functionality is included in the `boxplot()` function in the \pkg{graphics} package. This should be possible as the user experience will not be any different, no matter if the user is blind or sighted.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @references The problem of not including class attributes for graphs was identified in:
#' Godfrey, A.J.R. (2013) \sQuote{Statistical Software from a Blind Person's Perspective: R is the Best, but we can make it better}, The R Journal 5(1), pp73-79.
#'
#' @seealso The base R implementation of the [`boxplot`][graphics::boxplot] function should be consulted; see the entry in the \pkg{\link{graphics}} package
#'
#' @examples
#' \donttest{
#' x=rnorm(1000)
#' op = par(mfcol=c(2,1))
#' # the stamdard boxplot function returns
#' MyBoxplot=graphics::boxplot(x, main="Example boxplot (graphics package)", horizontal=TRUE)
#' MyBoxplot
#'
#' # while this version returns
#' MyBoxplot=boxplot(x, main="Example boxplot (BrailleR package)", horizontal=TRUE)
#' MyBoxplot
#' par(op)
#'
#' # The VI() method then uses the extra information stored
#' VI(MyBoxplot)
#' }
#'
#' @name boxplot
#' @export
boxplot =
    function(x, ...) {
      MC <- match.call(expand.dots = TRUE)
      MC[[1L]] <- quote(graphics::boxplot)
      names(MC)[2] = ""
      Out <- eval(MC, parent.frame())
      Out$main = as.character(MC$main)
      if (length(MC$horizontal) > 0) {
        Out$horizontal = as.logical(MC$horizontal)
      } else {
        Out$horizontal = FALSE
      }
      # then overwrite if user has specified (even if in error)
      if (length(MC$xlab) > 0) Out$xlab = as.character(MC$xlab)
      if (length(MC$ylab) > 0) Out$ylab = as.character(MC$ylab)
      Out$call = MC
      class(Out) = "boxplot"
      Out=Augment(Out)
      return(invisible(Out))
    }


#' @title Create a standard histogram with a few extra elements added to the output object
#'
#' @description This function is a wrapper to the standard `hist()` function in the \pkg{graphics} package. It adds detail to the stored object so that a better text description can be formulated using the `VI()` method in the \pkg{BrailleR} package.
#'
#' @usage hist(x, ...)
#'
#' @param x a numeric variable.
#' @param ... additional arguments passed on to the plotting function.
#'
#' @details This function masks the function of the same name in the \pkg{graphics} package. Even though the base R implementation does create an object of class histogram, the object does not store all graphical arguments that are passed to the `hist()` function. The functionality should be no different at all for anyone who is not using the `VI()` function to gain a more detailed text description of the histogram. See the help page for the graphics::hist() function to get a more complete description of histogram creation.
#'
#' @return An object of class histogram as per the `hist()` function from the \pkg{graphics} package, with the addition of any calls to the main title or axis labels.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @references Godfrey, A.J.R. (2013) \sQuote{Statistical Software from a Blind Person's Perspective: R is the Best, but we can make it better}, The R Journal 5(1), pp73-79.
#'
#' @seealso The base R implementation of the [`hist`][graphics::hist] function should be consulted, using  the entry in the \pkg{\link{graphics}} package
#'
#' @examples
#' x=rnorm(1000)
#' # the stamdard hist function returns
#' MyHist=graphics::hist(x, xlab="random normal values", main="Example histogram (graphics package)")
#' MyHist
#'
#' # while this version returns
#' MyHist=hist(x, xlab="random normal values", main="Example histogram (BrailleR package)")
#' MyHist
#'
#' # The VI() method then uses the extra information stored
#' VI(MyHist)
#'
#' @name hist
#' @export
hist = function(x, ...) {
         MC <- match.call(expand.dots = TRUE)
         MC[[1L]] <- quote(graphics::hist)
         Out <- eval(MC, parent.frame())
         if (length(MC$main) > 0) Out$main = as.character(MC$main)
         if (length(MC$sub) > 0) Out$sub = as.character(MC$sub)
         if (length(MC$xlab) > 0) Out$xlab = as.character(MC$xlab)
         if (length(MC$ylab) > 0) Out$ylab = as.character(MC$ylab)
         Out=Augment(Out)
         return(invisible(Out))
       }
