#' @title Improved Access for Blind Users
#'
#' @description Blind users do not have access to the graphical output from R without printing the content of graph windows to an embosser of some kind. This is not as immediate as is required for efficient access to statistical output. The functions here are created so that blind people can make even better use of R. This includes the text descriptions of graphs, convenience functions to replace the functionality offered in many GUI front ends, and experimental functionality for optimising graphical content to prepare it for embossing as tactile images.
#'
#' @details \tabular{ll}{
#' Package: \tab BrailleR\cr
#' Type: \tab Package\cr
#' Version: \tab 1.2.2 \cr
#' Date: \tab 2026-07-20\cr
#' License: \tab GPL-2\cr
#' }
#'
#' @author A. Jonathan R. Godfrey Volker Sorge, Debra Warren, Timothy P. Bilton and James Thompson with other contributions.
#'
#' Maintainer: A. Jonathan R. Godfrey &lt;a.j.godfrey@massey.ac.nz&gt;
#'
#' @references Godfrey, A.J.R. (2013) \dQuote{Statistical Software from a Blind Person's Perspective: R is the Best, but we can make it better}, The R Journal 5(1), pp73-79.
#'
#' @rawRd \docType{package}
#' @keywords package
#' @name BrailleR-package
#' @aliases BrailleR
#' @importFrom devtools reload
#' @import dplyr
#' @importFrom ggplot2 aes geom_point geom_smooth ggplot ggplot_build qplot labs ylab xlab geom_line
#' @importFrom graphics abline par plot
#' @importFrom grDevices dev.cur dev.list dev.size pdf recordPlot
#' @import grid
#' @import gridGraphics
#' @importFrom gridSVG dev.off elementGrob textNodeGrob
#' @importFrom hunspell hunspell
#' @import knitr
#' @import mathjaxr
#' @importFrom moments skewness
#' @importFrom quarto quarto_path
#' @importFrom Rdpack reprompt
#' @import rmarkdown
#' @import roloc
#' @import rolocISCCNBS
#' @importFrom spelling spell_check_files
#' @importFrom stats aggregate anova as.ts coef cor lm median na.omit qnorm rstudent sd is.ts
#' @importFrom tools Rd2ex
#' @importFrom utils browseURL capture.output create.post download.file file.edit head menu packageVersion read.csv read.table savehistory Sweave str tail unzip write.csv
#' @importFrom whisker whisker.render
#' @importFrom XML addAttributes newXMLDoc newXMLNode ensureNamespace newXMLTextNode xmlName xmlRoot saveXML getNodeSet xmlGetAttr addChildren removeChildren xmlChildren
#' @importFrom xtable xtable
NULL
