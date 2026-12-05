## add this back in when the VI.anova() is done
#  ', .Ifelse(VI, "VI(", ""), 'anova(', ModelName, .Ifelse(VI,")", ""), ')

#' @title Exploration of the relationship between a response and a single predictor
#'
#' @description A convenience function for generating exploratory graphs and numeric summaries, regression analysis output, and the residual analysis of the simple linear model.
#'
#' @usage OnePredictor(Response, Predictor, Data = NULL,
#'     Filename = NULL, Folder = NULL,
#'     VI = getOption("BrailleR.VI"), Latex = getOption("BrailleR.Latex"),
#'    View = getOption("BrailleR.View"), Modern=TRUE)
#'
#' @param Response Name of the continuous response variable.
#' @param Predictor Name of the continuous response variable.
#' @param Data The data.frame that contains both the response and the factor.
#' @param Filename Name of the Rmarkdown and HTML files to be created. A default will be created that uses the names of the variables if this is left set to NULL.
#' @param Folder Name of the folder to store graph and LaTeX files. A default will be created based on the name of the data.frame being used.
#' @param VI Logical: Should the VI method for blind users be employed?
#' @param Latex Logical: Should the tabulated sections be saved in LaTeX format?
#' @param View Logical: Should the HTML file be opened for inspection?
#' @param Modern Logical: Should the graphics be created using ggplot?
#'
#' @details This function writes an R markdown file that is knitted into HTML and purled into an R script. All graphs are saved in subdirectories in png, eps, pdf and svg formats. Tabulated results can be stored in files suitable for importing into LaTeX documents.
#'
#' @return This function is used for creation of the files saved in the working directory and a few of its subdirectories.
#'
#' @author A. Jonathan R. Godfrey and Timothy P. Bilton
#'
#' @seealso Other convenience functions can be investigated via their help pages. See [`UniDesc`], [`OneFactor`], and [`TwoFactors`]
#'
#' @name OnePredictor
#' @export
OnePredictor <-
  function(
    Response,
    Predictor,
    Data = NULL,
    Filename = NULL,
    Folder = NULL,
    VI = getOption("BrailleR.VI"),
    Latex = getOption("BrailleR.Latex"),
    View = getOption("BrailleR.View"),
    Modern = TRUE
  ) {

    .MovingToPackageIsPlanned("NVDA")

    # Need to redefine the environment for VI.lm function
    VI.env <- environment(VI.lm)
    environment(VI.lm) <- environment()

    if (length(Response) == 1) {
      if (is.character(Response)) {
        ResponseName <- Response
      }
    } else {
      ResponseName <- as.character(match.call()$Response)
    }
    if (length(Predictor) == 1) {
      if (is.character(Predictor)) {
        PredictorName <- Predictor
      }
    } else {
      PredictorName <- as.character(match.call()$Predictor)
    }

    if (is.null(Data)) {
      Data <- data.frame(get(ResponseName), get(PredictorName))
      names(Data) <- c(ResponseName, PredictorName)
      DataName <- paste0(ResponseName, ".", PredictorName)
      assign(
        paste0(ResponseName, ".", PredictorName),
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

    with(Data, {
      if (!is.numeric(get(ResponseName))) {
        .ResponseNotNumeric()
      }
      if (!is.numeric(get(PredictorName))) {
        .PredictorNotNumeric()
      }
    }) # end data checking

    # create folder and filenames
    if (is.null(Folder)) {
      Folder <- DataName
    }
    if (Folder != "" && !file.exists(Folder)) {
      dir.create(Folder)
    }
    if (is.null(Filename)) {
      Filename <- paste0(
        .SimpleCap(ResponseName),
        ".",
        .SimpleCap(PredictorName),
        "-OnePredictor.Rmd"
      )
    }

    ModelName <- paste0(ResponseName, ".", PredictorName, ".lm")

    # start writing to the R markdown file
    cat(
      '# Analysis of the',
      .SimpleCap(DataName),
      'data, using',
      .SimpleCap(ResponseName),
      'as the response variable and',
      .SimpleCap(PredictorName),
      'as the single predictor.
#### Prepared by ',
      getOption("BrailleR.Author"),
      '  \n\n',
      file = Filename
    )

    cat(
      paste0(
        '```{r setup2, purl=FALSE, include=FALSE}
',
        .Ifelse(VI, "library(BrailleR)", ""),
        .Ifelse(Modern, "\nlibrary(tidyverse)\nlibrary(ggfortify)", ""),
        '
library(knitr)
opts_chunk$set(dev=c("png", "pdf", "postscript", "svg"))
opts_chunk$set(echo=FALSE, comment="", fig.path="',
        Folder,
        '/',
        .SimpleCap(ResponseName),
        '.',
        .SimpleCap(PredictorName),
        '-", fig.width=7)
```

<!--- IMPORTANT NOTE: This Rmd file does not yet import the data it uses. 
You will need to add a data import command of some description into the next R chunk to use the file as a stand alone file. --->

```{r importData}
```

## Variable summaries

The response variable is ',
        .SimpleCap(ResponseName),
        ' and the predictor variable is ',
        .SimpleCap(PredictorName),
        '.

```{r VariableSummary}
attach(',
        DataName,
        ')
SummaryResponse <- summary(na.omit(',
        ResponseName,
        '))
SummaryPredictor <- summary(na.omit(',
        PredictorName,
        '))
SummaryTable <- cbind(',
        ResponseName,
        '=SummaryResponse,',
        PredictorName,
        '=SummaryPredictor)
row.names(SummaryTable) <- c("Minimum","Lower Quartile", "Median","Mean","Upper Quartile","Maximum")
Sds <- c(sd(',
        ResponseName,
        ', na.rm=T),sd(',
        PredictorName,
        ', na.rm=T))
Nas <- c(sum(is.na(',
        ResponseName,
        ')), sum(is.na(',
        PredictorName,
        ')))
SummaryTable <- rbind(SummaryTable,"Standard Deviation"=Sds,"Missing Values"=Nas)
detach(',
        DataName,
        ')
```

```{r PrintSummary, results="asis", purl=FALSE}
kable(t(SummaryTable), row.names=T, align=rep("c",8))
```  \n\n'
      ),
      file = Filename,
      append = TRUE
    )

    if (Latex) {}

    cat('## Scatter Plot\n\n', file = Filename, append = TRUE)

    ScatterText <- .Ifelse(
      Modern,
      .GetModernStyleScatterText(
        ResponseName = ResponseName,
        PredictorName = PredictorName,
        DataName = DataName
      ),
      .GetOldStyleScatterText(
        ResponseName = ResponseName,
        PredictorName = PredictorName,
        DataName = DataName
      )
    )
    cat(ScatterText, file = Filename, append = TRUE)

    cat(
      paste0(
        '## Linear regression

```{r ',
        ModelName,
        '}
',
        ModelName,
        ' <- lm(',
        ResponseName,
        '~',
        PredictorName,
        ', data=',
        DataName,
        ')
',
        .Ifelse(VI, paste("VI(", ModelName, ")"), ""),
        '
',
        .Ifelse(VI, paste0("VI(summary(", ModelName, "))"), ""),
        '
summary(',
        ModelName,
        ')
```\n\n'
      ),
      file = Filename,
      append = TRUE
    )

    FittedText <- .Ifelse(
      Modern,
      .GetModernStyleFittedText(
        ResponseName = ResponseName,
        PredictorName = PredictorName,
        DataName = DataName,
        ModelName = ModelName
      ),
      .GetOldStyleFittedText(
        ResponseName = ResponseName,
        PredictorName = PredictorName,
        DataName = DataName,
        ModelName = ModelName
      )
    )
    cat(FittedText, file = Filename, append = TRUE)

    ResidualText <- .Ifelse(
      Modern,
      .GetModernStyleResidualText(ModelName = ModelName),
      .GetOldStyleResidualText(ModelName = ModelName)
    )
    cat(ResidualText, file = Filename, append = TRUE)

    if (VI) {
      cat(
        paste0(
          'A separate html page showing the residual analysis and model validity checking for ',
          ModelName,
          ' is at [',
          ModelName,
          '.Validity.html](',
          ModelName,
          '.Validity.html)  \n\n'
        ),
        file = Filename,
        append = TRUE
      )
    }

    cat(
      paste0(
        '### One-way Analysis of Variance

```{r ANOVA',
        ModelName,
        '}
anova(',
        ModelName,
        ')
```  \n\n'
      ),
      file = Filename,
      append = TRUE
    )

    if (Latex) {
      cat(
        paste0(
          '```{r VariableSummaryTex, purl=FALSE}
library(xtable)
ThisTexFile = "',
          Folder,
          '/',
          .SimpleCap(ResponseName),
          '.',
          .SimpleCap(PredictorName),
          '-VariableSummary.tex"
TabCapt = "Summary statistics for variables ',
          .SimpleCap(ResponseName),
          ' and ',
          .SimpleCap(PredictorName),
          '."
print(xtable(t(SummaryTable), caption=TabCapt, label="',
          .SimpleCap(ResponseName),
          '-VariableSummary", digits=4, align="lrrrrrrrr"), include.rownames = FALSE, file = ThisTexFile)
```

```{r SimpleLinMod-TEX, purl=FALSE}
ThisTexFile = "',
          Folder,
          '/',
          .SimpleCap(ResponseName),
          '-',
          .SimpleCap(PredictorName),
          '-lm.tex"
TabCapt = "Linear regression model for ',
          .SimpleCap(ResponseName),
          ' with the single Predictor ',
          .SimpleCap(PredictorName),
          '."
print(xtable(',
          ModelName,
          ', caption=TabCapt, label="',
          ResponseName,
          '-',
          PredictorName,
          '-lm", digits=4), file = ThisTexFile)
```

```{r ANOVA-TEX, purl=FALSE}
ThisTexFile = "',
          Folder,
          '/',
          ResponseName,
          '-',
          PredictorName,
          '-anova.tex"
TabCapt = "Analysis of variance for the linear regression model having ',
          ResponseName,
          ' as the response and the Predictor ',
          PredictorName,
          '."
print(xtable(anova(',
          ModelName,
          '), caption=TabCapt, label="',
          ResponseName,
          '-',
          PredictorName,
          '-lm", digits=4), file = ThisTexFile)
```  \n\n'
        ),
        file = Filename,
        append = TRUE
      )
    }

    # finish writing markdown and process the written file into html and an R script
    knit2html(
      Filename,
      quiet = TRUE,
      meta = list(css = FindCSSFile(getOption("BrailleR.Style")))
    )
    file.remove(sub(".Rmd", ".md", Filename))
    purl(Filename, quiet = TRUE, documentation = 0)
    if (View) {
      browseURL(sub(".Rmd", ".html", Filename))
    }
    environment(VI.lm) <- VI.env
  } # end of OnePredictor function
