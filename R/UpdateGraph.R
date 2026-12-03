# NB xlab() and ylab() are functions in the ggplot2 package; 
# the original BrailleR  implementation was inconsistent with ggplot2 so the function names were chantged to camel case.

#' @title extract or alter graph parameters
#'
#' @description Either grabs the specified label or sets it to a newly specified value. In this case the graph is re-drawn and the graph object is updated.
#'
#' @usage UpdateGraph(object, ...)
#'
#' Main(graph, label = NULL)
#'
#' XLab(graph, label = NULL)
#'
#' YLab(graph, label = NULL)
#'
#' @param graph,object The graph object to be updated.
#' @param label the text to be used in place of the current text label. Use of the default NULL leads to the extraction of the current value and no updating is done.
#' @param ... the set of parameters to be altered.
#'
#' @details Specify the label to be an empty text string if the desire is to delete the current label.
#'
#' @return The graph object will be updated in the global environment if a new value is assigned.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @examples
#' \donttest{
#' attach(airquality)
#' op = par(mfcol=c(3,2))
#' #test1 = TimeSeriesPlot(x=Wind, col=4, base=TRUE)
#' #XLab(test1, "Day")
#' # check the change is permanent by doing another change
#' #test1 |> Main("titles are important") # nice that the pipe works!
#'
#' #test2 = TimeSeriesPlot(x=Ozone, base=TRUE)
#' # using the update method
#' #update(test2, main="important title", sub="subtitles aren't always present", ylab="Ozone (ppb)")
#' # finally, change the graph to use different plotting characters/line types
#' #update(test2) # to fix
#' par(op)
#' detach(airquality)
#' }
#'
#' @name UpdateGraph
#' @aliases update.fittedlineplot update.scatterplot update.tsplot XLab YLab
#' @export Main XLab YLab
Main = XLab = YLab = function(graph, label=NULL){
    arg = as.character(match.call()[[1]])
    Obj = tolower(as.character(match.call()[["graph"]]))
    if(any(class(graph)=="Augmented")){
        if(is.null(label)){
            Out = .GetGraphText(graph, arg)
            return(Out)
        } else {
            Out = .UpdateGraph(graph, label, arg)
            assign(Obj, Out, parent.frame())
            return(invisible(Out))
        }
    }
}


#' @export update.scatterplot update.tsplot update.fittedlineplot UpdateGraph
#' @rawNamespace S3method(update, fittedlineplot)
#' @rawNamespace S3method(update, scatterplot)
#' @rawNamespace S3method(update, tsplot)
update.scatterplot = update.tsplot = update.fittedlineplot = UpdateGraph = function(object, ...){
      MC <- match.call(expand.dots = TRUE)
      ParSet = (as.list(MC))[-c(1,2)]
      Obj = as.character(match.call()[["object"]])
      Out = object
# now sift ExtraArgs from ParSet and update them
# now sift pars from ParSet and update them
      assign(Obj, Out, parent.frame())
      return(invisible(Out))
}


.UpdateGraph = function(graph, label, arg){
    graph$"ExtraArgs"[[arg]] = label
    if(any(class(graph)=="ggplot")){
        arg = .ggplotLabelNames[arg]
        graph$labels[[arg]] = label
    }
    print(graph) # is actually plot() except for histograms
    return(invisible(graph))
}

.GetGraphText = function(graph, arg){
    return(invisible(graph$"ExtraArgs"[[arg]]))
}

.ggplotLabelNames = c(main="title", sub="subtitle", xlab="x", ylab="y")
