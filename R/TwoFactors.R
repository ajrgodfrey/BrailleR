## Last Edited: 7/12/22

#' @title A convenience function for a two-way analysis
#'
#' @description Prepares an analysis of a data set with one response and two predictors that are both factors. An interaction between the two factors is also allowed for. The function creates a number of graphs and tables relevant for the analysis.
#'
#' @usage TwoFactors(Response, Factor1, Factor2, Inter = FALSE, HSD = TRUE,
#'    AlphaE = getOption("BrailleR.SigLevel"), Data = NULL, Filename = NULL,
#'     Folder = NULL, VI = getOption("BrailleR.VI"), Latex = getOption("BrailleR.Latex"),
#'     View = getOption("BrailleR.View"), Modern=TRUE)
#'
#' @param Response Name of the continuous response variable.
#' @param Factor1,Factor2 Name the two factors to be included.
#' @param Inter Logical: Should the interaction of the two factors be included?
#' @param HSD Logical: Should Tukey's HSD be evaluated for the data?
#' @param AlphaE The family-wise Type I error rate for Tukey's HSD calculations.
#' @param Data Name the data.frame that includes the three variables of interest.
#' @param Filename Name of the Rmarkdown and HTML files to be created. A default will be created that uses the names of the variables if this is left set to NULL.
#' @param Folder Name of the folder to store graph and LaTeX files. A default will be created based on the name of the data.frame being used.
#' @param VI Logical: Should the VI method for blind users be employed?
#' @param Latex Logical: Should the tabulated sections be saved in LaTeX format?
#' @param View Logical: Should the HTML file be opened for inspection?
#' @param Modern Logical: Should the graphics be created using ggplot?
#'
#' @details to complete
#'
#' @return This function is used for creation of the files saved in the working directory and a few of its subdirectories.
#'
#' @author Timothy P. Bilton and A. Jonathan R. Godfrey
#'
#' @seealso The [`OneFactor`] script was the basis for this function;.
#'
#' @name TwoFactors
#' @export
TwoFactors <-
  function(
    Response,
    Factor1,
    Factor2,
    Inter = FALSE,
    HSD = TRUE,
    AlphaE = getOption("BrailleR.SigLevel"),
    Data = NULL,
    Filename = NULL,
    Folder = NULL,
    VI = getOption("BrailleR.VI"),
    Latex = getOption("BrailleR.Latex"),
    View = getOption("BrailleR.View"),
    Modern = TRUE
  ) {

    .MovingToPackageIsPlanned("NVDA")

    # Check inputs are right form
    if (length(Response) == 1) {
      if (is.character(Response)) {
        ResponseName <- Response
      }
    } else {
      ResponseName <- as.character(match.call()$Response)
    }
    if (length(Factor1) == 1) {
      if (is.character(Factor1)) {
        Factor1Name <- Factor1
      }
    } else {
      Factor1Name <- as.character(match.call()$Factor1)
    }
    if (length(Factor2) == 1) {
      if (is.character(Factor2)) {
        Factor2Name <- Factor2
      }
    } else {
      Factor2Name <- as.character(match.call()$Factor2)
    }
    if (is.null(Data)) {
      Data <- data.frame(get(ResponseName), get(Factor1Name), get(Factor2Name))
      names(Data) <- c(ResponseName, Factor1Name, Factor2Name)
      DataName <- paste0(ResponseName, ".", Factor1Name)
      assign(
        paste0(ResponseName, ".", Factor1Name, ".", Factor2Name),
        Data,
        envir = parent.frame()
      )
    } else {
      if (length(Data) == 1) {
        if (is.character(Data)) {
          DataName <- Data
        }
        Data <- get(DataName)
      } else {
        DataName <- as.character(match.call()$Data)
      }
      if (!is.data.frame(Data)) .NotADataFrame()
    }

    with(Data, {
      if (!is.numeric(get(ResponseName))) {
        .ResponseNotNumeric()
      }
      if (!is.vector(get(ResponseName))) {
        .ResponseNotAVector()
      }
      if (!is.factor(get(Factor1Name))) {
        .FactorNotFactor(which = "first")
      }
      if (!is.factor(get(Factor2Name))) {
        .FactorNotFactor(which = "second")
      }
    }) # end data checking

    if (VI) {
      VIOpenText <- "VI("
      VICloseText <- ")"
    } else {
      VIOpenText <- ""
      VICloseText <- ""
    }

    if (Latex) {
      LatexOpenText <- "VI("
      LatexCloseText <- ")"
    } else {
      LatexOpenText <- ""
      LatexCloseText <- ""
    }

    # create folder and filenames
    if (is.null(Folder)) {
      Folder <- DataName
    }

    if (Folder != "" && !file.exists(Folder)) {
      dir.create(Folder)
    }

    if (is.null(Filename)) {
      Filename <-
        paste0(
          ResponseName,
          '.',
          Factor1Name,
          '.',
          Factor2Name,
          '-TwoFactors',
          .Ifelse(Inter, "WithInt", "NoInt"),
          '.Rmd'
        )
    }

    # start writing to the R markdown file
    cat(
      paste0(
        '# Analysis of the ',
        DataName,
        ' data, using ',
        ResponseName,
        ' as the response variable and the variables ',
        Factor1Name,
        .Ifelse(Inter, ", ", " and "),
        Factor2Name,
        .Ifelse(Inter, ", and their interaction", ""),
        ' as factors.
#### Prepared by ',
        getOption("BrailleR.Author"),
        '  \n\n'
      ),
      file = Filename
    )

    cat(
      paste0(
        '```{r setup, purl=FALSE, include=FALSE}
',
        .Ifelse(VI, "library(BrailleR)", ""),
        .Ifelse(Modern, "\nlibrary(tidyverse)\nlibrary(ggfortify)", ""),
        '
knitr::opts_chunk$set(dev=c("png", "pdf", "postscript", "svg"))
knitr::opts_chunk$set(echo=FALSE, comment="", fig.path="',
        Folder,
        '/',
        ResponseName,
        '.',
        Factor1Name,
        '.',
        Factor2Name,
        '-", fig.width=7)
```

<!--- IMPORTANT NOTE: This Rmd file does not yet import the data it uses. 
You will need to add a data import command of some description into the next R chunk to use the file as a stand alone file. --->

```{r importData}
```

## Group summaries

```{r GroupSummary}
attach(',
        DataName,
        ')
Data.Mean <- aggregate(',
        ResponseName,
        ', list(',
        Factor1Name,
        ', ',
        Factor2Name,
        '), mean, na.rm=TRUE)
colnames(Data.Mean) = c("',
        Factor1Name,
        '","',
        Factor2Name,
        '", "Mean")
Data.StDev <- aggregate(',
        ResponseName,
        ', list(',
        Factor1Name,
        ', ',
        Factor2Name,
        '), sd, na.rm=TRUE)
nNonMissing <- function(x){
    length(na.omit(x)) # length() includes NAs
}
Data.n <- aggregate(',
        ResponseName,
        ', list(',
        Factor1Name,
        ', ',
        Factor2Name,
        '), nNonMissing)
Data.StdErr = Data.StDev[,3]/sqrt(Data.n[,3])
detach(',
        DataName,
        ')
DataSummary = cbind(Data.Mean, Data.StDev[,3], Data.n[,3], Data.StdErr)
colnames(DataSummary) = c("',
        Factor1Name,
        ' Level", "',
        Factor2Name,
        ' Level", "Mean", "Standard deviation", "n", "Standard error")
```

The ratio of the largest group standard deviation to the smallest is `r round(max(Data.StDev[,3])/min(Data.StDev[,3]),2)`

```{r PrintSummary, results="asis", purl=FALSE}
kable(as.matrix(DataSummary), row.names=FALSE)
```  \n\n'
      ),
      file = Filename,
      append = TRUE
    )

    ######## Fit the anova model

    cat(
      paste0(
        '## Two-way Analysis of Variance

```{r TwoWayANOVA}
MyANOVA <- aov(',
        ResponseName,
        '~',
        Factor1Name,
        .Ifelse(Inter, "*", "+"),
        Factor2Name,
        ', data=',
        DataName,
        ')
',
        .Ifelse(VI, "VI(MyANOVA)", ""),
        '
summary(MyANOVA)
if(length(unique(Data.n[,3]))!=1){
MyANOVA2 <- aov(',
        ResponseName,
        '~',
        Factor2Name,
        .Ifelse(Inter, "*", "+"),
        Factor1Name,
        ', data=',
        DataName,
        ')
',
        .Ifelse(VI, "VI(MyANOVA2)", ""),
        '
summary(MyANOVA2)
}
```  \n\n'
      ),
      file = Filename,
      append = TRUE
    )

    cat('\n\n## Residual Analysis\n\n', file = Filename, append = TRUE)
    ResidualText <- .Ifelse(
      Modern,
      .GetModernStyleResidualText(ModelName = "MyANOVA"),
      .GetOldStyleResidualText(ModelName = "MyANOVA")
    )
    cat(ResidualText, file = Filename, append = TRUE)

    cat(
      '\n\n## Tests for homogeneity of Variance \n\n',
      file = Filename,
      append = TRUE
    )

    if (Inter) {
      cat(
        paste0(
          '```{r BartlettTest}
bartlett.test(',
          ResponseName,
          '~interaction(',
          Factor1Name,
          ',',
          Factor2Name,
          '), data=',
          DataName,
          ')
``` 

```{r FlignerTest}
fligner.test(',
          ResponseName,
          '~interaction(',
          Factor1Name,
          ',',
          Factor2Name,
          '), data=',
          DataName,
          ')
``` \n\n'
        ),
        file = Filename,
        append = TRUE
      )
    } else {
      cat(
        paste0(
          '```{r BartlettTest}
bartlett.test(',
          ResponseName,
          '~',
          Factor1Name,
          ', data=',
          DataName,
          ')
bartlett.test(',
          ResponseName,
          '~',
          Factor2Name,
          ', data=',
          DataName,
          ')
``` 

```{r FlignerTest}
fligner.test(',
          ResponseName,
          '~',
          Factor1Name,
          ', data=',
          DataName,
          ')
fligner.test(',
          ResponseName,
          '~',
          Factor2Name,
          ', data=',
          DataName,
          ')
``` \n\n'
        ),
        file = Filename,
        append = TRUE
      )
    }

    # Tukey HSD output and plots
    if (HSD) {
      cat(
        paste0(
          '## Tukey Honestly Significant Difference test 

```{r TukeyHSD, fig.cap="Plot of Tukey HSD"}
MyHSD <- TukeyHSD(MyANOVA, ordered=TRUE, conf.level=',
          1 - AlphaE,
          ')
',
          .Ifelse(VI, 'VI(MyHSD)', ""),
          '
MyHSD
plot( MyHSD )
``` \n\n'
        ),
        file = Filename,
        append = TRUE
      )
    }

    if (Latex) {
      cat(
        paste0(
          '```{r DataSummaryTex, purl=FALSE}
library(xtable)
ThisTexFile = "',
          Folder,
          '/',
          ResponseName,
          '.',
          Factor1Name,
          '.',
          Factor2Name,
          '-GroupSummary.tex"
TabCapt = "Summary statistics for ',
          ResponseName,
          ' by level of ',
          Factor1Name,
          ' and ',
          Factor2Name,
          '"
print(xtable(DataSummary, caption=TabCapt, label="',
          ResponseName,
          'GroupSummary", digits=4, align="llrrrrr"), include.rownames = FALSE, file = ThisTexFile)
```  

```{r ANOVA-TEX, purl=FALSE}
ThisTexFile = "',
          Folder,
          '/',
          ResponseName,
          '-',
          Factor1Name,
          '-',
          Factor2Name,
          .Ifelse(Inter, "WithInt", "NoInt"),
          '-ANOVA.tex"
TabCapt = "Two-way ANOVA for ',
          .SimpleCap(ResponseName),
          ' with the group factors ',
          .SimpleCap(Factor1Name),
          ' and ',
          .SimpleCap(Factor2Name),
          .Ifelse(
            Inter,
            ", as well as their interaction",
            " without their interaction"
          ),
          '.
print(xtable(MyANOVA, caption=TabCapt, label="',
          ResponseName,
          '-',
          Factor1Name,
          '-ANOVA", digits=4), file = ThisTexFile)
```  \n\n'
        ),
        file = Filename,
        append = TRUE
      )
    } # end LaTeX table creation

    # finish writing markdown and process the written file into html and an R script
    knit2html(
      Filename,
      quiet = TRUE,
      meta = list(css = FindCSSFile(getOption("BrailleR.Style")))
    )
    file.remove(sub(".Rmd", ".md", Filename))
    purl(Filename, quiet = TRUE, documentation = 0)
    if (View) browseURL(sub(".Rmd", ".html", Filename))
  } # end of TwoFactors function
